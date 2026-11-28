import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/user_palette.dart';
import '../../../../core/utils/money_format.dart';
import '../../../balances/presentation/widgets/counting_amount.dart';
import '../events_metrics.dart';
import '../events_text_styles.dart';

/// The share of a participant: a 36 dp `surfaceVariant` button of radius 8
/// whose amount counts to its new value (250 ms). Set by hand ([edited]),
/// it gets a 1.5 dp `userSoft` border.
class ShareButton extends StatelessWidget {
  const ShareButton({
    super.key,
    required this.share,
    required this.edited,
    required this.semanticsLabel,
    required this.onTap,
  });

  /// Whole pesos.
  final int share;
  final bool edited;
  final String semanticsLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final palette = context.userPalette;
    final styles = EventsTextStyles.of(context);
    final radius = BorderRadius.circular(EventsMetrics.amountButtonRadius);
    return Semantics(
      button: true,
      label: semanticsLabel,
      value: MoneyFormat.format(share),
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? EventsMetrics.reducedFade
            : EventsMetrics.editedFade,
        decoration: BoxDecoration(
          color: tokens.surfaceVariant,
          borderRadius: radius,
          border: Border.all(
            color: edited ? palette.userSoft : Colors.transparent,
            width: EventsMetrics.editedBorder,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Container(
              height: EventsMetrics.amountButtonHeight,
              padding: const EdgeInsets.symmetric(
                horizontal: EventsMetrics.amountButtonPaddingH,
              ),
              alignment: Alignment.center,
              child: CountingAmount(
                value: share,
                format: MoneyFormat.format,
                style: styles.rowAmount.copyWith(fontWeight: FontWeight.w500),
                firstDuration: Duration.zero,
                duration: EventsMetrics.amountCount,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
