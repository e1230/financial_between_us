import 'package:material_ui/material_ui.dart';

import 'editor_mark.dart';

/// How one box looks.
@immutable
final class MarkStyle {
  const MarkStyle({
    required this.color,
    required this.label,
    this.warning = false,
  });

  /// The person's color (or amber when it needs attention).
  final Color color;

  /// "Juli · $ 32.000", "Leyendo…", "No se lee".
  final String label;

  /// Dashed border: the price is missing or must be checked.
  final bool warning;
}

/// Where the boxes of a photo are on the screen: the photo sits in
/// [imageRect] of the viewport and the viewer applies [transform].
@immutable
final class MarksGeometry {
  const MarksGeometry({required this.imageRect, required this.transform});

  final Rect imageRect;
  final Matrix4 transform;

  /// [box] (fractions of the photo) in viewport coordinates.
  Rect toScreen(Rect box) => MatrixUtils.transformRect(
    transform,
    Rect.fromLTWH(
      imageRect.left + box.left * imageRect.width,
      imageRect.top + box.top * imageRect.height,
      box.width * imageRect.width,
      box.height * imageRect.height,
    ),
  );

  /// A viewport point as fractions of the photo (may fall outside 0–1).
  Offset toPhoto(Offset viewport) {
    final inverse = Matrix4.tryInvert(transform) ?? Matrix4.identity();
    final scene = MatrixUtils.transformPoint(inverse, viewport);
    return Offset(
      (scene.dx - imageRect.left) / imageRect.width,
      (scene.dy - imageRect.top) / imageRect.height,
    );
  }

  /// The topmost box of [marks] under the viewport point [point].
  EditorMark? hit(List<EditorMark> marks, Offset point) {
    for (final mark in marks.reversed) {
      if (toScreen(mark.box).inflate(8).contains(point)) return mark;
    }
    return null;
  }
}

/// Paints the boxes in viewport coordinates, so the border and the label
/// keep their size (and stay legible) at any zoom: a 2 dp border in the
/// person's color over a 14 % fill and a label above the box with the
/// color as background and dark text.
class MarksPainter extends CustomPainter {
  MarksPainter({
    required this.geometry,
    required this.marks,
    required this.styles,
    required this.labelStyle,
    required this.labelTextColor,
    required this.stroke,
    required this.fill,
    required this.labelHeight,
    required this.labelPadding,
    required this.labelRadius,
    this.drawing,
    this.drawingColor,
  });

  final MarksGeometry geometry;
  final List<EditorMark> marks;
  final Map<int, MarkStyle> styles;
  final TextStyle labelStyle;
  final Color labelTextColor;
  final double stroke;
  final double fill;
  final double labelHeight;
  final double labelPadding;
  final double labelRadius;

  /// The box being drawn, in fractions of the photo.
  final Rect? drawing;
  final Color? drawingColor;

  @override
  void paint(Canvas canvas, Size size) {
    for (final mark in marks) {
      final style = styles[mark.id];
      if (style == null) continue;
      _box(canvas, geometry.toScreen(mark.box), style.color, style.warning);
      _label(canvas, size, geometry.toScreen(mark.box), style);
    }
    final current = drawing;
    final color = drawingColor;
    if (current != null && color != null) {
      _box(canvas, geometry.toScreen(current), color, false);
    }
  }

  void _box(Canvas canvas, Rect rect, Color color, bool dashed) {
    canvas.drawRect(rect, Paint()..color = color.withValues(alpha: fill));
    final border = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    if (!dashed) {
      canvas.drawRect(rect, border);
      return;
    }
    const dash = 6.0;
    final path = Path()..addRect(rect);
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += dash * 2) {
        canvas.drawPath(metric.extractPath(d, d + dash), border);
      }
    }
  }

  void _label(Canvas canvas, Size size, Rect rect, MarkStyle style) {
    final painter = TextPainter(
      text: TextSpan(
        text: style.label,
        style: labelStyle.copyWith(color: labelTextColor),
      ),
      maxLines: 1,
      ellipsis: '…',
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width - labelPadding * 2);
    final width = painter.width + labelPadding * 2;
    // Above the box; below it when there is no room.
    var top = rect.top - labelHeight;
    if (top < 0) top = rect.bottom;
    final left = rect.left.clamp(0.0, size.width - width);
    final bubble = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, width, labelHeight),
      Radius.circular(labelRadius),
    );
    canvas.drawRRect(bubble, Paint()..color = style.color);
    painter
      ..paint(
        canvas,
        Offset(left + labelPadding, top + (labelHeight - painter.height) / 2),
      )
      ..dispose();
  }

  @override
  bool shouldRepaint(MarksPainter old) =>
      old.geometry.transform != geometry.transform ||
      old.geometry.imageRect != geometry.imageRect ||
      old.marks != marks ||
      old.styles != styles ||
      old.drawing != drawing;
}
