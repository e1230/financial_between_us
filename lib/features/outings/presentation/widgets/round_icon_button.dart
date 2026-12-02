import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../outings_metrics.dart';

/// A 44 dp circle (white at 6 % with a 1 dp white border at 12 %) with a
/// 22 dp icon, inside a 48 dp touch target: "+" of the list and, later, the
/// camera of the form.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        label: tooltip,
        excludeSemantics: true,
        child: SizedBox.square(
          dimension: OutingsMetrics.touchTarget,
          child: Center(
            child: Material(
              color: tokens.textPrimary.withValues(
                alpha: OutingsMetrics.roundButtonFill,
              ),
              shape: CircleBorder(
                side: BorderSide(
                  color: tokens.textPrimary.withValues(
                    alpha: OutingsMetrics.roundButtonStroke,
                  ),
                  width: OutingsMetrics.roundButtonBorder,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed,
                child: SizedBox.square(
                  dimension: OutingsMetrics.roundButton,
                  child: Icon(
                    icon,
                    size: OutingsMetrics.roundButtonIcon,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
