import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';

/// Under "Varias personas": a 4 dp bar of what the payers put over the
/// total (amber until it adds up, then green) and the state, announced by
/// screen readers.
class PayerSumStatus extends StatelessWidget {
  const PayerSumStatus({super.key, required this.sum, required this.total});

  final int sum;
  final int total;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final ok = sum == total;
    final color = ok ? tokens.positive : tokens.warning;
    final text = ok
        ? OutingsStrings.payersOk
        : sum < total
        ? OutingsStrings.payersMissing(total - sum, sum, total)
        : OutingsStrings.payersSurplus(sum - total);
    final fraction = total <= 0 ? 0.0 : (sum / total).clamp(0.0, 1.0);
    final duration = reduceMotion ? Duration.zero : OutingsMetrics.sumBar;
    const radius = BorderRadius.all(
      Radius.circular(OutingsMetrics.sumBarHeight / 2),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: radius,
          child: Container(
            height: OutingsMetrics.sumBarHeight,
            color: tokens.border,
            alignment: Alignment.centerLeft,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: fraction),
              duration: duration,
              curve: OutingsMetrics.entryCurve,
              builder: (context, v, _) => FractionallySizedBox(
                widthFactor: v,
                heightFactor: 1,
                child: AnimatedContainer(
                  duration: reduceMotion
                      ? OutingsMetrics.reducedFade
                      : OutingsMetrics.summaryFade,
                  decoration: BoxDecoration(color: color, borderRadius: radius),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: tokens.space1),
        Semantics(
          liveRegion: true,
          child: AnimatedSwitcher(
            duration: reduceMotion
                ? OutingsMetrics.reducedFade
                : OutingsMetrics.summaryFade,
            child: Text(
              text,
              key: ValueKey(text),
              style: styles.summary.copyWith(color: color),
            ),
          ),
        ),
      ],
    );
  }
}
