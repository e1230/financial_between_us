import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money_format.dart';
import '../../domain/event_progress.dart';
import '../event_labels.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';
import 'event_cover.dart';

/// "Cerrados · N": a card collapsed by default. Its toggle row (a check in
/// a circle and a chevron that turns 180°) opens the closed events, dimmed,
/// one 64 dp row each with their total.
class ClosedEventsSection extends StatefulWidget {
  const ClosedEventsSection({
    super.key,
    required this.events,
    required this.onOpen,
  });

  final List<EventProgress> events;
  final ValueChanged<EventProgress> onOpen;

  @override
  State<ClosedEventsSection> createState() => _ClosedEventsSectionState();
}

class _ClosedEventsSectionState extends State<ClosedEventsSection> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final toggle = Semantics(
      button: true,
      expanded: _open,
      child: InkWell(
        onTap: () => setState(() => _open = !_open),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: EventsMetrics.closedRowHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: EventsMetrics.personRowPaddingH,
              vertical: EventsMetrics.personRowPaddingV,
            ),
            child: Row(
              children: [
                Container(
                  width: EventsMetrics.toggleCircle,
                  height: EventsMetrics.toggleCircle,
                  decoration: BoxDecoration(
                    color: tokens.surfaceVariant,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check,
                    size: EventsMetrics.toggleIcon,
                    color: tokens.textSecondary,
                  ),
                ),
                const SizedBox(width: EventsMetrics.personRowGap),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        EventsStrings.closedToggle(widget.events.length),
                        style: styles.rowTitle,
                      ),
                      Text(
                        _open ? EventsStrings.hide : EventsStrings.closedHint,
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
                  indent: EventsMetrics.personDividerInset,
                  color: tokens.border,
                ),
                _FadeIn(
                  key: ValueKey(progress.event.id),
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

  final EventProgress progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final styles = EventsTextStyles.of(context);
    final event = progress.event;
    final closedAt = progress.closedAt;
    final detail = [
      eventDate(event.date),
      EventsStrings.people(event.peopleCount),
      if (closedAt != null) EventsStrings.closedOn(eventDate(closedAt)),
    ].join(' · ');
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: Opacity(
          opacity: EventsMetrics.closedOpacity,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: EventsMetrics.closedRowHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: EventsMetrics.personRowPaddingH,
                vertical: EventsMetrics.personRowPaddingV,
              ),
              child: Row(
                children: [
                  EventCover(
                    event: event,
                    size: EventsMetrics.closedCover,
                    iconSize: EventsMetrics.toggleIcon,
                    heroTag: eventCoverTag(event.id),
                  ),
                  const SizedBox(width: EventsMetrics.personRowGap),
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
                  const SizedBox(width: EventsMetrics.personRowGap),
                  Text(
                    MoneyFormat.format(event.total),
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
