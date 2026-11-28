import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';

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
    final styles = EventsTextStyles.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final ok = sum == total;
    final color = ok ? tokens.positive : tokens.warning;
    final text = ok
        ? EventsStrings.payersOk
        : sum < total
        ? EventsStrings.payersMissing(total - sum, sum, total)
        : EventsStrings.payersSurplus(sum - total);
    final fraction = total <= 0 ? 0.0 : (sum / total).clamp(0.0, 1.0);
    final duration = reduceMotion ? Duration.zero : EventsMetrics.sumBar;
    const radius = BorderRadius.all(
      Radius.circular(EventsMetrics.sumBarHeight / 2),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: radius,
          child: Container(
            height: EventsMetrics.sumBarHeight,
            color: tokens.border,
            alignment: Alignment.centerLeft,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: fraction),
              duration: duration,
              curve: EventsMetrics.entryCurve,
              builder: (context, v, _) => FractionallySizedBox(
                widthFactor: v,
                heightFactor: 1,
                child: AnimatedContainer(
                  duration: reduceMotion
                      ? EventsMetrics.reducedFade
                      : EventsMetrics.summaryFade,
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
                ? EventsMetrics.reducedFade
                : EventsMetrics.summaryFade,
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
