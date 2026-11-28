import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money_format.dart';
import '../../domain/event_progress.dart';
import '../event_labels.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';
import '../widgets/event_progress_bar.dart';
import '../widgets/event_status_chip.dart';

/// "Total de la cuenta" and its amount, who paid and the user's share, the
/// standing chip (or "Cerrado") and a 6 dp bar of what was collected.
class EventSummaryCard extends ConsumerWidget {
  const EventSummaryCard({super.key, required this.progress, required this.me});

  final EventProgress progress;
  final String me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context);
    final event = progress.event;
    final share = event.shareOf(me);
    final payers = event.payers;
    final single = payers.length == 1 ? payers.single.uid : null;

    final String whoPaid;
    if (single == me) {
      whoPaid = EventsStrings.youPaidShare(share);
    } else if (single != null) {
      whoPaid = EventsStrings.paidByShare(
        firstNameOf(ref, single, me: me),
        share,
      );
    } else {
      whoPaid = EventsStrings.paidByManyShare(
        EventsStrings.and([
          for (final p in payers) firstNameOf(ref, p.uid, me: me),
        ]),
        share,
      );
    }

    final closedAt = progress.closedAt;
    final tail = closedAt != null
        ? eventDate(closedAt)
        : EventsStrings.countOf(progress.settledCount, progress.debtorCount);
    final line = single != null && single != me
        ? EventsStrings.carries(
            firstNameOf(ref, single, me: me),
            progress.collected,
            progress.owed,
            tail,
          )
        : EventsStrings.collected(progress.collected, progress.owed, tail);

    return Container(
      padding: const EdgeInsets.all(EventsMetrics.summaryPadding),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(tokens.radiusPanel),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: tokens.space1),
                  child: Text(EventsStrings.total, style: styles.meta),
                ),
              ),
              EventStatusChip(standing: progress.standing),
            ],
          ),
          Text(
            MoneyFormat.format(event.total),
            maxLines: 1,
            softWrap: false,
            style: styles.totalAmount,
          ),
          SizedBox(height: tokens.space1),
          Text(whoPaid, style: styles.detailSub),
          SizedBox(height: tokens.space3),
          EventProgressBar(
            fraction: progress.fraction,
            color: progress.standing.kind == EventStandingKind.youOwe
                ? tokens.negative
                : tokens.positive,
            height: EventsMetrics.detailProgressHeight,
          ),
          SizedBox(height: tokens.space1),
          Text(line, style: styles.meta),
        ],
      ),
    );
  }
}
