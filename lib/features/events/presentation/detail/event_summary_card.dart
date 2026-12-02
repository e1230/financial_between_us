import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money_format.dart';
import '../../../balances/presentation/widgets/counting_amount.dart';
import '../../domain/event_progress.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';
import '../widgets/event_status_chip.dart';

/// "Total del evento" with its amount (it counts up to the new value when a
/// section is added) and the state chip, and three columns: Gastaste, Pagaste
/// and what the user will be owed or owes ("Te deberán" / "Deberás" while the
/// event is open; "Te deben" / "Debes", only what is pending, once closed).
class EventSummaryCard extends StatelessWidget {
  const EventSummaryCard({super.key, required this.progress});

  final EventProgress progress;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context);
    final base = styles.base;
    final me = progress.me;
    final ledger = progress.ledger;
    final open = progress.phase == EventPhase.open;

    // The third column: positive green, negative red.
    final int signed = open ? ledger.balanceOf(me) : progress.pendingFor(me);
    final String thirdLabel = signed > 0
        ? (open ? EventsStrings.willOweYou : EventsStrings.owesYou)
        : signed < 0
        ? (open ? EventsStrings.willOwe : EventsStrings.youOwe)
        : EventsStrings.evenColumn;
    final Color thirdColor = signed > 0
        ? tokens.positive
        : signed < 0
        ? tokens.negative
        : tokens.textPrimary;

    Widget column(String label, String value, {Color? color}) => Expanded(
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: styles.statLabel,
            ),
            Text(
              value,
              maxLines: 1,
              softWrap: false,
              style: styles.statValue.copyWith(color: color),
            ),
          ],
        ),
      ),
    );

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
                child: Text(
                  EventsStrings.totalOfEvent,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: styles.statLabel,
                ),
              ),
              EventPhaseChip(phase: progress.phase),
            ],
          ),
          CountingAmount(
            value: ledger.total,
            format: MoneyFormat.format,
            style: base.totalAmount,
            firstDuration: EventsMetrics.totalCount,
            duration: EventsMetrics.totalCount,
          ),
          SizedBox(height: tokens.space2),
          Divider(height: 1, thickness: 1, color: tokens.border),
          SizedBox(height: tokens.space2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              column(
                EventsStrings.spent,
                MoneyFormat.format(ledger.spentBy(me)),
              ),
              const SizedBox(width: EventsMetrics.summaryColumnsGap),
              column(EventsStrings.put, MoneyFormat.format(ledger.paidBy(me))),
              const SizedBox(width: EventsMetrics.summaryColumnsGap),
              column(
                thirdLabel,
                MoneyFormat.format(signed.abs()),
                color: thirdColor,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
