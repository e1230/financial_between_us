import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../outings_metrics.dart';

/// A rounded bar over a `border` track that grows from 0 to [fraction] in
/// 500 ms after [delay] (to its new value when it changes). With
/// `MediaQuery.disableAnimations` it shows the value right away.
class OutingProgressBar extends StatefulWidget {
  const OutingProgressBar({
    super.key,
    required this.fraction,
    required this.color,
    required this.height,
    this.delay = Duration.zero,
  });

  /// From 0 to 1.
  final double fraction;
  final Color color;
  final double height;
  final Duration delay;

  @override
  State<OutingProgressBar> createState() => _OutingProgressBarState();
}

class _OutingProgressBarState extends State<OutingProgressBar> {
  bool _started = false;
  bool _scheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_scheduled) return;
    _scheduled = true;
    // Without animations there is nothing to wait for.
    if (MediaQuery.disableAnimationsOf(context)) {
      _started = true;
      return;
    }
    Future<void>.delayed(widget.delay, () {
      if (mounted) setState(() => _started = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final target = widget.fraction.clamp(0.0, 1.0);
    final value = reduceMotion || _started ? target : 0.0;
    final radius = BorderRadius.circular(widget.height / 2);
    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        height: widget.height,
        child: DecoratedBox(
          decoration: BoxDecoration(color: tokens.border),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: value),
            duration: reduceMotion ? Duration.zero : OutingsMetrics.barGrow,
            curve: OutingsMetrics.entryCurve,
            builder: (context, v, _) => FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: v,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: radius,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
