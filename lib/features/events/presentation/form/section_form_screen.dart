import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money_format.dart';
import '../../../../core/widgets/fbu_toast.dart';
import '../../../auth/data/auth_providers.dart';
import '../../../outings/domain/bill_draft.dart';
import '../../../outings/domain/outing_splitter.dart';
import '../../../outings/presentation/form/bill_form.dart';
import '../../../outings/presentation/form/outing_form_screen.dart';
import '../../../outings/presentation/outings_strings.dart';
import '../../../outings/presentation/outings_text_styles.dart';
import '../../data/events_providers.dart';
import '../../domain/event_dates.dart';
import '../events_strings.dart';

/// The line above the button of a section: "6 partes de $ 55.000 · te toca
/// $ 55.000" (`null`, so the default one, when no part has a value).
List<InlineSpan>? Function(BillDraft draft, OutingSplit split) sectionSummary(
  BuildContext context,
  String me,
) {
  final tokens = context.tokens;
  final styles = OutingsTextStyles.of(context);
  return (draft, split) {
    if (split.equalShare <= 0) return null;
    final parts = [
      for (final uid in draft.checked)
        if (!draft.fixed.containsKey(uid)) draft.unitsOf(uid),
    ].fold(0, (sum, u) => sum + u);
    final mine = split.shareOf(me);
    return [
      TextSpan(text: EventsStrings.partsSummary(parts, split.equalShare)),
      if (mine != null) ...[
        const TextSpan(text: EventsStrings.yourShareIs),
        TextSpan(
          text: MoneyFormat.format(mine),
          style: styles.summary.copyWith(
            color: tokens.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ];
  };
}

/// The form of a section of an event ("Nueva sección", "Editar sección"): a
/// [BillForm] whose candidates are the people of the event. Saves with
/// `EventActions`; closed events cannot be opened here.
class SectionFormScreen extends ConsumerWidget {
  const SectionFormScreen({
    super.key,
    required this.groupId,
    required this.eventId,
    this.sectionId,
  });

  final String groupId;
  final String eventId;

  /// The section being edited; a new one when `null`.
  final String? sectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(authStateChangesProvider).value?.uid ?? '';
    final async = ref.watch(eventDetailProvider(groupId, eventId));
    final progress = async.value;
    if (progress == null) {
      return async.hasValue || async.hasError
          ? const _Locked(EventsStrings.notFound)
          : const BillFormLoading();
    }
    final id = sectionId;
    final section = id == null
        ? null
        : progress.sections.where((s) => s.id == id).firstOrNull;
    if (id != null && section == null) {
      return const _Locked(EventsStrings.notFound);
    }
    final allowed = section == null
        ? progress.canAddSection(me)
        : progress.canEditSection(me, section);
    if (!allowed) {
      return _Locked(
        progress.event.isClosed
            ? EventsStrings.closedLocked
            : EventsStrings.notInEvent,
      );
    }

    final event = progress.event;
    final members = [
      if (event.isParticipant(me)) me,
      for (final uid in event.participantUids)
        if (uid != me) uid,
      if (section != null)
        for (final p in section.participants)
          if (!p.isGuest && !event.isParticipant(p.uid)) p.uid,
    ];
    final number = section == null
        ? progress.sections.length + 1
        : progress.sections.indexWhere((s) => s.id == section.id) + 1;
    final isEdit = section != null;
    return BillForm(
      initialDraft: section != null
          ? BillDraft.ofSection(section)
          : BillDraft.newFor(
              payer: me,
              checked: [...members],
              date: sectionDefaultDate(
                dateFrom: event.dateFrom,
                dateTo: event.dateTo,
                now: DateTime.now(),
              ),
            ),
      members: members,
      me: me,
      isEdit: isEdit,
      heading: isEdit ? EventsStrings.editSection : EventsStrings.newSection,
      barTitle: EventsStrings.sectionNumber(number),
      barSubtitle: event.name,
      showDescription: false,
      nameLabel: EventsStrings.sectionName,
      nameHint: EventsStrings.sectionNameHint,
      totalLabel: EventsStrings.sectionTotal,
      submitLabel: isEdit
          ? EventsStrings.saveChanges
          : EventsStrings.addSection,
      loadingLabel: isEdit ? EventsStrings.saving : EventsStrings.addingSection,
      discardTitle: EventsStrings.sectionDiscardTitle,
      summaryLine: sectionSummary(context, me),
      onSubmit: (draft) async {
        final actions = ref.read(eventActionsProvider);
        final int failed;
        if (section == null) {
          failed = (await actions.addSection(
            progress: progress,
            draft: draft,
            members: members,
            me: me,
          )).failedPhotos;
        } else {
          failed = await actions.updateSection(
            progress: progress,
            section: section,
            draft: draft,
            members: members,
            me: me,
          );
        }
        if (!context.mounted) return;
        unawaited(HapticFeedback.lightImpact());
        FbuToast.show(
          context,
          failed > 0
              ? EventsStrings.photosNotUploaded(failed)
              : isEdit
              ? EventsStrings.sectionSaved
              : EventsStrings.sectionAdded,
          position: FbuToastPosition.aboveActions,
        );
        Navigator.of(context).pop();
      },
    );
  }
}

/// A section of the form "Nuevo evento", still in memory: opens the same
/// form and completes with the draft when the user saves it (`null` when
/// they leave).
Future<BillDraft?> openSectionDraft(
  BuildContext context, {
  required String eventName,
  required int number,
  required List<String> participants,
  required String me,
  required DateTime dateFrom,
  DateTime? dateTo,
  BillDraft? initial,
}) => Navigator.of(context).push<BillDraft>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => SectionDraftScreen(
      eventName: eventName,
      number: number,
      participants: participants,
      me: me,
      dateFrom: dateFrom,
      dateTo: dateTo,
      initial: initial,
    ),
  ),
);

/// The form of a section kept in memory (see [openSectionDraft]).
class SectionDraftScreen extends StatelessWidget {
  const SectionDraftScreen({
    super.key,
    required this.eventName,
    required this.number,
    required this.participants,
    required this.me,
    required this.dateFrom,
    this.dateTo,
    this.initial,
  });

  final String eventName;
  final int number;

  /// The people of the event, the user first.
  final List<String> participants;
  final String me;
  final DateTime dateFrom;
  final DateTime? dateTo;

  /// The section being edited; a new one when `null`.
  final BillDraft? initial;

  @override
  Widget build(BuildContext context) {
    final isEdit = initial != null;
    return BillForm(
      initialDraft:
          initial ??
          BillDraft.newFor(
            payer: me,
            checked: [...participants],
            date: sectionDefaultDate(
              dateFrom: dateFrom,
              dateTo: dateTo,
              now: DateTime.now(),
            ),
          ),
      members: participants,
      me: me,
      isEdit: isEdit,
      heading: isEdit ? EventsStrings.editSection : EventsStrings.newSection,
      barTitle: EventsStrings.sectionNumber(number),
      barSubtitle: eventName.trim().isEmpty ? null : eventName.trim(),
      showDescription: false,
      nameLabel: EventsStrings.sectionName,
      nameHint: EventsStrings.sectionNameHint,
      totalLabel: EventsStrings.sectionTotal,
      submitLabel: isEdit
          ? EventsStrings.saveChanges
          : EventsStrings.addSection,
      loadingLabel: EventsStrings.saving,
      discardTitle: EventsStrings.sectionDiscardTitle,
      summaryLine: sectionSummary(context, me),
      onSubmit: (draft) async {
        Navigator.of(context).pop(draft);
      },
    );
  }
}

/// A closed door: why the form cannot be used, with a back button.
class _Locked extends StatelessWidget {
  const _Locked(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final padding = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: tokens.background,
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          tokens.space3,
          padding.top + tokens.space1,
          tokens.space3,
          padding.bottom + tokens.space3,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                tooltip: OutingsStrings.close,
                color: tokens.textPrimary,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.close),
              ),
            ),
            SizedBox(height: tokens.space3),
            Text(message, style: styles.emptyBody),
          ],
        ),
      ),
    );
  }
}
