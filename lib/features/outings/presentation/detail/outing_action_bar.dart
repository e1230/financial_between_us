import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/fbu_primary_button.dart';
import '../../../../core/widgets/fbu_secondary_button.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';

/// What the bar at the bottom of the detail offers.
sealed class OutingBarActions {
  const OutingBarActions();
}

/// The user is owed: "Recordarle" and "Registrar pago".
final class OwedActions extends OutingBarActions {
  const OwedActions({required this.onRemind, required this.onRegister});

  final VoidCallback onRemind;
  final VoidCallback onRegister;
}

/// The user owes: "Pagar mi parte · $ X".
final class OweActions extends OutingBarActions {
  const OweActions({required this.amount, required this.onPay});

  final int amount;
  final VoidCallback onPay;
}

/// Fixed bar at the bottom of the detail, over a fade from transparent to
/// the background (the one of Saldos).
class OutingActionBar extends StatelessWidget {
  const OutingActionBar({super.key, required this.actions});

  final OutingBarActions actions;

  /// Height of the bar without the gesture bar inset.
  static const double height =
      OutingsMetrics.actionBarTop +
      FbuPrimaryButton.height +
      OutingsMetrics.actionBarBottom;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final padding = MediaQuery.paddingOf(context);
    const fade = OutingsMetrics.actionBarFade / height;
    final Widget content = switch (actions) {
      OwedActions(:final onRemind, :final onRegister) => Row(
        children: [
          Expanded(
            child: FbuSecondaryButton(
              onPressed: onRemind,
              child: const Text(
                OutingsStrings.remind,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const SizedBox(width: OutingsMetrics.actionBarGap),
          Expanded(
            child: FbuPrimaryButton(
              onPressed: onRegister,
              child: const Text(
                OutingsStrings.registerPayment,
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
          OutingsStrings.payMyShare(amount),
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
          OutingsMetrics.actionBarTop,
          tokens.space2,
          OutingsMetrics.actionBarBottom + padding.bottom,
        ),
        child: content,
      ),
    );
  }
}
