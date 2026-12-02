import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/user_palette.dart';
import '../../../../core/utils/money_format.dart';
import '../../../../core/widgets/fbu_primary_button.dart';
import '../../../../core/widgets/fbu_secondary_button.dart';
import '../../../balances/presentation/balances_format.dart';
import '../../../balances/presentation/sheets/balances_sheet.dart';
import '../../../balances/presentation/widgets/person_avatar.dart';
import '../../../balances/presentation/widgets/section_label.dart';
import '../../../outings/domain/group_outing.dart';
import '../../../outings/presentation/outing_guests.dart';
import '../../domain/group_event.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';
import '../widgets/section_icon_box.dart';

/// What the sheet of a section lets the user do.
final class SectionSheetActions {
  const SectionSheetActions({
    this.onEdit,
    this.onDelete,
    this.onGuest,
    this.onPhotos,
  });

  /// "Editar sección", only for who added it or the author of the event
  /// while the event is open.
  final VoidCallback? onEdit;

  /// "Eliminar sección", on the same terms.
  final VoidCallback? onDelete;

  /// Taps a guest (only who added the section): registers their debt.
  final ValueChanged<OutingParticipant>? onGuest;

  /// Taps the photo.
  final VoidCallback? onPhotos;
}

/// The detail of a section: when and who paid, its photo and total, the
/// parts of each person (×N, note, "no fue"), who added it and, when allowed,
/// "Editar sección" and "Eliminar sección". [me] is the signed-in user.
Future<void> showSectionSheet(
  BuildContext context, {
  required EventSection section,
  required List<String> eventPeople,
  required String me,
  required SectionSheetActions actions,
}) => showBalancesSheet<void>(
  context: context,
  builder: (_) => OutingGuestsScope.carry(
    context,
    _SectionSheet(
      section: section,
      eventPeople: eventPeople,
      me: me,
      actions: actions,
    ),
  ),
);

class _SectionSheet extends ConsumerWidget {
  const _SectionSheet({
    required this.section,
    required this.eventPeople,
    required this.me,
    required this.actions,
  });

  final EventSection section;
  final List<String> eventPeople;
  final String me;
  final SectionSheetActions actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context);
    final base = styles.base;
    String first(String uid) => outingFirstNameOf(context, ref, uid, me: me);

    final payers = section.payers;
    final payerText = payers.length == 1
        ? first(payers.single.uid)
        : [for (final p in payers) first(p.uid)].join(', ');

    // Everybody of the event, whoever took part first; guests after.
    final order = <String>[
      for (final p in section.participants) p.uid,
      for (final uid in eventPeople)
        if (!section.isParticipant(uid)) uid,
    ];
    final participants = {for (final p in section.participants) p.uid: p};
    final unitsTotal = section.participants
        .where((p) => !p.fixed && p.share > 0)
        .fold(0, (sum, p) => sum + p.units);
    final equal = section.participants
        .where((p) => !p.fixed && p.share > 0)
        .map((p) => p.share ~/ p.units)
        .fold(0, (a, b) => a > b ? a : b);

    Widget personRow(String uid) {
      final p = participants[uid];
      final profile = outingPersonOf(context, ref, uid);
      final isPayer = section.isPayer(uid);
      final String role;
      if (p == null) {
        role = EventsStrings.didNotGo;
      } else if (isPayer) {
        role = uid == me
            ? EventsStrings.paidSection
            : EventsStrings.paidSectionShare;
      } else if (p.isGuest) {
        role = EventsStrings.guestShareNote;
      } else {
        role = [
          uid == me ? EventsStrings.yourPart : EventsStrings.theirPart,
          if (p.note != null) p.note!,
        ].join(' · ');
      }
      final guest = p != null && p.isGuest ? p : null;
      final guestTap = guest == null ? null : actions.onGuest;
      final row = Opacity(
        opacity: p == null ? EventsMetrics.noShowOpacity : 1,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.space2,
            vertical: tokens.space1,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: EventsMetrics.sheetRowHeight,
            ),
            child: Row(
              children: [
                PersonAvatar(profile: profile, size: EventsMetrics.sheetAvatar),
                SizedBox(width: tokens.space1 + tokens.space1 / 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              uid == me
                                  ? EventsStrings.you
                                  : PersonNames.first(profile),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: styles.sheetName,
                            ),
                          ),
                          if (p != null && p.units > 1 && !p.fixed) ...[
                            SizedBox(width: tokens.space1),
                            Text(
                              EventsStrings.units(p.units),
                              style: base.chip.copyWith(
                                color: context.userPalette.userSoft,
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        role,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: base.rowDetail,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: tokens.space1),
                Text(
                  p == null ? '—' : MoneyFormat.format(p.share),
                  maxLines: 1,
                  softWrap: false,
                  style: base.rowAmount.copyWith(
                    color: isPayer ? tokens.positive : tokens.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      return guestTap == null
          ? row
          : InkWell(onTap: () => guestTap(guest!), child: row);
    }

    final createdAt = section.createdAt ?? section.date;
    final author = outingFirstNameOf(context, ref, section.createdBy, me: me);
    final photo = section.cover;
    return BalancesSheetFrame(
      title: section.name,
      subtitle: EventsStrings.sectionWhen(
        BalancesDates.short(section.date),
        payerText,
      ),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (actions.onEdit case final onEdit?) ...[
                Expanded(
                  child: FbuSecondaryButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onEdit();
                    },
                    child: const Text(
                      EventsStrings.editSectionButton,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: EventsMetrics.actionBarGap),
              ],
              Expanded(
                child: FbuPrimaryButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(EventsStrings.done),
                ),
              ),
            ],
          ),
          if (actions.onDelete case final onDelete?)
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onDelete();
              },
              style: TextButton.styleFrom(
                minimumSize: const Size(0, EventsMetrics.touchTarget),
                foregroundColor: tokens.negative,
              ),
              child: const Text(EventsStrings.deleteSectionButton),
            ),
        ],
      ),
      children: [
        Row(
          children: [
            Semantics(
              button: actions.onPhotos != null && photo != null,
              child: GestureDetector(
                onTap: photo == null ? null : actions.onPhotos,
                child: SectionIconBox(
                  name: section.name,
                  size: EventsMetrics.sheetPhoto,
                  iconSize: EventsMetrics.sheetPhotoIcon,
                  photoUrl: photo?.url,
                ),
              ),
            ),
            SizedBox(width: tokens.space2),
            Expanded(
              child: Text(
                MoneyFormat.format(section.total),
                maxLines: 1,
                softWrap: false,
                style: base.totalAmount,
              ),
            ),
          ],
        ),
        SizedBox(height: tokens.space3),
        SectionLabel(EventsStrings.partsSection(unitsTotal, equal)),
        DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.background,
            borderRadius: BorderRadius.circular(tokens.radiusCard),
          ),
          child: Column(
            children: [
              for (final (i, uid) in order.indexed) ...[
                if (i > 0)
                  Divider(height: 1, thickness: 1, color: tokens.border),
                personRow(uid),
              ],
            ],
          ),
        ),
        SizedBox(height: tokens.space2),
        Text(
          EventsStrings.addedBy(author, BalancesDates.withTime(createdAt)),
          style: base.caption,
        ),
      ],
    );
  }
}
