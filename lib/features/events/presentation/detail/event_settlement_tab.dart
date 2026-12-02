import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money_format.dart';
import '../../../balances/presentation/balances_format.dart';
import '../../../balances/presentation/widgets/person_avatar.dart';
import '../../../balances/presentation/widgets/section_label.dart';
import '../../../balances/presentation/widgets/staggered_entry.dart';
import '../../../outings/presentation/outing_guests.dart';
import '../../../outings/presentation/widgets/outing_progress_bar.dart';
import '../../domain/event_progress.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';

/// "Liquidación": "N PAGOS EN LUGAR DE M" with the total to move, a card with
/// a row per payment (who pays whom and how much), and what to expect.
///
/// While the event is open it is a preview (and a reopened one says that
/// closing again respects what was paid); once closed, a bar with how many
/// payments are done and the state of each row.
class EventSettlementTab extends ConsumerWidget {
  const EventSettlementTab({super.key, required this.progress});

  final EventProgress progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context);
    final base = styles.base;
    final rows = progress.rows;
    final open = progress.phase == EventPhase.open;
    final closed = !open;
    final me = progress.me;
    final authorName = outingFirstNameOf(
      context,
      ref,
      progress.event.createdBy,
      me: me,
    );
    final barColor = progress.pendingFor(me) < 0
        ? tokens.negative
        : tokens.positive;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(
          EventsStrings.paymentsInsteadOf(rows.length, progress.naivePairs),
          trailing: Text(
            EventsStrings.toMove(progress.transferTotal),
            style: base.caption.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        if (rows.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: tokens.space1),
            child: Text(EventsStrings.noTransfers, style: styles.hint),
          )
        else
          Material(
            color: tokens.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(tokens.radiusPanel),
            ),
            child: Column(
              children: [
                if (closed)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      tokens.space2,
                      tokens.space2,
                      tokens.space2,
                      tokens.space1,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          EventsStrings.paymentsDone(
                            progress.paidCount,
                            progress.transferCount,
                            progress.transferPaid,
                            progress.transferTotal,
                          ),
                          style: base.caption,
                        ),
                        SizedBox(height: tokens.space1),
                        OutingProgressBar(
                          fraction: progress.fraction,
                          color: barColor,
                          height: EventsMetrics.progressHeight,
                        ),
                      ],
                    ),
                  ),
                for (final (i, row) in rows.indexed) ...[
                  if (i > 0 || closed)
                    Divider(height: 1, thickness: 1, color: tokens.border),
                  StaggeredEntry(
                    key: ValueKey('${row.from}>${row.to}:${row.movementId}'),
                    index: i,
                    duration: EventsMetrics.cardEntry,
                    stagger: EventsMetrics.cardStagger,
                    offset: EventsMetrics.cardEntryOffset,
                    child: _TransferRow(row: row, me: me),
                  ),
                ],
              ],
            ),
          ),
        SizedBox(height: tokens.space2),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.space1),
          child: _Note(progress: progress, authorName: authorName),
        ),
      ],
    );
  }
}

/// What the tab tells under the payments.
class _Note extends StatelessWidget {
  const _Note({required this.progress, required this.authorName});

  final EventProgress progress;
  final String authorName;

  @override
  Widget build(BuildContext context) {
    final styles = EventsTextStyles.of(context);
    final lines = <String>[
      if (progress.phase == EventPhase.open) ...[
        EventsStrings.previewNote,
        if (progress.event.hasBeenClosed) EventsStrings.reopenedNote,
        if (!progress.isAuthor) EventsStrings.closesWhenDone(authorName),
      ],
    ];
    if (lines.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final line in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: EventsMetrics.cardSpacing),
            child: Text(line, style: styles.hint),
          ),
      ],
    );
  }
}

class _TransferRow extends ConsumerWidget {
  const _TransferRow({required this.row, required this.me});

  final TransferRow row;
  final String me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final base = EventsTextStyles.of(context).base;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final from = outingPersonOf(context, ref, row.from);
    final to = outingPersonOf(context, ref, row.to);
    final fromFirst = row.from == me
        ? EventsStrings.you
        : PersonNames.first(from);
    final toFirst = row.to == me ? EventsStrings.you : PersonNames.first(to);
    final text = row.to == me
        ? EventsStrings.paysYou(fromFirst)
        : row.from == me
        ? EventsStrings.youPay(toFirst)
        : EventsStrings.pays(fromFirst, toFirst);
    final mine = row.involves(me);
    final paid = row.state == TransferState.paid;
    final rejected = row.state == TransferState.rejected;
    final amountColor = paid
        ? tokens.textSecondary
        : row.to == me
        ? tokens.positive
        : row.from == me
        ? tokens.negative
        : tokens.textPrimary;
    final String? stateText = switch (row.state) {
      TransferState.preview => null,
      TransferState.pending => EventsStrings.pending,
      TransferState.paid => EventsStrings.paidOn(
        BalancesDates.short(row.paidAt ?? DateTime.now()),
      ),
      TransferState.rejected => EventsStrings.rejected,
    };
    final stateColor = paid
        ? tokens.positive
        : rejected
        ? tokens.negative
        : tokens.textSecondary;
    final spoken = EventsStrings.transferLabel(
      text: EventsStrings.transferSpoken(
        PersonNames.full(from),
        PersonNames.full(to),
        row.to == me,
      ),
      amount: row.amount,
      state: switch (row.state) {
        TransferState.paid => EventsStrings.paidSpoken(
          BalancesDates.spoken(row.paidAt ?? DateTime.now()),
        ),
        TransferState.pending => EventsStrings.pending,
        TransferState.rejected => EventsStrings.rejected,
        TransferState.preview => null,
      },
    );
    return Semantics(
      label: spoken,
      excludeSemantics: true,
      child: ColoredBox(
        color: mine
            ? tokens.textPrimary.withValues(alpha: EventsMetrics.mineRowTint)
            : Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: EventsMetrics.transferRowMinHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: EventsMetrics.rowPaddingH,
              vertical: EventsMetrics.rowPaddingV,
            ),
            child: Row(
              children: [
                PersonAvatar(profile: from, size: EventsMetrics.transferAvatar),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: tokens.space1 / 2),
                  child: Icon(
                    Icons.arrow_forward,
                    size: EventsMetrics.transferArrow,
                    color: tokens.textSecondary,
                  ),
                ),
                PersonAvatar(profile: to, size: EventsMetrics.transferAvatar),
                const SizedBox(width: EventsMetrics.rowGap),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        text,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: base.rowTitle,
                      ),
                      if (stateText != null)
                        AnimatedSwitcher(
                          duration: reduceMotion
                              ? EventsMetrics.reducedFade
                              : EventsMetrics.paidFade,
                          child: Text(
                            stateText,
                            key: ValueKey(row.state),
                            style: base.rowDetail.copyWith(color: stateColor),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: EventsMetrics.rowGap),
                Text(
                  MoneyFormat.format(row.amount),
                  maxLines: 1,
                  softWrap: false,
                  style: base.rowAmount.copyWith(color: amountColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
