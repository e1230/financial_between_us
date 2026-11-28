import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../domain/group_event.dart';
import '../event_labels.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';
import '../widgets/event_cover.dart';

/// The top of the detail: the 64 dp cover (flying from the card), the name
/// (Satoshi 22/28), "22 nov · Low IQ Group" and the description (2 lines
/// with "Ver más").
class EventHeader extends StatefulWidget {
  const EventHeader({
    super.key,
    required this.event,
    required this.groupName,
    this.onCoverTap,
  });

  final GroupEvent event;
  final String groupName;

  /// Opens the photos (only when there are some).
  final VoidCallback? onCoverTap;

  @override
  State<EventHeader> createState() => _EventHeaderState();
}

class _EventHeaderState extends State<EventHeader> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context);
    final event = widget.event;
    final description = event.description.trim();
    final sub = widget.groupName.isEmpty
        ? eventDate(event.date)
        : EventsStrings.detailSub(eventDate(event.date), widget.groupName);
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
                  : EventsStrings.photosTitle,
              child: GestureDetector(
                onTap: widget.onCoverTap,
                child: EventCover(
                  event: event,
                  size: EventsMetrics.detailCover,
                  iconSize: EventsMetrics.detailCoverIcon,
                  heroTag: eventCoverTag(event.id),
                ),
              ),
            ),
            const SizedBox(width: EventsMetrics.detailHeaderGap),
            Expanded(
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        event.name,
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
                maxLines: EventsMetrics.descriptionLines,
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
                        ? EventsMetrics.reducedFade
                        : EventsMetrics.closedResize,
                    alignment: Alignment.topCenter,
                    child: Text(
                      description,
                      maxLines: _expanded
                          ? null
                          : EventsMetrics.descriptionLines,
                      overflow: _expanded ? null : TextOverflow.ellipsis,
                      style: descriptionStyle,
                    ),
                  ),
                  if (overflows || _expanded)
                    TextButton(
                      onPressed: () => setState(() => _expanded = !_expanded),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, EventsMetrics.touchTarget),
                      ),
                      child: Text(
                        _expanded
                            ? EventsStrings.seeLess
                            : EventsStrings.seeMore,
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
