import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../domain/event_progress.dart';
import '../event_labels.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';
import 'event_cover.dart';
import 'event_progress_bar.dart';
import 'event_status_chip.dart';
import 'pending_avatars.dart';

/// An open event of the list: cover, name, "22 nov · pagaste tú · 6
/// personas" and who still owes; the progress of what was collected (green
/// when the user is owed, red when they owe) and the user's standing.
class EventCard extends ConsumerWidget {
  const EventCard({
    super.key,
    required this.progress,
    required this.me,
    required this.onTap,
    this.barDelay = Duration.zero,
  });

  final EventProgress progress;
  final String me;
  final VoidCallback onTap;

  /// When the bar starts growing (after the card appears).
  final Duration barDelay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context);
    final event = progress.event;
    final date = eventDate(event.date);
    final payer = payerMeta(ref, event, me: me);
    final meta = [
      date,
      payer,
      EventsStrings.people(event.peopleCount),
    ].join(' · ');
    final barColor = progress.standing.kind == EventStandingKind.youOwe
        ? tokens.negative
        : tokens.positive;

    return Semantics(
      button: true,
      label: EventsStrings.cardLabel(
        name: event.name,
        date: date,
        payer: payer,
        people: event.peopleCount,
        collected: progress.collected,
        owed: progress.owed,
        standing: standingText(progress.standing),
      ),
      excludeSemantics: true,
      child: Material(
        color: tokens.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusPanel),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(EventsMetrics.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    EventCover(
                      event: event,
                      size: EventsMetrics.cover,
                      iconSize: EventsMetrics.coverIcon,
                      heroTag: eventCoverTag(event.id),
                    ),
                    const SizedBox(width: EventsMetrics.cardGap),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: styles.cardName,
                          ),
                          Text(
                            meta,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: styles.meta,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: EventsMetrics.cardGap / 2),
                    PendingAvatars(
                      uids: progress.pendingUids,
                      ring: tokens.surface,
                    ),
                  ],
                ),
                const SizedBox(height: EventsMetrics.cardGap),
                EventProgressBar(
                  fraction: progress.fraction,
                  color: barColor,
                  height: EventsMetrics.progressHeight,
                  delay: barDelay,
                ),
                const SizedBox(height: EventsMetrics.cardGap),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        EventsStrings.collectedOf(
                          progress.collected,
                          progress.owed,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: styles.caption,
                      ),
                    ),
                    const SizedBox(width: EventsMetrics.cardGap / 2),
                    EventStatusChip(standing: progress.standing),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
