import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money_format.dart';
import '../../domain/outing_progress.dart';
import '../outing_labels.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';
import '../widgets/outing_progress_bar.dart';
import '../widgets/outing_status_chip.dart';

/// "Total de la cuenta" and its amount, who paid and the user's share, the
/// standing chip (or "Cerrada") and a 6 dp bar of what was collected.
class OutingSummaryCard extends ConsumerWidget {
  const OutingSummaryCard({
    super.key,
    required this.progress,
    required this.me,
  });

  final OutingProgress progress;
  final String me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final outing = progress.outing;
    final share = outing.shareOf(me);
    final payers = outing.payers;
    final single = payers.length == 1 ? payers.single.uid : null;

    final String whoPaid;
    if (single == me) {
      whoPaid = OutingsStrings.youPaidShare(share);
    } else if (single != null) {
      whoPaid = OutingsStrings.paidByShare(
        firstNameOf(ref, single, me: me),
        share,
      );
    } else {
      whoPaid = OutingsStrings.paidByManyShare(
        OutingsStrings.and([
          for (final p in payers) firstNameOf(ref, p.uid, me: me),
        ]),
        share,
      );
    }

    final closedAt = progress.closedAt;
    final tail = closedAt != null
        ? outingDate(closedAt)
        : OutingsStrings.countOf(progress.settledCount, progress.debtorCount);
    final line = single != null && single != me
        ? OutingsStrings.carries(
            firstNameOf(ref, single, me: me),
            progress.collected,
            progress.owed,
            tail,
          )
        : OutingsStrings.collected(progress.collected, progress.owed, tail);

    return Container(
      padding: const EdgeInsets.all(OutingsMetrics.summaryPadding),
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
                  child: Text(OutingsStrings.total, style: styles.meta),
                ),
              ),
              OutingStatusChip(standing: progress.standing),
            ],
          ),
          Text(
            MoneyFormat.format(outing.total),
            maxLines: 1,
            softWrap: false,
            style: styles.totalAmount,
          ),
          SizedBox(height: tokens.space1),
          Text(whoPaid, style: styles.detailSub),
          SizedBox(height: tokens.space3),
          OutingProgressBar(
            fraction: progress.fraction,
            color: progress.standing.kind == OutingStandingKind.youOwe
                ? tokens.negative
                : tokens.positive,
            height: OutingsMetrics.detailProgressHeight,
          ),
          SizedBox(height: tokens.space1),
          Text(line, style: styles.meta),
        ],
      ),
    );
  }
}
