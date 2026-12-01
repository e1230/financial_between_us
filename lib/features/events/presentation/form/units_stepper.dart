import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/user_palette.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';

/// The parts of a participant: `[−] ×2 [+]`. "−" is disabled at 1 and "+"
/// at [EventsMetrics.unitsMax]; above 1 the number takes the `userSoft`
/// color. Passing a `null` [onChanged] disables both buttons.
class UnitsStepper extends StatelessWidget {
  const UnitsStepper({
    super.key,
    required this.units,
    required this.name,
    required this.onChanged,
  });

  final int units;

  /// Who the parts belong to, for the screen reader.
  final String name;
  final ValueChanged<int>? onChanged;

  bool get _canDecrease => onChanged != null && units > 1;
  bool get _canIncrease => onChanged != null && units < EventsMetrics.unitsMax;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final palette = context.userPalette;
    final styles = EventsTextStyles.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? EventsMetrics.reducedFade
        : EventsMetrics.editedFade;

    return Semantics(
      container: true,
      label: EventsStrings.unitsOf(name, units),
      value: '$units',
      increasedValue: _canIncrease ? '${units + 1}' : null,
      decreasedValue: _canDecrease ? '${units - 1}' : null,
      onIncrease: _canIncrease ? () => onChanged!(units + 1) : null,
      onDecrease: _canDecrease ? () => onChanged!(units - 1) : null,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(
            icon: Icons.remove,
            onTap: _canDecrease ? () => onChanged!(units - 1) : null,
          ),
          SizedBox(
            width: EventsMetrics.unitsValueWidth,
            child: AnimatedDefaultTextStyle(
              duration: duration,
              style: styles.rowAmount.copyWith(
                color: units > 1 ? palette.userSoft : tokens.textSecondary,
              ),
              textAlign: TextAlign.center,
              child: Text(
                EventsStrings.unitsLabel(units),
                maxLines: 1,
                softWrap: false,
              ),
            ),
          ),
          _StepButton(
            icon: Icons.add,
            onTap: _canIncrease ? () => onChanged!(units + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return SizedBox(
      width: EventsMetrics.unitsButton,
      height: EventsMetrics.unitsButton,
      child: InkResponse(
        onTap: onTap,
        radius: EventsMetrics.unitsButton / 2,
        child: Center(
          child: Icon(
            icon,
            size: EventsMetrics.unitsIcon,
            color: onTap == null ? tokens.textDisabled : tokens.textPrimary,
          ),
        ),
      ),
    );
  }
}
