import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/platform/camera_permission.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money_format.dart';
import '../../../../core/widgets/fbu_confirm_dialog.dart';
import '../../../../core/widgets/fbu_toast.dart';
import '../../../auth/data/auth_providers.dart';
import '../../../auth/presentation/widgets/fbu_text_field.dart';
import '../../../balances/data/balances_providers.dart';
import '../../../balances/data/receipt_picker.dart';
import '../../../balances/presentation/sheets/balances_sheet.dart';
import '../../../balances/presentation/sheets/movement_failure_message.dart';
import '../../../balances/presentation/widgets/section_label.dart';
import '../../../groups/data/groups_providers.dart';
import '../../../home/presentation/dialogs/camera_denied_dialog.dart';
import '../../../outings/data/outings_providers.dart';
import '../../../outings/domain/bill_draft.dart';
import '../../../outings/domain/photo_draft.dart';
import '../../../outings/presentation/form/form_bottom_bar.dart';
import '../../../outings/presentation/form/form_top_bar.dart';
import '../../../outings/presentation/form/outing_form_screen.dart'
    show BillFormLoading;
import '../../../outings/presentation/photos/camera_button.dart';
import '../../../outings/presentation/photos/photos_sheet.dart';
import '../../data/events_providers.dart';
import '../../domain/event_ledger.dart';
import '../../domain/event_progress.dart';
import '../../domain/group_event.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';
import 'event_date_field.dart';
import 'event_date_picker.dart';
import 'event_sections_block.dart';
import 'participant_chips.dart';
import 'section_form_screen.dart';

/// "Nuevo evento" (or "Editar evento" with [eventId]): full screen over the
/// shell, without the arc (it is a form). Photos in the top bar, name,
/// description, dates, who takes part and the sections (in memory while the
/// event is new; the saved ones when editing), and a fixed bar with the
/// summary and the button.
///
/// [groupId] is the group of the event; the active group when `null`.
class EventFormScreen extends ConsumerWidget {
  const EventFormScreen({super.key, this.groupId, this.eventId});

  final String? groupId;
  final String? eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(authStateChangesProvider).value?.uid ?? '';
    final gid = groupId ?? ref.watch(activeGroupProvider).value?.id;
    final id = eventId;
    final async = gid == null || id == null
        ? null
        : ref.watch(eventDetailProvider(gid, id));
    final progress = async?.value;
    final groupMembers = gid == null
        ? null
        : ref.watch(outingMemberUidsProvider(gid)).value;

    if (gid == null || me.isEmpty || groupMembers == null) {
      return const BillFormLoading();
    }
    if (id != null) {
      if (progress == null) {
        return async!.hasValue
            ? const _Closed(EventsStrings.notFound)
            : const BillFormLoading();
      }
      if (!progress.canEdit) return const _Closed(EventsStrings.closedLocked);
    }
    return _EventForm(
      groupId: gid,
      me: me,
      groupMembers: groupMembers,
      progress: progress,
    );
  }
}

/// A row of the sections still in memory (see [_EventFormState]).
class _DraftEntry {
  _DraftEntry(this.id, this.draft);

  final int id;
  final BillDraft draft;
}

class _EventForm extends ConsumerStatefulWidget {
  const _EventForm({
    required this.groupId,
    required this.me,
    required this.groupMembers,
    required this.progress,
  });

  final String groupId;
  final String me;
  final List<String> groupMembers;

  /// The event being edited; a new one when `null`.
  final EventProgress? progress;

  @override
  ConsumerState<_EventForm> createState() => _EventFormState();
}

class _EventFormState extends ConsumerState<_EventForm> {
  final ScrollController _scroll = ScrollController();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _description = TextEditingController();
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _descriptionFocus = FocusNode();

  late DateTime _dateFrom;
  DateTime? _dateTo;
  late List<String> _checked;
  List<PhotoDraft> _photos = const [];

  /// The sections of a new event, until it is saved.
  final List<_DraftEntry> _drafts = [];
  int _nextDraftId = 0;

  /// The saved sections in the order the user just gave them, until the
  /// server says the same.
  List<EventSection>? _reordered;
  bool _dirty = false;
  bool _busy = false;
  bool _showTitle = false;
  String? _error;

  EventProgress? get _progress => widget.progress;
  bool get _isEdit => _progress != null;

  @override
  void initState() {
    super.initState();
    final progress = _progress;
    if (progress != null) {
      final event = progress.event;
      _name.text = event.name;
      _description.text = event.description;
      _dateFrom = event.dateFrom;
      _dateTo = event.dateTo;
      _checked = [...event.participantUids];
      _photos = [for (final p in event.photos) PhotoDraft.of(p)];
    } else {
      final now = DateTime.now();
      _dateFrom = DateTime(now.year, now.month, now.day);
      _checked = [widget.me];
    }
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
    _nameFocus.dispose();
    _descriptionFocus.dispose();
    super.dispose();
  }

  void _touch(VoidCallback change) => setState(() {
    change();
    _dirty = true;
    _error = null;
  });

  /// Everybody who can be checked: the group, and whoever the event has
  /// that left it.
  List<String> get _candidates => [
    widget.me,
    for (final uid in widget.groupMembers)
      if (uid != widget.me) uid,
    for (final uid in _progress?.event.participantUids ?? const <String>[])
      if (!widget.groupMembers.contains(uid)) uid,
  ];

  /// The people of the event in the order of the chips (the user first).
  List<String> get _participants => [
    for (final uid in _candidates)
      if (_checked.contains(uid)) uid,
  ];

  /// The saved sections to show: the server's, or the order just given.
  List<EventSection> get _savedSections {
    final server = _progress?.sections ?? const <EventSection>[];
    final local = _reordered;
    if (local == null) return server;
    final sameIds =
        local.length == server.length &&
        local.every((l) => server.any((s) => s.id == l.id));
    final sameOrder =
        sameIds &&
        [for (final s in server) s.id].join(',') ==
            [for (final s in local) s.id].join(',');
    return sameOrder || !sameIds ? server : local;
  }

  /// Whether [uid] is in some section (and cannot be unchecked).
  bool _inSections(String uid) {
    if (_isEdit) {
      return _savedSections.any(
        (s) => s.memberUids.contains(uid) || s.isParticipant(uid),
      );
    }
    return _drafts.any(
      (e) =>
          e.draft.checked.contains(uid) ||
          e.draft.payers.any((p) => p.uid == uid),
    );
  }

  void _toggle(String uid) {
    if (uid == widget.me) {
      FbuToast.show(context, EventsStrings.youAlwaysIn);
      return;
    }
    final checked = _checked.contains(uid);
    if (checked && _inSections(uid)) {
      FbuToast.show(context, EventsStrings.hasSections);
      return;
    }
    _touch(() {
      if (checked) {
        _checked = [..._checked]..remove(uid);
      } else {
        _checked = [..._checked, uid];
      }
    });
  }

  void _checkAll() => _touch(() {
    _checked = [
      for (final uid in _candidates)
        if (_checked.contains(uid) || widget.groupMembers.contains(uid)) uid,
    ];
  });

  Future<void> _close() async {
    if (_busy) return;
    if (!_dirty ||
        await showFbuConfirmDialog(
          context,
          title: EventsStrings.discardTitle,
          text: EventsStrings.discardText,
          cancel: EventsStrings.keepEditing,
          confirm: EventsStrings.discard,
        )) {
      if (mounted) Navigator.of(context).pop();
    }
  }

  // --- Photos ---------------------------------------------------------

  /// Takes or chooses a photo of the event (no prices are marked on it);
  /// `null` when cancelled.
  Future<PhotoDraft?> _newPhoto(ReceiptSource source) async {
    final PickedReceipt? picked;
    try {
      picked = await ref.read(receiptPickerProvider).pick(source);
    } on CameraPermissionDenied {
      if (mounted) await showCameraDeniedDialog(context);
      return null;
    } catch (error) {
      if (mounted) FbuToast.show(context, movementFailureMessage(error));
      return null;
    }
    if (picked == null || !mounted) return null;
    unawaited(HapticFeedback.lightImpact());
    return PhotoDraft(
      localPath: picked.path,
      width: 0,
      height: 0,
      bytes: picked.bytes,
    );
  }

  Future<void> _firstPhoto(ReceiptSource source) async {
    FocusScope.of(context).unfocus();
    final photo = await _newPhoto(source);
    if (photo == null || !mounted) return;
    _touch(() => _photos = [..._photos, photo]);
  }

  Future<void> _photosSheet() {
    FocusScope.of(context).unfocus();
    return showPhotosSheet(
      context,
      photos: _photos,
      onChanged: (photos) => _touch(() => _photos = photos),
      onAdd: _newPhoto,
      // The photos of an event carry no prices: nothing to edit.
      onEdit: (_) async => null,
      title: EventsStrings.photosTitle,
      footnote: EventsStrings.photosFootnote,
    );
  }

  // --- Dates ----------------------------------------------------------

  Future<void> _pickFrom() async {
    final picked = await showEventDatePicker(context, initial: _dateFrom);
    if (picked == null || !mounted) return;
    _touch(() {
      _dateFrom = picked;
      final to = _dateTo;
      if (to != null && to.isBefore(picked)) _dateTo = null;
    });
  }

  Future<void> _pickTo() async {
    final picked = await showEventDatePicker(
      context,
      initial: _dateTo ?? _dateFrom,
      first: _dateFrom,
    );
    if (picked == null || !mounted) return;
    if (picked.isBefore(_dateFrom)) {
      FbuToast.show(context, EventsStrings.endBeforeStart);
      return;
    }
    _touch(() => _dateTo = picked);
  }

  // --- Sections -------------------------------------------------------

  Future<void> _addSection() async {
    FocusScope.of(context).unfocus();
    if (_isEdit) {
      await context.push(
        AppRoutes.newSectionFor(widget.groupId, _progress!.event.id),
      );
      return;
    }
    final draft = await openSectionDraft(
      context,
      eventName: _name.text,
      number: _drafts.length + 1,
      participants: _participants,
      me: widget.me,
      dateFrom: _dateFrom,
      dateTo: _dateTo,
    );
    if (draft == null || !mounted) return;
    _touch(() => _drafts.add(_DraftEntry(_nextDraftId++, draft)));
  }

  Future<void> _openSection(int index) async {
    FocusScope.of(context).unfocus();
    if (_isEdit) {
      final section = _savedSections[index];
      await context.push(
        AppRoutes.editSectionFor(widget.groupId, section.eventId, section.id),
      );
      return;
    }
    final entry = _drafts[index];
    final draft = await openSectionDraft(
      context,
      eventName: _name.text,
      number: index + 1,
      participants: _participants,
      me: widget.me,
      dateFrom: _dateFrom,
      dateTo: _dateTo,
      initial: entry.draft,
    );
    if (draft == null || !mounted) return;
    _touch(() => _drafts[index] = _DraftEntry(entry.id, draft));
  }

  void _removeDraft(int index) => _touch(() => _drafts.removeAt(index));

  void _reorderDrafts(int from, int to) => _touch(() {
    final entry = _drafts.removeAt(from);
    _drafts.insert(to, entry);
  });

  Future<void> _reorderSaved(int from, int to) async {
    final progress = _progress;
    if (progress == null || !progress.isAuthor) return;
    final list = [..._savedSections];
    list.insert(to, list.removeAt(from));
    setState(() => _reordered = list);
    try {
      await ref
          .read(eventActionsProvider)
          .reorderSections(progress: progress, sections: list, me: widget.me);
    } catch (error) {
      if (!mounted) return;
      setState(() => _reordered = null);
      FbuToast.show(context, movementFailureMessage(error));
    }
  }

  // --- Saving ---------------------------------------------------------

  List<EventSection> get _sectionsForSummary {
    if (_isEdit) return _savedSections;
    final participants = _participants;
    return [
      for (final (i, e) in _drafts.indexed)
        e.draft.toSection(
          id: '$i',
          eventId: '',
          groupId: widget.groupId,
          createdBy: widget.me,
          members: participants,
          order: i,
        ),
    ];
  }

  bool get _valid {
    final name = _name.text.trim();
    return name.length >= BillDraft.nameMin &&
        name.length <= BillDraft.nameMax &&
        _description.text.trim().length <= BillDraft.descriptionMax &&
        _checked.length >= EventsMetrics.participantsMin &&
        _checked.length <= EventsMetrics.participantsMax &&
        (_dateTo == null || !_dateTo!.isBefore(_dateFrom)) &&
        !_busy;
  }

  GroupEvent _event() {
    final original = _progress?.event;
    final to = _dateTo;
    return GroupEvent(
      id: original?.id ?? '',
      groupId: widget.groupId,
      name: _name.text.trim(),
      description: _description.text.trim(),
      dateFrom: _dateFrom,
      dateTo: to == null || to == _dateFrom ? null : to,
      participantUids: _participants,
      photos: original?.photos ?? const [],
      status: original?.status ?? EventStatus.open,
      settlementVersion: original?.settlementVersion ?? 0,
      settlement: original?.settlement ?? const [],
      createdBy: original?.createdBy ?? widget.me,
    );
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    final actions = ref.read(eventActionsProvider);
    final event = _event();
    try {
      final progress = _progress;
      if (progress != null) {
        final failed = await actions.update(
          progress: progress,
          event: event,
          me: widget.me,
          photos: _photos,
        );
        if (!mounted) return;
        unawaited(HapticFeedback.lightImpact());
        FbuToast.show(
          context,
          failed > 0
              ? EventsStrings.photosNotUploaded(failed)
              : EventsStrings.changesSaved,
          position: FbuToastPosition.aboveActions,
        );
        Navigator.of(context).pop();
        return;
      }
      final participants = _participants;
      final saved = await actions.create(
        event,
        photos: _photos,
        sections: [
          for (final e in _drafts) (draft: e.draft, members: participants),
        ],
      );
      if (!mounted) return;
      unawaited(HapticFeedback.lightImpact());
      FbuToast.show(
        context,
        saved.failedPhotos > 0
            ? EventsStrings.photosNotUploaded(saved.failedPhotos)
            : EventsStrings.createdToast,
        position: FbuToastPosition.aboveActions,
      );
      context.pushReplacement(
        AppRoutes.eventDetailFor(widget.groupId, saved.id),
      );
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = movementFailureMessage(error);
        });
      }
    }
  }

  // --- Build ----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context).base;
    final padding = MediaQuery.paddingOf(context);
    final enabled = !_busy;
    final nameLength = _name.text.trim().length;
    final String? nameError = _name.text.isEmpty
        ? null
        : nameLength < BillDraft.nameMin
        ? EventsStrings.nameTooShort
        : nameLength > BillDraft.nameMax
        ? EventsStrings.nameTooLong
        : null;
    final candidates = _candidates;
    final checkedCount = candidates.where(_checked.contains).length;
    final allChecked = checkedCount == candidates.length;

    final sections = _isEdit ? _savedSections : null;
    final items = [
      if (sections != null)
        for (final s in sections)
          SectionItem(
            id: s.id,
            name: s.name,
            payers: s.payers,
            total: s.total,
            photoUrl: s.cover?.url,
            hasPhotos: s.photos.isNotEmpty,
          )
      else
        for (final e in _drafts)
          SectionItem(
            id: e.id,
            name: e.draft.name.trim().isEmpty
                ? EventsStrings.sectionNumber(_drafts.indexOf(e) + 1)
                : e.draft.name.trim(),
            payers: e.draft.payers,
            total: e.draft.total ?? 0,
            photoUrl: e.draft.photos.firstOrNull?.url,
            hasPhotos: e.draft.photos.isNotEmpty,
          ),
    ];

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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              _isEdit
                                  ? EventsStrings.editEvent
                                  : EventsStrings.newEvent,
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
                              LengthLimitingTextInputFormatter(
                                BillDraft.nameMax,
                              ),
                            ],
                            onChanged: (_) => _touch(() {}),
                            onSubmitted: (_) =>
                                _descriptionFocus.requestFocus(),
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
                              LengthLimitingTextInputFormatter(
                                BillDraft.descriptionMax,
                              ),
                            ],
                            onChanged: (_) => _touch(() {}),
                          ),
                          const SizedBox(height: EventsMetrics.fieldGap),
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: EventDateField(
                                    label: EventsStrings.from,
                                    date: _dateFrom,
                                    enabled: enabled,
                                    onTap: _pickFrom,
                                  ),
                                ),
                                const SizedBox(width: EventsMetrics.fieldGap),
                                Expanded(
                                  child: EventDateField(
                                    label: EventsStrings.to,
                                    date: _dateTo,
                                    enabled: enabled,
                                    onTap: _pickTo,
                                    onClear: () => _touch(() => _dateTo = null),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: tokens.space3),
                          SectionLabel(
                            EventsStrings.participantsSection(
                              checkedCount,
                              candidates.length,
                            ),
                            trailing: allChecked
                                ? null
                                : TextButton(
                                    onPressed: enabled ? _checkAll : null,
                                    style: TextButton.styleFrom(
                                      minimumSize: const Size(
                                        0,
                                        EventsMetrics.touchTarget,
                                      ),
                                    ),
                                    child: Text(
                                      EventsStrings.checkAll,
                                      style: styles.link,
                                    ),
                                  ),
                          ),
                          ParticipantChips(
                            uids: candidates,
                            checked: _checked.toSet(),
                            me: widget.me,
                            enabled: enabled,
                            onToggle: _toggle,
                          ),
                          SizedBox(height: tokens.space3),
                          EventSectionsBlock(
                            items: items,
                            me: widget.me,
                            enabled: enabled,
                            onAdd: _addSection,
                            onTap: _openSection,
                            onReorder: _isEdit
                                ? ((_progress?.isAuthor ?? false)
                                      ? _reorderSaved
                                      : null)
                                : _reorderDrafts,
                            onRemove: _isEdit ? null : _removeDraft,
                          ),
                          if (_error case final message?) ...[
                            SizedBox(height: tokens.space2),
                            SheetError(message),
                          ],
                        ],
                      ),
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
                      leading: CameraButton(
                        photos: _photos,
                        onCamera: _busy
                            ? null
                            : () => _firstPhoto(ReceiptSource.camera),
                        onGallery: _busy
                            ? null
                            : () => _firstPhoto(ReceiptSource.gallery),
                        onPhotos: _busy ? null : _photosSheet,
                        photosLabel: EventsStrings.photosTitle,
                        takeLabel: EventsStrings.takePhoto,
                        chooseLabel: EventsStrings.choosePhoto,
                        countLabel: (count) =>
                            '${EventsStrings.photosTitle}: $count',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            FormBottomBar(
              summary: _Summary(sections: _sectionsForSummary, me: widget.me),
              label: _isEdit
                  ? EventsStrings.saveChanges
                  : EventsStrings.createEvent,
              loadingLabel: _isEdit
                  ? EventsStrings.saving
                  : EventsStrings.creating,
              isLoading: _busy,
              onPressed: _valid ? _save : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// The line above the button: "Te deberán $ 375.000 · gastaste $ 225.000 y
/// pagaste $ 600.000" (or "Deberás", in red), or what to do when there are
/// no sections yet.
class _Summary extends StatelessWidget {
  const _Summary({required this.sections, required this.me});

  final List<EventSection> sections;
  final String me;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context).base;
    final List<InlineSpan> spans;
    if (sections.isEmpty) {
      spans = const [TextSpan(text: EventsStrings.summaryEmpty)];
    } else {
      final ledger = EventLedger.of(sections);
      final balance = ledger.balanceOf(me);
      final tail = EventsStrings.summarySpent(
        ledger.spentBy(me),
        ledger.paidBy(me),
      );
      if (balance == 0) {
        spans = [TextSpan(text: '${EventsStrings.evenSummary} · $tail')];
      } else {
        spans = [
          TextSpan(
            text: balance > 0
                ? EventsStrings.owedPrefix
                : EventsStrings.owePrefix,
          ),
          TextSpan(
            text: MoneyFormat.format(balance.abs()),
            style: styles.summary.copyWith(
              color: balance > 0 ? tokens.positive : tokens.negative,
              fontWeight: FontWeight.w600,
            ),
          ),
          TextSpan(text: ' · $tail'),
        ];
      }
    }
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? EventsMetrics.reducedFade
          : EventsMetrics.chipSelect,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topLeft,
        children: [...previous, ?current],
      ),
      child: Text.rich(
        TextSpan(children: spans),
        key: ValueKey(spans.map((s) => s.toPlainText()).join()),
        style: styles.summary,
      ),
    );
  }
}

/// A closed door: why the form cannot be used, with a button to leave.
class _Closed extends StatelessWidget {
  const _Closed(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context).base;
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
                tooltip: EventsStrings.close,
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
