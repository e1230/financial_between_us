import 'package:material_ui/material_ui.dart';

import '../../domain/group_outing.dart';

/// How the price of a box was found.
enum MarkStatus {
  /// The text recognizer is reading it.
  reading,

  /// Read (or typed).
  ok,

  /// Read, but several numbers were there or the confidence was low.
  doubtful,

  /// Nothing that looks like a price could be read: it must be typed.
  unreadable,
}

/// A box of the price editor: whose it is, where (fractions of the upright
/// photo) and its price once read.
@immutable
final class EditorMark {
  const EditorMark({
    required this.id,
    required this.uid,
    required this.box,
    this.amount,
    this.status = MarkStatus.reading,
    this.source = PriceSource.read,
  });

  factory EditorMark.of(PriceMark mark, int id) => EditorMark(
    id: id,
    uid: mark.uid,
    box: Rect.fromLTWH(mark.left, mark.top, mark.width, mark.height),
    amount: mark.amount,
    status: MarkStatus.ok,
    source: mark.source,
  );

  /// Unique within the editor.
  final int id;
  final String uid;

  /// Fractions (0 to 1) of the photo.
  final Rect box;

  /// Whole pesos, or `null` while reading or when it could not be read.
  final int? amount;
  final MarkStatus status;
  final PriceSource source;

  bool get isDone => amount != null && status != MarkStatus.reading;

  EditorMark copyWith({
    String? uid,
    int? amount,
    MarkStatus? status,
    PriceSource? source,
  }) => EditorMark(
    id: id,
    uid: uid ?? this.uid,
    box: box,
    amount: amount ?? this.amount,
    status: status ?? this.status,
    source: source ?? this.source,
  );

  /// As saved (only when [isDone]).
  PriceMark toMark() => PriceMark(
    uid: uid,
    left: box.left,
    top: box.top,
    width: box.width,
    height: box.height,
    amount: amount!,
    source: source,
  );
}
