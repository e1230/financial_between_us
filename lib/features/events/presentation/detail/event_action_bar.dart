import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/fbu_primary_button.dart';
import '../../../../core/widgets/fbu_secondary_button.dart';
import '../events_metrics.dart';

/// One button of [EventActionBar].
final class BarButton {
  const BarButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;
}

/// Fixed bar at the bottom of the detail, over a fade from transparent to
/// the background: an optional [secondary] button (grey) and the [primary]
/// one (green).
class EventActionBar extends StatelessWidget {
  const EventActionBar({super.key, required this.primary, this.secondary});

  final BarButton primary;
  final BarButton? secondary;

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
    final secondary = this.secondary;
    Widget label(String text) =>
        Text(text, maxLines: 1, overflow: TextOverflow.ellipsis);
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
        child: Row(
          children: [
            if (secondary != null) ...[
              Expanded(
                child: FbuSecondaryButton(
                  onPressed: secondary.onPressed,
                  child: label(secondary.label),
                ),
              ),
              const SizedBox(width: EventsMetrics.actionBarGap),
            ],
            Expanded(
              child: FbuPrimaryButton(
                onPressed: primary.onPressed,
                child: label(primary.label),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
