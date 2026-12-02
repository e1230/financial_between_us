import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../balances/data/balances_providers.dart';
import '../../../balances/presentation/widgets/staggered_entry.dart';
import '../../../groups/data/groups_providers.dart';
import '../../../groups/presentation/widgets/groups_message.dart';
import '../../../home/presentation/widgets/arc_background.dart';
import '../../../outings/presentation/outing_guests.dart';
import '../../../payment_accounts/data/payment_accounts_providers.dart';
import '../../../profile/data/profile_providers.dart';
import '../../../balances/presentation/balances_format.dart';
import '../../data/events_providers.dart';
import '../../domain/event_progress.dart';
import '../../domain/group_event.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';
import '../widgets/events_skeleton.dart';
import 'event_action_bar.dart';
import 'event_detail_actions.dart';
import 'event_header.dart';
import 'event_people_tab.dart';
import 'event_sections_tab.dart';
import 'event_settlement_tab.dart';
import 'event_summary_card.dart';
import 'event_tabs.dart';
import 'person_detail_sheet.dart';
import 'section_detail_sheet.dart';

/// The detail of an event, full screen over the shell with the Home arc: its
/// header, the summary, the tabs (sections, people, settlement) and the
/// actions of the user's role. Live: payments, rejections and new sections
/// show up by themselves.
class EventDetailScreen extends ConsumerStatefulWidget {
  const EventDetailScreen({
    super.key,
    required this.groupId,
    required this.eventId,
  });

  final String groupId;
  final String eventId;

  @override
  ConsumerState<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends ConsumerState<EventDetailScreen> {
  EventTab _tab = EventTab.sections;

  String get _groupId => widget.groupId;
  String get _eventId => widget.eventId;

  void _select(EventTab tab) => setState(() => _tab = tab);

  /// Index of the first photo of [section] in the viewer: the photos of the
  /// event come first, then the ones of each section in order.
  int _photoIndexOf(EventProgress progress, EventSection section) {
    var index = progress.event.photos.length;
    for (final s in progress.sections) {
      if (s.id == section.id) break;
      index += s.photos.length;
    }
    return index;
  }

  void _openSection(
    EventProgress progress,
    EventDetailActions actions,
    EventSection section,
  ) {
    final me = progress.me;
    final canEdit = progress.canEditSection(me, section);
    showSectionSheet(
      context,
      section: section,
      eventPeople: progress.event.participantUids,
      me: me,
      actions: SectionSheetActions(
        onEdit: canEdit ? () => actions.editSection(section) : null,
        onDelete: canEdit ? () => actions.deleteSection(section) : null,
        onGuest: section.createdBy == me
            ? (guest) => actions.registerGuestDebt(section, guest)
            : null,
        onPhotos: section.photos.isEmpty
            ? null
            : () => context.push(
                AppRoutes.eventPhotosFor(
                  _groupId,
                  _eventId,
                  index: _photoIndexOf(progress, section),
                ),
              ),
      ),
    );
  }

  /// The bar of the tab and phase: what the user can do now.
  Widget? _bar(EventProgress progress, EventDetailActions actions) {
    final me = progress.me;
    if (progress.event.deleted) return null;
    if (progress.phase == EventPhase.open) {
      final canAdd = progress.canAddSection(me);
      final add = canAdd
          ? BarButton(
              label: EventsStrings.addSection,
              onPressed: () =>
                  context.push(AppRoutes.newSectionFor(_groupId, _eventId)),
            )
          : null;
      if (_tab == EventTab.settlement && progress.canClose) {
        return EventActionBar(
          primary: BarButton(
            label: EventsStrings.closeEvent,
            onPressed: actions.close,
          ),
        );
      }
      final see = BarButton(
        label: EventsStrings.seeSettlement,
        onPressed: () => _select(EventTab.settlement),
      );
      if (_tab == EventTab.settlement) {
        return add == null ? null : EventActionBar(primary: add);
      }
      return EventActionBar(primary: see, secondary: add);
    }
    // Closed or settled: pay or remind.
    final owed = actions.owedToMe;
    final owe = actions.iOwe;
    if (owed.isNotEmpty) {
      String label = EventsStrings.remind;
      if (owed.length == 1) {
        label = EventsStrings.remindTo(
          PersonNames.first(
            ref.read(userProfileProvider(owed.keys.single)).value,
          ),
        );
      }
      return EventActionBar(
        secondary: BarButton(label: label, onPressed: actions.remind),
        primary: BarButton(
          label: EventsStrings.registerPayment,
          onPressed: actions.registerPayment,
        ),
      );
    }
    if (owe.isNotEmpty) {
      return EventActionBar(
        primary: BarButton(
          label: EventsStrings.payMyShare(owe.values.fold(0, (a, b) => a + b)),
          onPressed: actions.payMyShare,
        ),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context).base;
    final padding = MediaQuery.paddingOf(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    // Kept loaded for "Recordarle".
    ref.watch(myPaymentAccountsProvider);
    final groupName = ref.watch(groupByIdProvider(_groupId)).value?.name ?? '';
    final async = ref.watch(eventDetailProvider(_groupId, _eventId));
    final progress = async.value;
    // Everybody the event names stays loaded: "Recordarle" and "Registrar
    // pago" read their names.
    for (final uid in {
      ...?progress?.event.participantUids,
      for (final r in progress?.rows ?? const <TransferRow>[]) ...[
        r.from,
        r.to,
      ],
    }) {
      ref.watch(userProfileProvider(uid));
    }

    final Widget body;
    Widget? bar;
    final List<PopupMenuEntry<VoidCallback>> menu = [];
    final String state;
    if (progress != null && !progress.event.deleted) {
      state = 'content';
      final actions = EventDetailActions(
        context: context,
        ref: ref,
        progress: progress,
        groupName: groupName,
      );
      bar = _bar(progress, actions);
      final hasPhotos =
          progress.event.photos.isNotEmpty ||
          progress.sections.any((s) => s.photos.isNotEmpty);
      if (hasPhotos) {
        menu.add(
          PopupMenuItem(
            value: () =>
                context.push(AppRoutes.eventPhotosFor(_groupId, _eventId)),
            child: const Text(EventsStrings.photos),
          ),
        );
      }
      if (progress.canEdit) {
        menu.add(
          PopupMenuItem(
            value: () =>
                context.push(AppRoutes.editEventFor(_groupId, _eventId)),
            child: const Text(EventsStrings.edit),
          ),
        );
      }
      if (progress.canReopen) {
        menu.add(
          PopupMenuItem(
            value: actions.reopen,
            child: const Text(EventsStrings.reopen),
          ),
        );
      }
      if (progress.isAuthor) {
        menu.add(
          PopupMenuItem(
            value: actions.delete,
            child: const Text(EventsStrings.delete),
          ),
        );
      }
      body = _Content(
        progress: progress,
        tab: _tab,
        onTab: _select,
        onOpenSection: (section) => _openSection(progress, actions, section),
        onOpenPerson: (uid) =>
            showPersonSheet(context, progress: progress, uid: uid),
        onCover: progress.event.photos.isEmpty
            ? null
            : () => context.push(AppRoutes.eventPhotosFor(_groupId, _eventId)),
      );
    } else if (progress != null) {
      state = 'deleted';
      body = Text(EventsStrings.deletedState, style: styles.detailSub);
    } else if (async.hasError) {
      state = 'error';
      body = GroupsMessage(
        text: EventsStrings.loadError,
        action: EventsStrings.retry,
        onAction: () {
          ref.invalidate(eventByIdProvider(_groupId, _eventId));
          ref.invalidate(eventSectionsProvider(_groupId, _eventId));
          ref.invalidate(eventDebtsProvider(_groupId, _eventId));
          ref.invalidate(groupMovementsProvider(_groupId));
        },
      );
    } else if (async.hasValue) {
      state = 'not-found';
      body = Text(EventsStrings.notFound, style: styles.detailSub);
    } else {
      state = 'loading';
      body = const EventsSkeleton();
    }

    final bottomInset = bar == null
        ? padding.bottom + tokens.space3
        : EventActionBar.height + padding.bottom + tokens.space2;

    return Scaffold(
      backgroundColor: tokens.background,
      body: Stack(
        children: [
          const Positioned.fill(child: ArcBackground()),
          Positioned.fill(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                tokens.space2,
                padding.top + EventsMetrics.detailHeaderTop,
                tokens.space2,
                bottomInset,
              ),
              child: AnimatedSwitcher(
                duration: reduceMotion
                    ? EventsMetrics.reducedFade
                    : EventsMetrics.createFade,
                child: KeyedSubtree(
                  key: ValueKey(state),
                  child: OutingGuestsScope(
                    guests: OutingGuestsScope.profilesOf([
                      for (final s
                          in progress?.sections ?? const <EventSection>[])
                        ...s.participants,
                    ]),
                    child: body,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: padding.top + EventsMetrics.headerTopGap,
            left: EventsMetrics.backLeft,
            right: EventsMetrics.backLeft,
            child: Row(
              children: [
                IconButton(
                  tooltip: EventsStrings.back,
                  constraints: const BoxConstraints.tightFor(
                    width: EventsMetrics.backSize,
                    height: EventsMetrics.backSize,
                  ),
                  color: tokens.textPrimary,
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back),
                ),
                const Spacer(),
                if (menu.isNotEmpty)
                  PopupMenuButton<VoidCallback>(
                    tooltip: EventsStrings.more,
                    icon: Icon(Icons.more_vert, color: tokens.textPrimary),
                    color: tokens.surfaceVariant,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(tokens.radiusCard),
                    ),
                    onSelected: (action) => action(),
                    itemBuilder: (_) => menu,
                  ),
              ],
            ),
          ),
          if (bar != null) Positioned(left: 0, right: 0, bottom: 0, child: bar),
        ],
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.progress,
    required this.tab,
    required this.onTab,
    required this.onOpenSection,
    required this.onOpenPerson,
    required this.onCover,
  });

  final EventProgress progress;
  final EventTab tab;
  final ValueChanged<EventTab> onTab;
  final ValueChanged<EventSection> onOpenSection;
  final ValueChanged<String> onOpenPerson;
  final VoidCallback? onCover;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    Widget entry(Widget child) => StaggeredEntry(
      index: 0,
      duration: EventsMetrics.detailEntry,
      offset: EventsMetrics.detailEntryOffset,
      child: child,
    );
    final Widget tabContent = switch (tab) {
      EventTab.sections => EventSectionsTab(
        progress: progress,
        onOpen: onOpenSection,
      ),
      EventTab.people => EventPeopleTab(
        progress: progress,
        onOpen: onOpenPerson,
      ),
      EventTab.settlement => EventSettlementTab(progress: progress),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.space1),
          child: EventHeader(
            event: progress.event,
            firstSection: progress.sections.firstOrNull?.name,
            onCoverTap: onCover,
          ),
        ),
        SizedBox(height: tokens.space3),
        entry(EventSummaryCard(progress: progress)),
        SizedBox(height: tokens.space2),
        entry(EventTabs(selected: tab, onSelect: onTab)),
        SizedBox(height: tokens.space2),
        AnimatedSwitcher(
          duration: reduceMotion
              ? EventsMetrics.reducedFade
              : EventsMetrics.tabFade,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topCenter,
            children: [...previous, ?current],
          ),
          child: KeyedSubtree(key: ValueKey(tab), child: tabContent),
        ),
      ],
    );
  }
}
