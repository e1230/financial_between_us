import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../domain/group_event.dart';
import '../events_labels.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';
import '../widgets/event_cover.dart';

/// The top of the detail: the 64 dp cover (flying from the card), the name
/// (Satoshi 22/28) and "28 – 30 nov · 6 personas".
class EventHeader extends StatelessWidget {
  const EventHeader({
    super.key,
    required this.event,
    required this.firstSection,
    this.onCoverTap,
  });

  final GroupEvent event;

  /// Name of its first section, for the cover icon.
  final String? firstSection;

  /// Opens the photos (only when there are some).
  final VoidCallback? onCoverTap;

  @override
  Widget build(BuildContext context) {
    final styles = EventsTextStyles.of(context).base;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Semantics(
              button: onCoverTap != null,
              label: onCoverTap == null ? null : EventsStrings.photos,
              child: GestureDetector(
                onTap: onCoverTap,
                child: EventCover(
                  event: event,
                  firstSection: firstSection,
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
                      EventsStrings.detailSub(
                        eventDates(event),
                        event.participantUids.length,
                      ),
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
        if (event.description.trim().isNotEmpty) ...[
          SizedBox(height: context.tokens.space2),
          Text(
            event.description.trim(),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: styles.detailSub,
          ),
        ],
      ],
    );
  }
}
