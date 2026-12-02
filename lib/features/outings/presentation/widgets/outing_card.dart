import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../domain/outing_progress.dart';
import '../outing_labels.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';
import 'outing_cover.dart';
import 'outing_progress_bar.dart';
import 'outing_status_chip.dart';
import 'pending_avatars.dart';

/// An open outing of the list: cover, name, "22 nov · pagaste tú · 6
/// personas" and who still owes; the progress of what was collected (green
/// when the user is owed, red when they owe) and the user's standing.
class OutingCard extends ConsumerWidget {
  const OutingCard({
    super.key,
    required this.progress,
    required this.me,
    required this.onTap,
    this.barDelay = Duration.zero,
  });

  final OutingProgress progress;
  final String me;
  final VoidCallback onTap;

  /// When the bar starts growing (after the card appears).
  final Duration barDelay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final outing = progress.outing;
    final date = outingDate(outing.date);
    final payer = payerMeta(ref, outing, me: me);
    final meta = [
      date,
      payer,
      OutingsStrings.people(outing.peopleCount),
    ].join(' · ');
    final barColor = progress.standing.kind == OutingStandingKind.youOwe
        ? tokens.negative
        : tokens.positive;

    return Semantics(
      button: true,
      label: OutingsStrings.cardLabel(
        name: outing.name,
        date: date,
        payer: payer,
        people: outing.peopleCount,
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
            padding: const EdgeInsets.all(OutingsMetrics.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    OutingCover(
                      outing: outing,
                      size: OutingsMetrics.cover,
                      iconSize: OutingsMetrics.coverIcon,
                      heroTag: outingCoverTag(outing.id),
                    ),
                    const SizedBox(width: OutingsMetrics.cardGap),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            outing.name,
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
                    const SizedBox(width: OutingsMetrics.cardGap / 2),
                    PendingAvatars(
                      uids: progress.pendingUids,
                      ring: tokens.surface,
                    ),
                  ],
                ),
                const SizedBox(height: OutingsMetrics.cardGap),
                OutingProgressBar(
                  fraction: progress.fraction,
                  color: barColor,
                  height: OutingsMetrics.progressHeight,
                  delay: barDelay,
                ),
                const SizedBox(height: OutingsMetrics.cardGap),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        OutingsStrings.collectedOf(
                          progress.collected,
                          progress.owed,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: styles.caption,
                      ),
                    ),
                    const SizedBox(width: OutingsMetrics.cardGap / 2),
                    OutingStatusChip(standing: progress.standing),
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
