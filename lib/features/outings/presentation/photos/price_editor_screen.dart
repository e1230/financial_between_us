import 'dart:async';
import 'dart:io';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/fbu_toast.dart';
import '../../../balances/presentation/balances_format.dart';
import '../../../profile/domain/user_profile.dart';
import '../outing_guests.dart';
import '../../data/outings_providers.dart';
import '../../domain/group_outing.dart';
import '../../domain/photo_draft.dart';
import '../dialogs/confirm_dialog.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';
import '../form/form_bottom_bar.dart';
import 'editor_mark.dart';
import 'mark_sheet.dart';
import 'marks_painter.dart';
import 'member_rail.dart';
import 'photo_image.dart';

/// Opens the price editor for [photo]; completes with the photo and its
/// boxes, or `null` when the user leaves without "Listo".
Future<PhotoDraft?> showPriceEditor(
  BuildContext context, {
  required PhotoDraft photo,
  required List<String> members,
  required String me,
  required int total,
  required int markedElsewhere,
  Map<String, UserProfile>? guests,
}) {
  final editor = PriceEditorScreen(
    photo: photo,
    members: members,
    me: me,
    total: total,
    markedElsewhere: markedElsewhere,
  );
  return Navigator.of(context, rootNavigator: true).push<PhotoDraft>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => guests == null
          ? OutingGuestsScope.carry(context, editor)
          : OutingGuestsScope(guests: guests, child: editor),
    ),
  );
}

/// "Marcar precios": the photo (zoom and pan) with the members of the
/// group on the right. Choosing someone and dragging over the photo draws
/// a box of their color around a price, which is read on the device; when
/// it cannot be read the user is told and can type it. "Listo" returns the
/// photo with its boxes. [guests] are the people without an account of the
/// outing (they also appear on the right); without them, those of the
/// screen that opens it.
class PriceEditorScreen extends ConsumerStatefulWidget {
  const PriceEditorScreen({
    super.key,
    required this.photo,
    required this.members,
    required this.me,
    required this.total,
    required this.markedElsewhere,
  });

  final PhotoDraft photo;

  /// Active members of the group, the user first, then the guests of the
  /// outing (from `OutingGuestsScope`).
  final List<String> members;
  final String me;

  /// Total of the bill (0 while it is not typed).
  final int total;

  /// Whole pesos marked on the other photos of the outing.
  final int markedElsewhere;

  @override
  ConsumerState<PriceEditorScreen> createState() => _PriceEditorScreenState();
}

class _PriceEditorScreenState extends ConsumerState<PriceEditorScreen> {
  final TransformationController _transform = TransformationController();
  late final ImageProvider _image = photoImageOf(widget.photo);
  late List<EditorMark> _marks = [
    for (var i = 0; i < widget.photo.marks.length; i++)
      EditorMark.of(widget.photo.marks[i], i),
  ];
  late int _nextId = _marks.length;
  Size? _size;
  bool _sizeFailed = false;
  bool _changed = false;
  String? _selected;
  Rect _imageRect = Rect.zero;

  /// The box being drawn, in fractions of the photo.
  Offset? _drawFrom;
  Offset? _drawTo;
  double _lastScale = 1;

  @override
  void initState() {
    super.initState();
    final photo = widget.photo;
    if (photo.width > 0 && photo.height > 0) {
      _size = Size(photo.width.toDouble(), photo.height.toDouble());
    } else {
      ref
          .read(photoProcessorProvider)
          .sizeOf(_image)
          .then((size) {
            if (mounted) setState(() => _size = size);
          })
          .catchError((Object _) {
            if (mounted) setState(() => _sizeFailed = true);
          });
    }
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  MarksGeometry get _geometry =>
      MarksGeometry(imageRect: _imageRect, transform: _transform.value);

  Color _colorOf(String uid) {
    final value = readOutingPerson(context, ref, uid)?.colorValue;
    return value == null ? context.tokens.accent : Color(value);
  }

  String _firstOf(String uid) => uid == widget.me
      ? OutingsStrings.you
      : PersonNames.first(readOutingPerson(context, ref, uid));

  String _fullOf(String uid) => uid == widget.me
      ? OutingsStrings.you
      : PersonNames.full(readOutingPerson(context, ref, uid));

  void _select(String uid) =>
      setState(() => _selected = _selected == uid ? null : uid);

  Offset _clamp(Offset p) => Offset(p.dx.clamp(0.0, 1.0), p.dy.clamp(0.0, 1.0));

  void _onScaleStart(ScaleStartDetails d) {
    _lastScale = 1;
    if (d.pointerCount == 1 && _selected != null) {
      _drawFrom = _clamp(_geometry.toPhoto(d.localFocalPoint));
      _drawTo = _drawFrom;
    }
  }

  void _onScaleUpdate(ScaleUpdateDetails d) {
    if (d.pointerCount >= 2) {
      // Two fingers zoom and pan, also while marking.
      setState(() {
        _drawFrom = null;
        _drawTo = null;
      });
      final current = _transform.value;
      final scale = current.getMaxScaleOnAxis();
      final target = (scale * d.scale / _lastScale).clamp(
        1.0,
        OutingsMetrics.editorMaxScale,
      );
      _lastScale = d.scale;
      final by = target / scale;
      final focal = d.localFocalPoint;
      final next =
          Matrix4.translationValues(
              focal.dx + d.focalPointDelta.dx,
              focal.dy + d.focalPointDelta.dy,
              0,
            )
            ..multiply(Matrix4.diagonal3Values(by, by, 1))
            ..multiply(Matrix4.translationValues(-focal.dx, -focal.dy, 0))
            ..multiply(current);
      _transform.value = next;
      return;
    }
    if (_drawFrom != null) {
      setState(() => _drawTo = _clamp(_geometry.toPhoto(d.localFocalPoint)));
    }
  }

  void _onScaleEnd(ScaleEndDetails d) {
    final from = _drawFrom;
    final to = _drawTo;
    final uid = _selected;
    setState(() {
      _drawFrom = null;
      _drawTo = null;
    });
    if (from == null || to == null || uid == null) return;
    final box = Rect.fromPoints(from, to);
    final onScreen = _geometry.toScreen(box);
    if (onScreen.width < OutingsMetrics.minMarkSide ||
        onScreen.height < OutingsMetrics.minMarkSide) {
      return;
    }
    unawaited(_addMark(uid, box));
  }

  Future<void> _addMark(String uid, Rect box) async {
    final mark = EditorMark(id: _nextId++, uid: uid, box: box);
    setState(() {
      _marks = [..._marks, mark];
      _changed = true;
    });
    unawaited(HapticFeedback.selectionClick());
    var updated = mark.copyWith(status: MarkStatus.unreadable);
    try {
      final path = await ref.read(photoProcessorProvider).crop(_image, box);
      final reading = await ref.read(priceReaderProvider).read(path);
      unawaited(_deleteQuietly(path));
      final amount = reading.amount;
      if (amount != null) {
        updated = mark.copyWith(
          amount: amount,
          status: reading.doubtful ? MarkStatus.doubtful : MarkStatus.ok,
          source: PriceSource.read,
        );
      }
    } catch (_) {
      // Unreadable.
    }
    if (!mounted) return;
    setState(() {
      _marks = [
        for (final m in _marks)
          if (m.id == mark.id) updated else m,
      ];
    });
    if (updated.status == MarkStatus.unreadable) {
      FbuToast.show(context, OutingsStrings.unreadableToast);
      SemanticsService.sendAnnouncement(
        View.of(context),
        OutingsStrings.unreadableToast,
        Directionality.of(context),
      );
    }
  }

  static Future<void> _deleteQuietly(String path) async {
    try {
      await File(path).parent.delete(recursive: true);
    } catch (_) {}
  }

  void _onTapUp(TapUpDetails d) {
    final mark = _geometry.hit(_marks, d.localPosition);
    if (mark != null) unawaited(_editMark(mark));
  }

  Future<void> _editMark(EditorMark mark) async {
    if (mark.status == MarkStatus.reading) return;
    final edit = await showMarkSheet(
      context,
      title: OutingsStrings.priceOf(_fullOf(mark.uid)),
      uid: mark.uid,
      amount: mark.amount,
      members: widget.members,
      me: widget.me,
      notice: switch (mark.status) {
        MarkStatus.unreadable => OutingsStrings.unreadableToast,
        MarkStatus.doubtful => OutingsStrings.doubtfulHint,
        _ => null,
      },
    );
    if (edit == null || !mounted) return;
    setState(() {
      _changed = true;
      _marks = [
        for (final m in _marks)
          if (m.id != mark.id)
            m
          else if (!edit.delete)
            m.copyWith(
              uid: edit.uid,
              amount: edit.amount,
              status: MarkStatus.ok,
              source: edit.amount == m.amount && m.status == MarkStatus.ok
                  ? m.source
                  : PriceSource.typed,
            ),
      ];
    });
  }

  Future<void> _close() async {
    if (!_changed || await showDiscardMarksDialog(context)) {
      if (mounted) Navigator.of(context).pop();
    }
  }

  void _done() {
    final size = _size;
    Navigator.of(context).pop(
      PhotoDraft(
        localPath: widget.photo.localPath,
        url: widget.photo.url,
        width: size?.width.round() ?? widget.photo.width,
        height: size?.height.round() ?? widget.photo.height,
        bytes: widget.photo.bytes,
        marks: [for (final m in _marks) m.toMark()],
      ),
    );
  }

  Map<int, MarkStyle> _styles(AppTokens tokens) => {
    for (final m in _marks)
      m.id: switch (m.status) {
        MarkStatus.reading => MarkStyle(
          color: _colorOf(m.uid),
          label: '${_firstOf(m.uid)} · ${OutingsStrings.reading}',
        ),
        MarkStatus.unreadable => MarkStyle(
          color: tokens.warning,
          label: '${_firstOf(m.uid)} · ${OutingsStrings.unreadable}',
          warning: true,
        ),
        MarkStatus.doubtful => MarkStyle(
          color: _colorOf(m.uid),
          label: '${OutingsStrings.markLabel(_firstOf(m.uid), m.amount)} ?',
          warning: true,
        ),
        MarkStatus.ok => MarkStyle(
          color: _colorOf(m.uid),
          label: OutingsStrings.markLabel(_firstOf(m.uid), m.amount),
        ),
      },
  };

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    // Kept while the editor is open (one recognizer, one decoded photo).
    ref
      ..watch(priceReaderProvider)
      ..watch(photoProcessorProvider);
    for (final uid in widget.members) {
      outingPersonOf(context, ref, uid);
    }

    final counts = <String, int>{};
    final totals = <String, int>{};
    for (final m in _marks) {
      counts[m.uid] = (counts[m.uid] ?? 0) + 1;
      totals[m.uid] = (totals[m.uid] ?? 0) + (m.amount ?? 0);
    }
    final marked =
        widget.markedElsewhere +
        _marks.fold<int>(0, (sum, m) => sum + (m.amount ?? 0));
    final pending = _marks.any((m) => !m.isDone);
    final over = widget.total > 0 && marked > widget.total;
    final selected = _selected;

    return PopScope(
      canPop: !_changed,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        backgroundColor: tokens.background,
        body: Column(
          children: [
            SizedBox(height: MediaQuery.paddingOf(context).top),
            SizedBox(
              height: OutingsMetrics.formBarHeight,
              child: Row(
                children: [
                  SizedBox(width: tokens.space1),
                  IconButton(
                    tooltip: OutingsStrings.close,
                    color: tokens.textPrimary,
                    onPressed: _close,
                    icon: const Icon(Icons.close),
                  ),
                  SizedBox(width: tokens.space1),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        OutingsStrings.markPrices,
                        style: styles.barTitle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  Expanded(child: _photoArea(tokens, styles, selected)),
                  MemberRail(
                    members: widget.members,
                    me: widget.me,
                    selected: selected,
                    counts: counts,
                    totals: totals,
                    onSelect: _select,
                  ),
                ],
              ),
            ),
            FormBottomBar(
              summary: Semantics(
                liveRegion: pending || over,
                child: Text(
                  pending
                      ? OutingsStrings.pendingMarks
                      : OutingsStrings.markedOf(marked, widget.total),
                  style: styles.summary.copyWith(
                    color: pending || over ? tokens.warning : null,
                  ),
                ),
              ),
              label: OutingsStrings.done,
              loadingLabel: OutingsStrings.saving,
              isLoading: false,
              onPressed: pending ? null : _done,
            ),
          ],
        ),
      ),
    );
  }

  Widget _photoArea(
    AppTokens tokens,
    OutingsTextStyles styles,
    String? selected,
  ) {
    final size = _size;
    if (size == null) {
      return Center(
        child: _sizeFailed
            ? Text(OutingsStrings.photoError, style: styles.sub)
            : const CircularProgressIndicator(),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = constraints.biggest;
        final fitted = applyBoxFit(BoxFit.contain, size, viewport);
        _imageRect = Alignment.center.inscribe(
          fitted.destination,
          Offset.zero & viewport,
        );
        final photo = SizedBox.fromSize(
          size: viewport,
          child: Image(
            image: _image,
            fit: BoxFit.contain,
            gaplessPlayback: true,
            errorBuilder: (context, error, stackTrace) => const SizedBox(),
          ),
        );
        final marking = selected != null;
        final labelStyle = styles.chip.copyWith(fontWeight: FontWeight.w600);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: _onTapUp,
          onScaleStart: marking ? _onScaleStart : null,
          onScaleUpdate: marking ? _onScaleUpdate : null,
          onScaleEnd: marking ? _onScaleEnd : null,
          child: Stack(
            children: [
              // While marking, one finger draws (the gestures above); the
              // viewer only moves when nobody is chosen.
              if (marking)
                AnimatedBuilder(
                  animation: _transform,
                  builder: (context, child) =>
                      Transform(transform: _transform.value, child: child),
                  child: photo,
                )
              else
                InteractiveViewer(
                  transformationController: _transform,
                  maxScale: OutingsMetrics.editorMaxScale,
                  child: photo,
                ),
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _transform,
                    builder: (context, _) => CustomPaint(
                      painter: MarksPainter(
                        geometry: _geometry,
                        marks: _marks,
                        styles: _styles(tokens),
                        labelStyle: labelStyle,
                        labelTextColor: tokens.onAccent,
                        stroke: OutingsMetrics.markStroke,
                        fill: OutingsMetrics.markFill,
                        labelHeight: OutingsMetrics.markLabelHeight,
                        labelPadding: OutingsMetrics.markLabelPaddingH,
                        labelRadius: OutingsMetrics.markLabelRadius,
                        drawing: _drawFrom == null || _drawTo == null
                            ? null
                            : Rect.fromPoints(_drawFrom!, _drawTo!),
                        drawingColor: selected == null
                            ? null
                            : _colorOf(selected),
                      ),
                    ),
                  ),
                ),
              ),
              // One node per box for screen readers (they do not take
              // touches: an empty box is not hit).
              AnimatedBuilder(
                animation: _transform,
                builder: (context, _) => Stack(
                  children: [
                    for (final m in _marks)
                      Positioned.fromRect(
                        rect: _geometry.toScreen(m.box),
                        child: Semantics(
                          button: true,
                          label: OutingsStrings.markSemantics(
                            _fullOf(m.uid),
                            m.amount,
                          ),
                          onTap: () => _editMark(m),
                          child: const SizedBox.expand(),
                        ),
                      ),
                  ],
                ),
              ),
              Positioned(
                top: tokens.space1,
                left: tokens.space1,
                right: tokens.space1,
                child: _Hint(
                  text: selected == null
                      ? OutingsStrings.chooseMember
                      : OutingsStrings.drawFor(_firstOf(selected)),
                  color: selected == null ? null : _colorOf(selected),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The instruction on top of the photo, tinted with the chosen person's
/// color.
class _Hint extends StatelessWidget {
  const _Hint({required this.text, required this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final tint = color;
    return IgnorePointer(
      child: Align(
        alignment: Alignment.topCenter,
        child: Semantics(
          liveRegion: true,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: tint ?? tokens.surfaceVariant,
              shape: const StadiumBorder(),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.space2,
                vertical: OutingsMetrics.hintPaddingV,
              ),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: styles.chip.copyWith(
                  color: tint == null ? tokens.textPrimary : tokens.onAccent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
