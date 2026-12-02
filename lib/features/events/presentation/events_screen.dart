import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_tokens.dart';
import '../../balances/data/balances_providers.dart';
import '../../balances/presentation/widgets/section_label.dart';
import '../../balances/presentation/widgets/staggered_entry.dart';
import '../../groups/presentation/widgets/groups_message.dart';
import '../../home/presentation/widgets/arc_background.dart';
import '../../outings/presentation/widgets/round_icon_button.dart';
import '../data/events_providers.dart';
import '../domain/event_progress.dart';
import 'events_metrics.dart';
import 'events_strings.dart';
import 'events_text_styles.dart';
import 'widgets/event_card.dart';
import 'widgets/events_empty_view.dart';
import 'widgets/events_skeleton.dart';
import 'widgets/settled_events_section.dart';

/// "Eventos": the plans of the active group with several sections. The open
/// ones first, then the closed ones with payments pending and, collapsed,
/// the settled ones.
///
/// The Home arc stays still behind everything. When the list scrolls, the
/// title shrinks from 28 to 20 and stays pinned; the content passes under it
/// with a clean cut.
class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _create() => context.push(AppRoutes.newEvent);

  void _open(EventProgress progress) => context.push(
    AppRoutes.eventDetailFor(progress.event.groupId, progress.event.id),
  );

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context).base;
    final padding = MediaQuery.paddingOf(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final async = ref.watch(eventsOverviewProvider);
    final overview = async.value;

    final titleTop = padding.top + EventsMetrics.headerTopGap;
    const titleExpanded = EventsMetrics.headerHeight;
    const titleCollapsed = EventsMetrics.titleCollapsedHeight;
    final headerMax =
        titleTop + titleExpanded + EventsMetrics.subLineHeight + tokens.space3;
    final headerMin = titleTop + titleCollapsed + tokens.space1;
    final collapseBy = headerMax - headerMin;

    final Widget body;
    final String state;
    if (overview != null) {
      state = overview.isEmpty ? 'empty' : 'content';
      body = overview.isEmpty
          ? Padding(
              padding: EdgeInsets.only(
                top: (EventsMetrics.emptyTop - headerMax).clamp(0, 1000),
              ),
              child: EventsEmptyView(onCreate: _create),
            )
          : _Content(overview: overview, onOpen: _open);
    } else if (async.hasError) {
      state = 'error';
      body = GroupsMessage(
        text: EventsStrings.loadError,
        action: EventsStrings.retry,
        onAction: () {
          ref.invalidate(groupEventsListProvider);
          ref.invalidate(eventSectionsProvider);
          ref.invalidate(groupMovementsProvider);
          ref.invalidate(eventsOverviewProvider);
        },
      );
    } else if (async.hasValue) {
      state = 'no-group';
      body = Text(EventsStrings.noGroup, style: styles.sub);
    } else {
      state = 'loading';
      body = const EventsSkeleton();
    }

    return Scaffold(
      backgroundColor: tokens.background,
      body: Stack(
        children: [
          const Positioned.fill(child: ArcBackground()),
          Positioned(
            top: headerMin,
            left: 0,
            right: 0,
            bottom: 0,
            child: ClipRect(
              child: SingleChildScrollView(
                controller: _scroll,
                padding: EdgeInsets.fromLTRB(
                  tokens.space2,
                  collapseBy,
                  tokens.space2,
                  padding.bottom + tokens.space3,
                ),
                child: AnimatedSwitcher(
                  duration: reduceMotion
                      ? EventsMetrics.reducedFade
                      : EventsMetrics.createFade,
                  layoutBuilder: (current, previous) => Stack(
                    alignment: Alignment.topCenter,
                    children: [...previous, ?current],
                  ),
                  child: KeyedSubtree(key: ValueKey(state), child: body),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _scroll,
              builder: (context, _) {
                final offset = _scroll.hasClients ? _scroll.offset : 0.0;
                final t = (offset / collapseBy).clamp(0.0, 1.0);
                return _Header(
                  top: titleTop,
                  collapse: t,
                  onCreate: overview == null ? null : _create,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// "Eventos" (28 → 20 while scrolling), its line and the + button, which
/// fade out as the title collapses.
class _Header extends StatelessWidget {
  const _Header({
    required this.top,
    required this.collapse,
    required this.onCreate,
  });

  final double top;

  /// 0 expanded, 1 collapsed.
  final double collapse;
  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context).base;
    final visible = 1 - collapse;
    return Padding(
      padding: EdgeInsets.only(top: top, left: tokens.space3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // As tall as the + button, so the title stays on its line
                // while it shrinks.
                SizedBox(
                  height: EventsMetrics.headerHeight,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Semantics(
                      header: true,
                      child: Text(
                        EventsStrings.title,
                        maxLines: 1,
                        style: TextStyle.lerp(
                          styles.title,
                          styles.titleCollapsed,
                          collapse,
                        ),
                      ),
                    ),
                  ),
                ),
                if (visible > 0)
                  Opacity(
                    opacity: visible,
                    child: Text(
                      EventsStrings.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: styles.sub,
                    ),
                  ),
              ],
            ),
          ),
          if (onCreate != null && visible > 0)
            Padding(
              padding: EdgeInsets.only(
                right: tokens.space2,
                top:
                    (EventsMetrics.headerHeight - EventsMetrics.touchTarget) /
                    2,
              ),
              child: Opacity(
                opacity: visible,
                child: RoundIconButton(
                  icon: Icons.add,
                  tooltip: EventsStrings.newEvent,
                  onPressed: visible < 0.5 ? null : onCreate,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.overview, required this.onOpen});

  final EventsOverview overview;
  final ValueChanged<EventProgress> onOpen;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    Widget group(String label, List<EventProgress> events, int offset) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionLabel(label),
          AnimatedSize(
            duration: reduceMotion
                ? EventsMetrics.reducedFade
                : EventsMetrics.closedResize,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < events.length; i++) ...[
                  if (i > 0) const SizedBox(height: EventsMetrics.cardSpacing),
                  StaggeredEntry(
                    key: ValueKey(events[i].event.id),
                    index: offset + i,
                    duration: EventsMetrics.cardEntry,
                    stagger: EventsMetrics.cardStagger,
                    offset: EventsMetrics.cardEntryOffset,
                    child: EventCard(
                      progress: events[i],
                      barDelay:
                          EventsMetrics.cardEntry +
                          EventsMetrics.cardStagger * (offset + i).clamp(0, 8),
                      onTap: () => onOpen(events[i]),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    }

    final blocks = <Widget>[
      if (overview.open.isNotEmpty)
        group(
          EventsStrings.openSection(overview.open.length),
          overview.open,
          0,
        ),
      if (overview.closed.isNotEmpty)
        group(
          EventsStrings.closedSection(overview.closed.length),
          overview.closed,
          overview.open.length,
        ),
      if (overview.settled.isNotEmpty)
        SettledEventsSection(events: overview.settled, onOpen: onOpen),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, block) in blocks.indexed) ...[
          if (i > 0) const SizedBox(height: EventsMetrics.sectionGap),
          block,
        ],
      ],
    );
  }
}
