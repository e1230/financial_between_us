import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money_format.dart';
import '../../domain/event_progress.dart';
import '../events_labels.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';
import 'event_cover.dart';

/// "Saldados · N": a card collapsed by default. Its toggle row (a check in a
/// circle and a chevron that turns 180°) opens the settled events, dimmed,
/// one 64 dp row each with their total.
class SettledEventsSection extends StatefulWidget {
  const SettledEventsSection({
    super.key,
    required this.events,
    required this.onOpen,
  });

  final List<EventProgress> events;
  final ValueChanged<EventProgress> onOpen;

  @override
  State<SettledEventsSection> createState() => _SettledEventsSectionState();
}

class _SettledEventsSectionState extends State<SettledEventsSection> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context).base;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final toggle = Semantics(
      button: true,
      expanded: _open,
      child: InkWell(
        onTap: () => setState(() => _open = !_open),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: EventsMetrics.settledRowHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: EventsMetrics.rowPaddingH,
              vertical: EventsMetrics.rowPaddingV,
            ),
            child: Row(
              children: [
                Container(
                  width: EventsMetrics.settledCover,
                  height: EventsMetrics.settledCover,
                  decoration: BoxDecoration(
                    color: tokens.surfaceVariant,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check,
                    size: EventsMetrics.settledIcon,
                    color: tokens.textSecondary,
                  ),
                ),
                const SizedBox(width: EventsMetrics.rowGap),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        EventsStrings.settledToggle(widget.events.length),
                        style: styles.rowTitle,
                      ),
                      Text(
                        _open ? EventsStrings.hide : EventsStrings.settledHint,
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
                      : EventsMetrics.chevronTurn,
                  child: Icon(
                    Icons.expand_more,
                    size: EventsMetrics.chevron,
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
            ? EventsMetrics.reducedFade
            : EventsMetrics.closedResize,
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            toggle,
            if (_open)
              for (final progress in widget.events) ...[
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: EventsMetrics.dividerInset,
                  color: tokens.border,
                ),
                _FadeIn(
                  key: ValueKey(progress.event.id),
                  child: _SettledRow(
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

class _SettledRow extends StatelessWidget {
  const _SettledRow({required this.progress, required this.onTap});

  final EventProgress progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final styles = EventsTextStyles.of(context).base;
    final event = progress.event;
    final detail = [
      eventDates(event),
      EventsStrings.sections(progress.sections.length),
    ].join(' · ');
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: Opacity(
          opacity: EventsMetrics.settledOpacity,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: EventsMetrics.settledRowHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: EventsMetrics.rowPaddingH,
                vertical: EventsMetrics.rowPaddingV,
              ),
              child: Row(
                children: [
                  EventCover(
                    event: event,
                    firstSection: progress.sections.firstOrNull?.name,
                    size: EventsMetrics.settledCover,
                    iconSize: EventsMetrics.settledIcon,
                    heroTag: eventCoverTag(event.id),
                  ),
                  const SizedBox(width: EventsMetrics.rowGap),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.name,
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
                  const SizedBox(width: EventsMetrics.rowGap),
                  Text(
                    MoneyFormat.format(progress.ledger.total),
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
    duration: EventsMetrics.closedFade,
    builder: (context, value, child) => Opacity(opacity: value, child: child),
    child: child,
  );
}
