import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// A 20 dp square checkbox: green with a `onAccent` check when [checked],
/// an outline over [uncheckedFill] otherwise. It fades in [duration] (150
/// ms with `MediaQuery.disableAnimations`). Only draws: the row around it
/// handles taps and semantics.
class FbuCheckbox extends StatelessWidget {
  const FbuCheckbox({
    super.key,
    required this.checked,
    this.duration = defaultDuration,
    this.uncheckedBorder,
    this.uncheckedFill,
    this.borderWidth = defaultBorderWidth,
  });

  final bool checked;
  final Duration duration;

  /// Outline while unchecked; `outlineMuted` by default.
  final Color? uncheckedBorder;

  /// Fill while unchecked; `background` by default.
  final Color? uncheckedFill;
  final double borderWidth;

  static const double size = 20;
  static const double radius = 6;
  static const double checkIcon = 16;
  static const double defaultBorderWidth = 1.5;
  static const Duration defaultDuration = Duration(milliseconds: 120);
  static const Duration reducedDuration = Duration(milliseconds: 150);

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final fade = MediaQuery.disableAnimationsOf(context)
        ? reducedDuration
        : duration;
    return AnimatedContainer(
      duration: fade,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: checked ? tokens.accent : uncheckedFill ?? tokens.background,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: checked
              ? tokens.accent
              : uncheckedBorder ?? tokens.outlineMuted,
          width: borderWidth,
        ),
      ),
      child: AnimatedOpacity(
        duration: fade,
        opacity: checked ? 1 : 0,
        child: Icon(Icons.check, size: checkIcon, color: tokens.onAccent),
      ),
    );
  }
}
