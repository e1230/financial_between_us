import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/fbu_primary_button.dart';
import '../../../../core/widgets/fbu_secondary_button.dart';
import '../events_metrics.dart';
import '../events_strings.dart';

/// What the bar at the bottom of the detail offers.
sealed class EventBarActions {
  const EventBarActions();
}

/// The user is owed: "Recordarle" and "Registrar pago".
final class OwedActions extends EventBarActions {
  const OwedActions({required this.onRemind, required this.onRegister});

  final VoidCallback onRemind;
  final VoidCallback onRegister;
}

/// The user owes: "Pagar mi parte · $ X".
final class OweActions extends EventBarActions {
  const OweActions({required this.amount, required this.onPay});

  final int amount;
  final VoidCallback onPay;
}

/// Fixed bar at the bottom of the detail, over a fade from transparent to
/// the background (the one of Saldos).
class EventActionBar extends StatelessWidget {
  const EventActionBar({super.key, required this.actions});

  final EventBarActions actions;

  /// Height of the bar without the gesture bar inset.
  static const double height =
      EventsMetrics.actionBarTop +
      FbuPrimaryButton.height +
      EventsMetrics.actionBarBottom;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final padding = MediaQuery.paddingOf(context);
    const fade = EventsMetrics.actionBarFade / height;
    final Widget content = switch (actions) {
      OwedActions(:final onRemind, :final onRegister) => Row(
        children: [
          Expanded(
            child: FbuSecondaryButton(
              onPressed: onRemind,
              child: const Text(
                EventsStrings.remind,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const SizedBox(width: EventsMetrics.actionBarGap),
          Expanded(
            child: FbuPrimaryButton(
              onPressed: onRegister,
              child: const Text(
                EventsStrings.registerPayment,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
      OweActions(:final amount, :final onPay) => FbuPrimaryButton(
        onPressed: onPay,
        child: Text(
          EventsStrings.payMyShare(amount),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [tokens.background.withValues(alpha: 0), tokens.background],
          stops: const [0, fade],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          tokens.space2,
          EventsMetrics.actionBarTop,
          tokens.space2,
          EventsMetrics.actionBarBottom + padding.bottom,
        ),
        child: content,
      ),
    );
  }
}
