import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../outings/presentation/widgets/outing_progress_bar.dart';
import '../../../outings/presentation/widgets/pending_avatars.dart';
import '../../domain/event_progress.dart';
import '../events_labels.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';
import 'event_cover.dart';
import 'event_status_chip.dart';

/// An open or closed event of the list: cover, name, "28 – 30 nov · $
/// 1.350.000" and its people; the state with the number of sections and
/// where the user stands; and, once closed, the progress of the payments
/// (green when the user is owed, red when they owe).
class EventCard extends ConsumerWidget {
  const EventCard({
    super.key,
    required this.progress,
    required this.onTap,
    this.barDelay = Duration.zero,
  });

  final EventProgress progress;
  final VoidCallback onTap;

  /// When the bar starts growing (after the card appears).
  final Duration barDelay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context).base;
    final event = progress.event;
    final dates = eventDates(event);
    final standing = progress.standing;
    final standingLabel = standingText(standing);
    final barColor =
        (standing?.kind == EventStandingKind.owe ||
            standing?.kind == EventStandingKind.oweProjected)
        ? tokens.negative
        : tokens.positive;
    final showBar =
        progress.phase == EventPhase.closed && progress.rows.isNotEmpty;

    return Semantics(
      button: true,
      label: EventsStrings.cardLabel(
        name: event.name,
        dates: dates,
        total: progress.ledger.total,
        sections: progress.sections.length,
        state: phaseText(progress.phase),
        standing: standingLabel,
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
                      firstSection: progress.sections.firstOrNull?.name,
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
                            EventsStrings.meta(dates, progress.ledger.total),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: styles.meta,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: EventsMetrics.cardGap / 2),
                    PendingAvatars(
                      uids: event.participantUids,
                      ring: tokens.surface,
                    ),
                  ],
                ),
                const SizedBox(height: EventsMetrics.cardGap),
                Row(
                  children: [
                    EventPhaseChip(phase: progress.phase),
                    const SizedBox(width: EventsMetrics.cardGap / 2),
                    Flexible(
                      child: Text(
                        EventsStrings.sections(progress.sections.length),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: styles.caption,
                      ),
                    ),
                    if (standing != null) ...[
                      const Spacer(),
                      const SizedBox(width: EventsMetrics.cardGap / 2),
                      Flexible(
                        flex: 2,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: EventStandingChip(standing: standing),
                        ),
                      ),
                    ],
                  ],
                ),
                if (showBar) ...[
                  const SizedBox(height: EventsMetrics.cardGap),
                  OutingProgressBar(
                    fraction: progress.fraction,
                    color: barColor,
                    height: EventsMetrics.progressHeight,
                    delay: barDelay,
                  ),
                  const SizedBox(height: EventsMetrics.cardGap),
                  Text(
                    EventsStrings.paymentsProgress(
                      progress.paidCount,
                      progress.transferCount,
                      progress.transferPaid,
                      progress.transferTotal,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: styles.caption,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
