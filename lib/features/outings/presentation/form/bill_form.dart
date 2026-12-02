import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/platform/camera_permission.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/fbu_confirm_dialog.dart';
import '../../../../core/widgets/fbu_toast.dart';
import '../../../auth/presentation/widgets/fbu_text_field.dart';
import '../../../balances/data/balances_providers.dart';
import '../../../balances/data/receipt_picker.dart';
import '../../../balances/presentation/balances_format.dart';
import '../../../balances/presentation/sheets/amount_field.dart';
import '../../../balances/presentation/sheets/balances_sheet.dart';
import '../../../balances/presentation/sheets/movement_failure_message.dart';
import '../../../balances/presentation/widgets/section_label.dart';
import '../../../home/presentation/dialogs/camera_denied_dialog.dart';
import '../../domain/bill_draft.dart';
import '../../domain/outing_splitter.dart';
import '../../domain/photo_draft.dart';
import '../outing_guests.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';
import '../photos/camera_button.dart';
import '../photos/photos_sheet.dart';
import '../photos/price_editor_screen.dart';
import 'form_bottom_bar.dart';
import 'form_summary.dart';
import 'form_top_bar.dart';
import 'guest_picker_sheet.dart';
import 'outing_date_picker.dart';
import 'participants_section.dart';
import 'payers_row.dart';
import 'share_edit_sheet.dart';
import 'total_date_row.dart';
import 'who_paid_sheet.dart';

/// The form of a bill split among people, full screen over the shell and
/// without the arc: name (and description), total and date, who paid, who
/// took part (equal parts, adjustable per person), photos with prices
/// marked, and a fixed bar with the summary and the button.
///
/// It is the form of an outing and of a section of an event: what changes
/// (labels, who can take part, what happens on submit) comes from outside.
class BillForm extends ConsumerStatefulWidget {
  const BillForm({
    super.key,
    required this.initialDraft,
    required this.members,
    required this.me,
    required this.heading,
    required this.barTitle,
    required this.nameLabel,
    required this.nameHint,
    required this.totalLabel,
    required this.submitLabel,
    required this.loadingLabel,
    required this.discardTitle,
    required this.onSubmit,
    this.barSubtitle,
    this.showDescription = true,
    this.isEdit = false,
    this.summaryLine,
  });

  /// What the form starts with: a new bill or the one being edited. Read
  /// once; the form keeps its own draft afterwards.
  final BillDraft initialDraft;

  /// Who can take part, the user first.
  final List<String> members;
  final String me;

  /// "Nueva salida" (the big title).
  final String heading;

  /// The title of the bar once the form scrolls; [barSubtitle] is a small
  /// line above it ("Viaje a Villa de Leyva").
  final String barTitle;
  final String? barSubtitle;
  final String nameLabel;
  final String nameHint;
  final String totalLabel;
  final bool showDescription;
  final bool isEdit;
  final String submitLabel;
  final String loadingLabel;

  /// "¿Descartar la salida?"
  final String discardTitle;

  /// Saves the bill. It leaves the screen itself when it works; an error it
  /// throws is shown in the form (see `movementFailureMessage`).
  final Future<void> Function(BillDraft draft) onSubmit;

  /// Replaces the line above the button while the bill is valid (a
  /// section says "6 partes de $ 55.000 · te toca $ 55.000").
  final List<InlineSpan>? Function(BillDraft draft, OutingSplit split)?
  summaryLine;

  @override
  ConsumerState<BillForm> createState() => _BillFormState();
}

class _BillFormState extends ConsumerState<BillForm> {
  final ScrollController _scroll = ScrollController();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _total = TextEditingController();
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _descriptionFocus = FocusNode();
  final FocusNode _totalFocus = FocusNode();

  late BillDraft _draft;
  bool _dirty = false;

  /// The total follows the prices marked on the photos until the user types
  /// another one (a tip, other charges); clearing it goes back to the sum.
  late bool _totalFromMarks;
  bool _busy = false;
  bool _showTitle = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final draft = _draft = widget.initialDraft;
    _name.text = draft.name;
    _description.text = draft.description;
    _total.text = PesosInputFormatter.format(draft.total);
    _totalFromMarks =
        draft.total == null ||
        (draft.markedTotal > 0 && draft.total == draft.markedTotal);
    _scroll.addListener(() {
      final show = _scroll.offset > OutingsMetrics.scrollTitleAfter;
      if (show != _showTitle) setState(() => _showTitle = show);
    });
    if (!widget.isEdit) {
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

  List<String> get _members => widget.members;
  String get _me => widget.me;

  void _update(BillDraft draft) => setState(() {
    _draft = draft;
    _dirty = true;
    _error = null;
  });

  Future<void> _close() async {
    if (_busy) return;
    if (!_dirty ||
        await showFbuConfirmDialog(
          context,
          title: widget.discardTitle,
          text: OutingsStrings.discardText,
          cancel: OutingsStrings.keepEditing,
          confirm: OutingsStrings.discard,
        )) {
      if (mounted) Navigator.of(context).pop();
    }
  }

  /// Takes or chooses a photo and opens the price editor on it; `null` when
  /// cancelled. A photo whose editor is closed without "Listo" stays,
  /// without prices.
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
    final photo = PhotoDraft(
      localPath: picked.path,
      width: 0,
      height: 0,
      bytes: picked.bytes,
    );
    return await _editPhoto(photo) ?? photo;
  }

  /// The price editor on [photo]; `null` when left without "Listo".
  Future<PhotoDraft?> _editPhoto(PhotoDraft photo) {
    final draft = _draft;
    final elsewhere = draft.photos
        .where((p) => !identical(p, photo))
        .expand((p) => p.marks)
        .fold(0, (sum, m) => sum + m.amount);
    return showPriceEditor(
      context,
      photo: photo,
      members: [..._members, for (final g in draft.guests) g.uid],
      me: _me,
      total: _totalFromMarks ? 0 : draft.total ?? 0,
      markedElsewhere: elsewhere,
      guests: draft.guestProfiles,
    );
  }

  /// The camera (or the gallery) at the top left: opens it right away.
  Future<void> _firstPhoto(ReceiptSource source) async {
    FocusScope.of(context).unfocus();
    final photo = await _newPhoto(source);
    if (photo == null || !mounted) return;
    _setPhotos([..._draft.photos, photo]);
  }

  /// New photos (or new prices on them). While the total follows the
  /// marks, it becomes their sum.
  void _setPhotos(List<PhotoDraft> photos) {
    var next = _draft.withPhotos(photos);
    if (_totalFromMarks) {
      final marked = next.markedTotal;
      final total = marked > 0 ? marked : null;
      next = next.copyWith(total: () => total);
      _total.text = PesosInputFormatter.format(total);
    }
    _update(next);
  }

  /// "Fotos de la salida", from the thumbnail.
  Future<void> _photos() {
    FocusScope.of(context).unfocus();
    return showPhotosSheet(
      context,
      photos: _draft.photos,
      onChanged: _setPhotos,
      onAdd: _newPhoto,
      onEdit: _editPhoto,
    );
  }

  /// "Agregar persona externa": a contact of the user takes part.
  Future<void> _addGuest(BillDraft draft) async {
    FocusScope.of(context).unfocus();
    final guest = await showGuestPicker(
      context,
      added: {for (final g in draft.guests) g.uid},
    );
    if (guest == null || !mounted) return;
    _update(_draft.addGuest(guest));
  }

  Future<void> _pickDate(BillDraft draft) async {
    final picked = await showOutingDatePicker(context, initial: draft.date);
    if (picked != null && mounted) _update(draft.copyWith(date: picked));
  }

  Future<void> _whoPaid(BillDraft draft) async {
    FocusScope.of(context).unfocus();
    final choice = await showWhoPaidSheet(
      context,
      total: draft.total ?? 0,
      members: _members,
      me: _me,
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

  Future<void> _editShare(BillDraft draft, String uid, String title) async {
    FocusScope.of(context).unfocus();
    final edit = await showShareEditSheet(
      context,
      title: title,
      share: draft.split(_members).shareOf(uid) ?? 0,
      fixed: draft.fixed.containsKey(uid),
      note: draft.notes[uid],
    );
    if (edit == null || !mounted) return;
    _update(draft.withShare(uid, edit.share, edit.note));
  }

  Future<void> _submit(BillDraft draft) async {
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSubmit(draft);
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
    final styles = OutingsTextStyles.of(context);
    final padding = MediaQuery.paddingOf(context);
    final draft = _draft;
    final members = _members;
    final split = draft.split(members);
    final valid = draft.isValid(members) && !_busy;
    final nameIssue = _name.text.isEmpty ? null : draft.nameIssue;

    return PopScope(
      canPop: !_dirty && !_busy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        backgroundColor: tokens.background,
        body: OutingGuestsScope(
          guests: draft.guestProfiles,
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: SingleChildScrollView(
                        controller: _scroll,
                        padding: EdgeInsets.fromLTRB(
                          tokens.space3,
                          padding.top + OutingsMetrics.formTitleTop,
                          tokens.space3,
                          tokens.space3,
                        ),
                        child: _fields(
                          tokens: tokens,
                          styles: styles,
                          draft: draft,
                          split: split,
                          nameError: switch (nameIssue) {
                            NameIssue.tooShort => OutingsStrings.nameTooShort,
                            NameIssue.tooLong => OutingsStrings.nameTooLong,
                            _ => null,
                          },
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: FormTopBar(
                        title: _name.text.trim().isEmpty
                            ? widget.barTitle
                            : _name.text.trim(),
                        subtitle: widget.barSubtitle,
                        showTitle: _showTitle,
                        onClose: _close,
                        leading: CameraButton(
                          photos: draft.photos,
                          onCamera: _busy
                              ? null
                              : () => _firstPhoto(ReceiptSource.camera),
                          onGallery: _busy
                              ? null
                              : () => _firstPhoto(ReceiptSource.gallery),
                          onPhotos: _busy ? null : _photos,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              FormBottomBar(
                summary: FormSummary(
                  draft: draft,
                  split: split,
                  me: _me,
                  customLine: widget.summaryLine,
                ),
                label: widget.submitLabel,
                loadingLabel: widget.loadingLabel,
                isLoading: _busy,
                onPressed: valid ? () => _submit(draft) : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fields({
    required AppTokens tokens,
    required OutingsTextStyles styles,
    required BillDraft draft,
    required OutingSplit split,
    required String? nameError,
  }) {
    final enabled = !_busy;
    final members = _members;
    final me = _me;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(widget.heading, style: styles.formTitle),
        ),
        const SizedBox(height: OutingsMetrics.formFieldsGap),
        FbuTextField(
          controller: _name,
          focusNode: _nameFocus,
          label: widget.nameLabel,
          hint: widget.nameHint,
          enabled: enabled,
          errorText: nameError,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          inputFormatters: [
            LengthLimitingTextInputFormatter(BillDraft.nameMax),
          ],
          onChanged: (v) => _update(draft.copyWith(name: v)),
          onSubmitted: (_) => widget.showDescription
              ? _descriptionFocus.requestFocus()
              : _totalFocus.requestFocus(),
        ),
        if (widget.showDescription) ...[
          const SizedBox(height: OutingsMetrics.fieldGap),
          FbuTextField(
            controller: _description,
            focusNode: _descriptionFocus,
            label: OutingsStrings.description,
            hint: OutingsStrings.descriptionHint,
            enabled: enabled,
            maxLines: null,
            minHeight: OutingsMetrics.descriptionMinHeight,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [
              LengthLimitingTextInputFormatter(BillDraft.descriptionMax),
            ],
            onChanged: (v) => _update(draft.copyWith(description: v)),
          ),
        ],
        const SizedBox(height: OutingsMetrics.fieldGap),
        TotalDateRow(
          controller: _total,
          focusNode: _totalFocus,
          date: draft.date,
          enabled: enabled,
          totalLabel: widget.totalLabel,
          onTotal: (v) {
            _totalFromMarks = v == null;
            _update(draft.copyWith(total: () => v));
          },
          onPickDate: () => _pickDate(draft),
        ),
        if (_totalFromMarks && draft.markedTotal > 0) ...[
          SizedBox(height: tokens.space1),
          Semantics(
            liveRegion: true,
            child: Text(OutingsStrings.totalFromMarks, style: styles.summary),
          ),
        ],
        SizedBox(height: tokens.space3),
        const SectionLabel(OutingsStrings.whoPaidSection),
        PayersRow(
          payers: draft.payers,
          me: me,
          onTap: enabled ? () => _whoPaid(draft) : null,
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
            uid,
            uid == me
                ? OutingsStrings.yourShareTitle
                : OutingsStrings.shareOf(_firstName(draft, uid)),
          ),
          onAddGuest: () => _addGuest(draft),
        ),
        if (_error case final message?) ...[
          SizedBox(height: tokens.space2),
          SheetError(message),
        ],
      ],
    );
  }

  String _firstName(BillDraft draft, String uid) => PersonNames.first(
    draft.guestProfiles[uid] ?? readOutingPerson(context, ref, uid),
  );
}
