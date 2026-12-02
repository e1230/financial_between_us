import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../events_metrics.dart';
import '../events_strings.dart';

/// Three still cards while the events load.
class EventsSkeleton extends StatelessWidget {
  const EventsSkeleton({super.key});

  static const double _lineHeight = 12;
  static const double _nameWidth = 140;
  static const double _metaWidth = 180;
  static const double _chipWidth = 96;
  static const double _chipHeight = 24;
  static const double _captionWidth = 72;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    Widget bar(double width, double height, {double? radius}) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: tokens.surfaceVariant,
        borderRadius: BorderRadius.circular(radius ?? height / 2),
      ),
    );

    final card = Container(
      padding: const EdgeInsets.all(EventsMetrics.cardPadding),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(tokens.radiusPanel),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              bar(
                EventsMetrics.cover,
                EventsMetrics.cover,
                radius: tokens.radiusCard,
              ),
              const SizedBox(width: EventsMetrics.cardGap),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  bar(_nameWidth, _lineHeight),
                  SizedBox(height: tokens.space1),
                  bar(_metaWidth, _lineHeight),
                ],
              ),
            ],
          ),
          const SizedBox(height: EventsMetrics.cardGap),
          Row(
            children: [
              bar(_chipWidth, _chipHeight),
              const SizedBox(width: EventsMetrics.cardGap),
              bar(_captionWidth, _lineHeight),
            ],
          ),
        ],
      ),
    );

    return Semantics(
      label: EventsStrings.loading,
      child: ExcludeSemantics(
        child: Column(
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(height: EventsMetrics.cardSpacing),
              card,
            ],
          ],
        ),
      ),
    );
  }
}
