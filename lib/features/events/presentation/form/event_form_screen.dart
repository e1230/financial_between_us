import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/fbu_toast.dart';
import '../../../auth/data/auth_providers.dart';
import '../../../auth/presentation/widgets/fbu_text_field.dart';
import '../../../balances/presentation/balances_format.dart';
import '../../../balances/presentation/sheets/amount_field.dart';
import '../../../balances/presentation/sheets/balances_sheet.dart';
import '../../../balances/presentation/sheets/movement_failure_message.dart';
import '../../../balances/presentation/widgets/section_label.dart';
import '../../../groups/data/groups_providers.dart';
import '../../data/events_providers.dart';
import '../../domain/event_progress.dart';
import '../../domain/event_splitter.dart';
import '../../../profile/data/profile_providers.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';
import '../dialogs/confirm_dialog.dart';
import 'event_date_picker.dart';
import 'event_draft.dart';
import 'form_bottom_bar.dart';
import 'form_summary.dart';
import 'form_top_bar.dart';
import 'participants_section.dart';
import 'payers_row.dart';
import 'share_edit_sheet.dart';
import 'total_date_row.dart';
import 'who_paid_sheet.dart';

/// "Nuevo evento" (or "Editar evento" with [eventId]): full screen over the
/// shell, without the arc (it is a form). Name, description, total and
/// date, who paid and who took part (equal parts, adjustable per person),
/// and a fixed bar with the summary and the button.
///
/// [groupId] is the group of the event; the active group when `null`.
class EventFormScreen extends ConsumerStatefulWidget {
  const EventFormScreen({super.key, this.groupId, this.eventId});

  final String? groupId;
  final String? eventId;

  @override
  ConsumerState<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends ConsumerState<EventFormScreen> {
  final ScrollController _scroll = ScrollController();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _total = TextEditingController();
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _descriptionFocus = FocusNode();
  final FocusNode _totalFocus = FocusNode();

  EventDraft? _draft;
  bool _dirty = false;
  bool _busy = false;
  bool _showTitle = false;
  String? _error;

  bool get _isEdit => widget.eventId != null;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final show = _scroll.offset > EventsMetrics.scrollTitleAfter;
      if (show != _showTitle) setState(() => _showTitle = show);
    });
    if (!_isEdit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _nameFocus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _name.dispose();
    _description.dispose();
    _total.dispose();
    _nameFocus.dispose();
    _descriptionFocus.dispose();
    _totalFocus.dispose();
    super.dispose();
  }

  void _update(EventDraft draft) => setState(() {
    _draft = draft;
    _dirty = true;
    _error = null;
  });

  /// Starts the draft once: a new event of [me], or the event being edited.
  EventDraft? _ensureDraft(String me, EventProgress? editing) {
    final current = _draft;
    if (current != null) return current;
    if (_isEdit) {
      if (editing == null) return null;
      final draft = EventDraft.of(editing.event);
      _name.text = draft.name;
      _description.text = draft.description;
      _total.text = PesosInputFormatter.format(draft.total);
      return _draft = draft;
    }
    if (me.isEmpty) return null;
    return _draft = EventDraft.newFor(me, now: DateTime.now());
  }

  Future<void> _close() async {
    if (_busy) return;
    if (!_dirty || await showDiscardEventDialog(context)) {
      if (mounted) Navigator.of(context).pop();
    }
  }

  Future<void> _pickDate(EventDraft draft) async {
    final picked = await showEventDatePicker(context, initial: draft.date);
    if (picked != null && mounted) _update(draft.copyWith(date: picked));
  }

  Future<void> _whoPaid(
    EventDraft draft,
    List<String> members,
    String me,
  ) async {
    FocusScope.of(context).unfocus();
    final choice = await showWhoPaidSheet(
      context,
      total: draft.total ?? 0,
      members: members,
      me: me,
      single: draft.singlePayer,
      split: draft.splitPayers,
    );
    if (choice == null || !mounted) return;
    _update(
      draft.copyWith(
        singlePayer: () => choice.single,
        splitPayers: choice.split,
      ),
    );
  }

  Future<void> _editShare(
    EventDraft draft,
    List<String> members,
    String uid,
    String title,
  ) async {
    FocusScope.of(context).unfocus();
    final edit = await showShareEditSheet(
      context,
      title: title,
      share: draft.split(members).shareOf(uid) ?? 0,
      fixed: draft.fixed.containsKey(uid),
      note: draft.notes[uid],
    );
    if (edit == null || !mounted) return;
    _update(draft.withShare(uid, edit.share, edit.note));
  }

  Future<void> _save({
    required EventDraft draft,
    required String groupId,
    required List<String> members,
    required String me,
    required EventProgress? editing,
  }) async {
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    final actions = ref.read(eventActionsProvider);
    final original = editing?.event;
    final event = draft.toEvent(
      id: original?.id ?? '',
      groupId: groupId,
      createdBy: original?.createdBy ?? me,
      members: members,
      photos: original?.photos ?? const [],
    );
    try {
      if (editing != null) {
        await actions.update(progress: editing, event: event, me: me);
        if (!mounted) return;
        unawaited(HapticFeedback.lightImpact());
        FbuToast.show(
          context,
          EventsStrings.changesSaved,
          position: FbuToastPosition.aboveActions,
        );
        Navigator.of(context).pop();
        return;
      }
      final id = await actions.create(event);
      if (!mounted) return;
      unawaited(HapticFeedback.lightImpact());
      FbuToast.show(
        context,
        EventsStrings.created(event.memberUids.where((u) => u != me).length),
        position: FbuToastPosition.aboveActions,
      );
      context.pushReplacement(AppRoutes.eventDetailFor(groupId, id));
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = movementFailureMessage(error);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context);
    final padding = MediaQuery.paddingOf(context);
    final me = ref.watch(authStateChangesProvider).value?.uid ?? '';
    final groupId = widget.groupId ?? ref.watch(activeGroupProvider).value?.id;
    final eventId = widget.eventId;
    final editing = groupId == null || eventId == null
        ? null
        : ref.watch(eventDetailProvider(groupId, eventId)).value;
    final groupMembers = groupId == null
        ? null
        : ref.watch(eventMemberUidsProvider(groupId)).value;
    final draft = _ensureDraft(me, editing);

    final Widget content;
    final Widget? bar;
    if (groupId == null || draft == null || groupMembers == null) {
      content = const Center(child: CircularProgressIndicator());
      bar = null;
    } else {
      // People who left the group keep their place in an edited event.
      final members = [
        ...groupMembers,
        for (final uid in editing?.event.memberUids ?? const <String>[])
          if (!groupMembers.contains(uid)) uid,
      ];
      final split = draft.split(members);
      final valid = draft.isValid(members) && !_busy;
      final nameIssue = _name.text.isEmpty ? null : draft.nameIssue;
      content = _fields(
        tokens: tokens,
        styles: styles,
        draft: draft,
        members: members,
        me: me,
        split: split,
        nameError: switch (nameIssue) {
          NameIssue.tooShort => EventsStrings.nameTooShort,
          NameIssue.tooLong => EventsStrings.nameTooLong,
          _ => null,
        },
      );
      bar = FormBottomBar(
        summary: FormSummary(draft: draft, split: split, me: me),
        label: _isEdit ? EventsStrings.saveChanges : EventsStrings.createEvent,
        loadingLabel: _isEdit ? EventsStrings.saving : EventsStrings.creating,
        isLoading: _busy,
        onPressed: valid
            ? () => _save(
                draft: draft,
                groupId: groupId,
                members: members,
                me: me,
                editing: editing,
              )
            : null,
      );
    }

    return PopScope(
      canPop: !_dirty && !_busy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        backgroundColor: tokens.background,
        body: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: SingleChildScrollView(
                      controller: _scroll,
                      padding: EdgeInsets.fromLTRB(
                        tokens.space3,
                        padding.top + EventsMetrics.formTitleTop,
                        tokens.space3,
                        tokens.space3,
                      ),
                      child: content,
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: FormTopBar(
                      title: _name.text.trim().isEmpty
                          ? (_isEdit
                                ? EventsStrings.editEvent
                                : EventsStrings.newEvent)
                          : _name.text.trim(),
                      showTitle: _showTitle,
                      onClose: _close,
                    ),
                  ),
                ],
              ),
            ),
            ?bar,
          ],
        ),
      ),
    );
  }

  Widget _fields({
    required AppTokens tokens,
    required EventsTextStyles styles,
    required EventDraft draft,
    required List<String> members,
    required String me,
    required EventSplit split,
    required String? nameError,
  }) {
    final enabled = !_busy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            _isEdit ? EventsStrings.editEvent : EventsStrings.newEvent,
            style: styles.formTitle,
          ),
        ),
        const SizedBox(height: EventsMetrics.formFieldsGap),
        FbuTextField(
          controller: _name,
          focusNode: _nameFocus,
          label: EventsStrings.name,
          hint: EventsStrings.nameHint,
          enabled: enabled,
          errorText: nameError,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          inputFormatters: [
            LengthLimitingTextInputFormatter(EventsMetrics.nameMax),
          ],
          onChanged: (v) => _update(draft.copyWith(name: v)),
          onSubmitted: (_) => _descriptionFocus.requestFocus(),
        ),
        const SizedBox(height: EventsMetrics.fieldGap),
        FbuTextField(
          controller: _description,
          focusNode: _descriptionFocus,
          label: EventsStrings.description,
          hint: EventsStrings.descriptionHint,
          enabled: enabled,
          maxLines: null,
          minHeight: EventsMetrics.descriptionMinHeight,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          inputFormatters: [
            LengthLimitingTextInputFormatter(EventsMetrics.descriptionMax),
          ],
          onChanged: (v) => _update(draft.copyWith(description: v)),
        ),
        const SizedBox(height: EventsMetrics.fieldGap),
        TotalDateRow(
          controller: _total,
          focusNode: _totalFocus,
          date: draft.date,
          enabled: enabled,
          onTotal: (v) => _update(draft.copyWith(total: () => v)),
          onPickDate: () => _pickDate(draft),
        ),
        SizedBox(height: tokens.space3),
        const SectionLabel(EventsStrings.whoPaidSection),
        PayersRow(
          payers: draft.payers,
          me: me,
          onTap: enabled ? () => _whoPaid(draft, members, me) : null,
        ),
        SizedBox(height: tokens.space3),
        ParticipantsSection(
          draft: draft,
          split: split,
          members: members,
          me: me,
          enabled: enabled,
          onChanged: _update,
          onEditShare: (uid) => _editShare(
            draft,
            members,
            uid,
            uid == me
                ? EventsStrings.yourShareTitle
                : EventsStrings.shareOf(_firstName(uid)),
          ),
        ),
        if (_error case final message?) ...[
          SizedBox(height: tokens.space2),
          SheetError(message),
        ],
      ],
    );
  }

  String _firstName(String uid) =>
      PersonNames.first(ref.read(userProfileProvider(uid)).value);
}
