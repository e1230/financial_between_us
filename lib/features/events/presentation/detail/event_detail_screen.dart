import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/fbu_toast.dart';
import '../../../auth/data/auth_providers.dart';
import '../../../balances/data/balances_providers.dart';
import '../../../balances/presentation/balances_format.dart';
import '../../../balances/presentation/sheets/register_debt_sheet.dart';
import '../../../contacts/data/contacts_providers.dart';
import '../../../contacts/domain/contact_party.dart';
import '../../../balances/presentation/widgets/balances_card.dart';
import '../../../balances/presentation/widgets/section_label.dart';
import '../../../balances/presentation/widgets/staggered_entry.dart';
import '../../../groups/data/groups_providers.dart';
import '../../../groups/presentation/widgets/groups_message.dart';
import '../../../home/presentation/widgets/arc_background.dart';
import '../../../payment_accounts/data/payment_accounts_providers.dart';
import '../../data/events_providers.dart';
import '../../domain/event_progress.dart';
import '../../domain/group_event.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';
import '../event_guests.dart';
import '../widgets/events_skeleton.dart';
import 'event_action_bar.dart';
import 'event_detail_actions.dart';
import 'event_guest_tile.dart';
import 'event_header.dart';
import 'event_payers_card.dart';
import 'event_person_tile.dart';
import 'event_summary_card.dart';

/// The detail of an event, full screen over the shell with the Home arc:
/// its header, the summary, who still owes, who paid and the actions of
/// the user's role. Live: it closes (and opens again) by itself.
class EventDetailScreen extends ConsumerWidget {
  const EventDetailScreen({
    super.key,
    required this.groupId,
    required this.eventId,
  });

  final String groupId;
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context);
    final padding = MediaQuery.paddingOf(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final me = ref.watch(authStateChangesProvider).value?.uid ?? '';
    // Kept loaded for "Recordarle".
    ref.watch(myPaymentAccountsProvider);
    final groupName = ref.watch(groupByIdProvider(groupId)).value?.name ?? '';
    final async = ref.watch(eventDetailProvider(groupId, eventId));
    final progress = async.value;

    EventDetailActions actionsFor(EventProgress p) => EventDetailActions(
      context: context,
      ref: ref,
      progress: p,
      me: me,
      groupName: groupName,
    );

    final Widget body;
    EventBarActions? bar;
    final List<PopupMenuEntry<VoidCallback>> menu = [];
    if (progress != null && !progress.event.deleted) {
      final actions = actionsFor(progress);
      bar = switch (progress.standing) {
        EventStanding(kind: EventStandingKind.owedToYou) => OwedActions(
          onRemind: actions.remind,
          onRegister: actions.registerPayment,
        ),
        EventStanding(kind: EventStandingKind.youOwe, :final amount) =>
          OweActions(amount: amount, onPay: actions.payMyShare),
        _ => null,
      };
      final isAuthor = progress.event.createdBy == me;
      if (progress.event.photos.isNotEmpty) {
        menu.add(
          PopupMenuItem(
            value: () =>
                context.push(AppRoutes.eventPhotosFor(groupId, eventId)),
            child: const Text(EventsStrings.photos),
          ),
        );
      }
      if (isAuthor) {
        menu.add(
          PopupMenuItem(
            value: () => context.push(AppRoutes.editEventFor(groupId, eventId)),
            child: const Text(EventsStrings.edit),
          ),
        );
        menu.add(
          PopupMenuItem(
            value: actions.delete,
            child: const Text(EventsStrings.delete),
          ),
        );
      }
      if (progress.rejectableDebtOf(me) != null) {
        menu.add(
          PopupMenuItem(
            value: actions.rejectMyShare,
            child: const Text(EventsStrings.rejectMyShare),
          ),
        );
      }
      body = _Content(
        progress: progress,
        me: me,
        groupName: groupName,
        onGuest: progress.event.createdBy == me
            ? (guest) => _registerGuestDebt(context, ref, progress, guest, me)
            : null,
        onOpenPerson: (uid) {
          // The user's own row opens whoever they owe.
          final other = uid == me
              ? progress.pending
                    .where((r) => r.uid == me)
                    .firstOrNull
                    ?.owesTo
                    .keys
                    .firstOrNull
              : uid;
          if (other != null && other != me) {
            context.push(AppRoutes.personBalanceFor(other, groupId));
          }
        },
      );
    } else if (progress != null) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EventHeader(event: progress.event, groupName: groupName),
          SizedBox(height: tokens.space3),
          Text(EventsStrings.deletedState, style: styles.detailSub),
        ],
      );
    } else if (async.hasError) {
      body = GroupsMessage(
        text: EventsStrings.loadError,
        action: EventsStrings.retry,
        onAction: () {
          ref.invalidate(eventByIdProvider(groupId, eventId));
          ref.invalidate(eventDebtsProvider(groupId, eventId));
          ref.invalidate(groupMovementsProvider(groupId));
        },
      );
    } else if (async.hasValue) {
      body = Text(EventsStrings.notFound, style: styles.detailSub);
    } else {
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
                  key: ValueKey(
                    progress == null
                        ? (async.hasError ? 'error' : 'loading')
                        : 'content',
                  ),
                  child: EventGuestsScope(
                    guests: EventGuestsScope.profilesOf(
                      progress?.event.participants ?? const [],
                    ),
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
          if (bar != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: EventActionBar(actions: bar),
            ),
        ],
      ),
    );
  }
}

/// "Registrar deuda de {nombre}": the author records what the guest owes
/// them in their private ledger (their share, linked to the event). Only
/// while the guest is still one of the author's contacts.
Future<void> _registerGuestDebt(
  BuildContext context,
  WidgetRef ref,
  EventProgress progress,
  EventParticipant guest,
  String me,
) async {
  final contactId = ContactParty.contactIdOf(guest.uid);
  if (contactId == null) return;
  final contact = await ref.read(contactByIdProvider(contactId).future);
  if (!context.mounted) return;
  if (contact == null || contact.isDeleted) {
    FbuToast.show(context, EventsStrings.guestNotInContacts);
    return;
  }
  final id = await showRegisterDebtSheet(
    context,
    me: me,
    otherUid: guest.uid,
    otherFullName: contact.name,
    otherFirstName: PersonNames.first(contact.asProfile),
    groups: contactDebtGroups,
    initialAmount: guest.share,
    initialEvent: progress.event,
  );
  if (id == null || !context.mounted) return;
  await HapticFeedback.lightImpact();
  if (context.mounted) {
    FbuToast.show(
      context,
      EventsStrings.guestDebtRegistered(contact.name),
      position: FbuToastPosition.aboveActions,
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.progress,
    required this.me,
    required this.groupName,
    required this.onOpenPerson,
    this.onGuest,
  });

  final EventProgress progress;
  final String me;
  final String groupName;
  final ValueChanged<String> onOpenPerson;

  /// Only for the author: registers a guest's share in their private
  /// ledger.
  final ValueChanged<EventParticipant>? onGuest;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context);
    final event = progress.event;
    Widget entry(Widget child) => StaggeredEntry(
      index: 0,
      duration: EventsMetrics.detailEntry,
      offset: EventsMetrics.detailEntryOffset,
      child: child,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.space1),
          child: EventHeader(
            event: event,
            groupName: groupName,
            onCoverTap: event.photos.isEmpty
                ? null
                : () => context.push(
                    AppRoutes.eventPhotosFor(event.groupId, event.id),
                  ),
          ),
        ),
        SizedBox(height: tokens.space3),
        entry(EventSummaryCard(progress: progress, me: me)),
        if (event.payers.length > 1) ...[
          const SizedBox(height: EventsMetrics.sectionGap),
          entry(EventPayersCard(event: event, me: me)),
        ],
        if (progress.pending.isNotEmpty) ...[
          const SizedBox(height: EventsMetrics.sectionGap),
          entry(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionLabel(
                  EventsStrings.pendingSection(progress.pending.length),
                ),
                BalancesCard(
                  dividerInset: EventsMetrics.personDividerInset,
                  children: [
                    for (final row in progress.pending)
                      EventPersonTile(
                        row: row,
                        me: me,
                        onTap: () => onOpenPerson(row.uid),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
        if (progress.paid.isNotEmpty) ...[
          const SizedBox(height: EventsMetrics.sectionGap),
          entry(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionLabel(EventsStrings.paidSection(progress.paid.length)),
                BalancesCard(
                  dividerInset: EventsMetrics.personDividerInset,
                  children: [
                    for (final row in progress.paid)
                      EventPersonTile(
                        row: row,
                        me: me,
                        onTap: row.uid == me
                            ? null
                            : () => onOpenPerson(row.uid),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
        if (event.guests case final guests when guests.isNotEmpty) ...[
          const SizedBox(height: EventsMetrics.sectionGap),
          entry(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionLabel(EventsStrings.guestsSectionCount(guests.length)),
                BalancesCard(
                  dividerInset: EventsMetrics.personDividerInset,
                  children: [
                    for (final guest in guests)
                      EventGuestTile(
                        guest: guest,
                        onTap: switch (onGuest) {
                          final onTap? => () => onTap(guest),
                          null => null,
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
        if (!progress.isOpen) ...[
          SizedBox(height: tokens.space3),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: tokens.space1),
            child: Text(EventsStrings.closedFootnote, style: styles.detailSub),
          ),
        ],
      ],
    );
  }
}
