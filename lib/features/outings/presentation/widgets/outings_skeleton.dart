import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';

/// Three still cards while the outings load.
class OutingsSkeleton extends StatelessWidget {
  const OutingsSkeleton({super.key});

  static const double _lineHeight = 12;
  static const double _nameWidth = 140;
  static const double _metaWidth = 180;
  static const double _captionWidth = 120;
  static const double _chipWidth = 104;
  static const double _chipHeight = 24;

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
      padding: const EdgeInsets.all(OutingsMetrics.cardPadding),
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
                OutingsMetrics.cover,
                OutingsMetrics.cover,
                radius: tokens.radiusCard,
              ),
              const SizedBox(width: OutingsMetrics.cardGap),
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
          const SizedBox(height: OutingsMetrics.cardGap),
          bar(double.infinity, OutingsMetrics.progressHeight),
          const SizedBox(height: OutingsMetrics.cardGap),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              bar(_captionWidth, _lineHeight),
              bar(_chipWidth, _chipHeight),
            ],
          ),
        ],
      ),
    );

    return Semantics(
      label: OutingsStrings.loading,
      child: ExcludeSemantics(
        child: Column(
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(height: OutingsMetrics.cardSpacing),
              card,
            ],
          ],
        ),
      ),
    );
  }
}
