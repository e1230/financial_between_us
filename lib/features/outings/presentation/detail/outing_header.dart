import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../domain/group_outing.dart';
import '../outing_labels.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';
import '../widgets/outing_cover.dart';

/// The top of the detail: the 64 dp cover (flying from the card), the name
/// (Satoshi 22/28), "22 nov · Low IQ Group" and the description (2 lines
/// with "Ver más").
class OutingHeader extends StatefulWidget {
  const OutingHeader({
    super.key,
    required this.outing,
    required this.groupName,
    this.onCoverTap,
  });

  final GroupOuting outing;
  final String groupName;

  /// Opens the photos (only when there are some).
  final VoidCallback? onCoverTap;

  @override
  State<OutingHeader> createState() => _OutingHeaderState();
}

class _OutingHeaderState extends State<OutingHeader> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final outing = widget.outing;
    final description = outing.description.trim();
    final sub = widget.groupName.isEmpty
        ? outingDate(outing.date)
        : OutingsStrings.detailSub(outingDate(outing.date), widget.groupName);
    final descriptionStyle = styles.detailSub;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Semantics(
              button: widget.onCoverTap != null,
              label: widget.onCoverTap == null
                  ? null
                  : OutingsStrings.photosTitle,
              child: GestureDetector(
                onTap: widget.onCoverTap,
                child: OutingCover(
                  outing: outing,
                  size: OutingsMetrics.detailCover,
                  iconSize: OutingsMetrics.detailCoverIcon,
                  heroTag: outingCoverTag(outing.id),
                ),
              ),
            ),
            const SizedBox(width: OutingsMetrics.detailHeaderGap),
            Expanded(
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        outing.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: styles.detailName,
                      ),
                    ),
                    Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: styles.detailSub,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (description.isNotEmpty) ...[
          SizedBox(height: tokens.space2),
          LayoutBuilder(
            builder: (context, constraints) {
              final painter = TextPainter(
                text: TextSpan(text: description, style: descriptionStyle),
                maxLines: OutingsMetrics.descriptionLines,
                textDirection: Directionality.of(context),
                textScaler: MediaQuery.textScalerOf(context),
              )..layout(maxWidth: constraints.maxWidth);
              final overflows = painter.didExceedMaxLines;
              painter.dispose();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedSize(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? OutingsMetrics.reducedFade
                        : OutingsMetrics.closedResize,
                    alignment: Alignment.topCenter,
                    child: Text(
                      description,
                      maxLines: _expanded
                          ? null
                          : OutingsMetrics.descriptionLines,
                      overflow: _expanded ? null : TextOverflow.ellipsis,
                      style: descriptionStyle,
                    ),
                  ),
                  if (overflows || _expanded)
                    TextButton(
                      onPressed: () => setState(() => _expanded = !_expanded),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, OutingsMetrics.touchTarget),
                      ),
                      child: Text(
                        _expanded
                            ? OutingsStrings.seeLess
                            : OutingsStrings.seeMore,
                        style: styles.link,
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ],
    );
  }
}
