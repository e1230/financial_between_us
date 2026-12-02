import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money_format.dart';
import '../../domain/outing_progress.dart';
import '../outing_labels.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';
import 'outing_cover.dart';

/// "Cerradas · N": a card collapsed by default. Its toggle row (a check in
/// a circle and a chevron that turns 180°) opens the closed outings, dimmed,
/// one 64 dp row each with their total.
class ClosedOutingsSection extends StatefulWidget {
  const ClosedOutingsSection({
    super.key,
    required this.outings,
    required this.onOpen,
  });

  final List<OutingProgress> outings;
  final ValueChanged<OutingProgress> onOpen;

  @override
  State<ClosedOutingsSection> createState() => _ClosedOutingsSectionState();
}

class _ClosedOutingsSectionState extends State<ClosedOutingsSection> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final toggle = Semantics(
      button: true,
      expanded: _open,
      child: InkWell(
        onTap: () => setState(() => _open = !_open),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: OutingsMetrics.closedRowHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: OutingsMetrics.personRowPaddingH,
              vertical: OutingsMetrics.personRowPaddingV,
            ),
            child: Row(
              children: [
                Container(
                  width: OutingsMetrics.toggleCircle,
                  height: OutingsMetrics.toggleCircle,
                  decoration: BoxDecoration(
                    color: tokens.surfaceVariant,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check,
                    size: OutingsMetrics.toggleIcon,
                    color: tokens.textSecondary,
                  ),
                ),
                const SizedBox(width: OutingsMetrics.personRowGap),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        OutingsStrings.closedToggle(widget.outings.length),
                        style: styles.rowTitle,
                      ),
                      Text(
                        _open ? OutingsStrings.hide : OutingsStrings.closedHint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: styles.rowDetail,
                      ),
                    ],
                  ),
                ),
                AnimatedRotation(
                  turns: _open ? 0.5 : 0,
                  duration: reduceMotion
                      ? Duration.zero
                      : OutingsMetrics.chevronTurn,
                  child: Icon(
                    Icons.expand_more,
                    size: OutingsMetrics.chevron,
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Material(
      color: tokens.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radiusPanel),
      ),
      child: AnimatedSize(
        duration: reduceMotion
            ? OutingsMetrics.reducedFade
            : OutingsMetrics.closedResize,
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            toggle,
            if (_open)
              for (final progress in widget.outings) ...[
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: OutingsMetrics.personDividerInset,
                  color: tokens.border,
                ),
                _FadeIn(
                  key: ValueKey(progress.outing.id),
                  child: _ClosedRow(
                    progress: progress,
                    onTap: () => widget.onOpen(progress),
                  ),
                ),
              ],
          ],
        ),
      ),
    );
  }
}

class _ClosedRow extends StatelessWidget {
  const _ClosedRow({required this.progress, required this.onTap});

  final OutingProgress progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final styles = OutingsTextStyles.of(context);
    final outing = progress.outing;
    final closedAt = progress.closedAt;
    final detail = [
      outingDate(outing.date),
      OutingsStrings.people(outing.peopleCount),
      if (closedAt != null) OutingsStrings.closedOn(outingDate(closedAt)),
    ].join(' · ');
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: Opacity(
          opacity: OutingsMetrics.closedOpacity,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: OutingsMetrics.closedRowHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: OutingsMetrics.personRowPaddingH,
                vertical: OutingsMetrics.personRowPaddingV,
              ),
              child: Row(
                children: [
                  OutingCover(
                    outing: outing,
                    size: OutingsMetrics.closedCover,
                    iconSize: OutingsMetrics.toggleIcon,
                    heroTag: outingCoverTag(outing.id),
                  ),
                  const SizedBox(width: OutingsMetrics.personRowGap),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          outing.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: styles.rowTitle,
                        ),
                        Text(
                          detail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: styles.rowDetail,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: OutingsMetrics.personRowGap),
                  Text(
                    MoneyFormat.format(outing.total),
                    maxLines: 1,
                    softWrap: false,
                    style: styles.rowAmount.copyWith(
                      color: context.tokens.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FadeIn extends StatelessWidget {
  const _FadeIn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: OutingsMetrics.closedFade,
    builder: (context, value, child) => Opacity(opacity: value, child: child),
    child: child,
  );
}
