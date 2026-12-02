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
import '../../data/outings_providers.dart';
import '../../domain/outing_progress.dart';
import '../../domain/group_outing.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';
import '../outing_guests.dart';
import '../widgets/outings_skeleton.dart';
import 'outing_action_bar.dart';
import 'outing_detail_actions.dart';
import 'outing_guest_tile.dart';
import 'outing_header.dart';
import 'outing_payers_card.dart';
import 'outing_person_tile.dart';
import 'outing_summary_card.dart';

/// The detail of an outing, full screen over the shell with the Home arc:
/// its header, the summary, who still owes, who paid and the actions of
/// the user's role. Live: it closes (and opens again) by itself.
class OutingDetailScreen extends ConsumerWidget {
  const OutingDetailScreen({
    super.key,
    required this.groupId,
    required this.outingId,
  });

  final String groupId;
  final String outingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final padding = MediaQuery.paddingOf(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final me = ref.watch(authStateChangesProvider).value?.uid ?? '';
    // Kept loaded for "Recordarle".
    ref.watch(myPaymentAccountsProvider);
    final groupName = ref.watch(groupByIdProvider(groupId)).value?.name ?? '';
    final async = ref.watch(outingDetailProvider(groupId, outingId));
    final progress = async.value;

    OutingDetailActions actionsFor(OutingProgress p) => OutingDetailActions(
      context: context,
      ref: ref,
      progress: p,
      me: me,
      groupName: groupName,
    );

    final Widget body;
    OutingBarActions? bar;
    final List<PopupMenuEntry<VoidCallback>> menu = [];
    if (progress != null && !progress.outing.deleted) {
      final actions = actionsFor(progress);
      bar = switch (progress.standing) {
        OutingStanding(kind: OutingStandingKind.owedToYou) => OwedActions(
          onRemind: actions.remind,
          onRegister: actions.registerPayment,
        ),
        OutingStanding(kind: OutingStandingKind.youOwe, :final amount) =>
          OweActions(amount: amount, onPay: actions.payMyShare),
        _ => null,
      };
      final isAuthor = progress.outing.createdBy == me;
      if (progress.outing.photos.isNotEmpty) {
        menu.add(
          PopupMenuItem(
            value: () =>
                context.push(AppRoutes.outingPhotosFor(groupId, outingId)),
            child: const Text(OutingsStrings.photos),
          ),
        );
      }
      if (isAuthor) {
        menu.add(
          PopupMenuItem(
            value: () =>
                context.push(AppRoutes.editOutingFor(groupId, outingId)),
            child: const Text(OutingsStrings.edit),
          ),
        );
        menu.add(
          PopupMenuItem(
            value: actions.delete,
            child: const Text(OutingsStrings.delete),
          ),
        );
      }
      if (progress.rejectableDebtOf(me) != null) {
        menu.add(
          PopupMenuItem(
            value: actions.rejectMyShare,
            child: const Text(OutingsStrings.rejectMyShare),
          ),
        );
      }
      body = _Content(
        progress: progress,
        me: me,
        groupName: groupName,
        onGuest: progress.outing.createdBy == me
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
          OutingHeader(outing: progress.outing, groupName: groupName),
          SizedBox(height: tokens.space3),
          Text(OutingsStrings.deletedState, style: styles.detailSub),
        ],
      );
    } else if (async.hasError) {
      body = GroupsMessage(
        text: OutingsStrings.loadError,
        action: OutingsStrings.retry,
        onAction: () {
          ref.invalidate(outingByIdProvider(groupId, outingId));
          ref.invalidate(outingDebtsProvider(groupId, outingId));
          ref.invalidate(groupMovementsProvider(groupId));
        },
      );
    } else if (async.hasValue) {
      body = Text(OutingsStrings.notFound, style: styles.detailSub);
    } else {
      body = const OutingsSkeleton();
    }

    final bottomInset = bar == null
        ? padding.bottom + tokens.space3
        : OutingActionBar.height + padding.bottom + tokens.space2;

    return Scaffold(
      backgroundColor: tokens.background,
      body: Stack(
        children: [
          const Positioned.fill(child: ArcBackground()),
          Positioned.fill(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                tokens.space2,
                padding.top + OutingsMetrics.detailHeaderTop,
                tokens.space2,
                bottomInset,
              ),
              child: AnimatedSwitcher(
                duration: reduceMotion
                    ? OutingsMetrics.reducedFade
                    : OutingsMetrics.createFade,
                child: KeyedSubtree(
                  key: ValueKey(
                    progress == null
                        ? (async.hasError ? 'error' : 'loading')
                        : 'content',
                  ),
                  child: OutingGuestsScope(
                    guests: OutingGuestsScope.profilesOf(
                      progress?.outing.participants ?? const [],
                    ),
                    child: body,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: padding.top + OutingsMetrics.headerTopGap,
            left: OutingsMetrics.backLeft,
            right: OutingsMetrics.backLeft,
            child: Row(
              children: [
                IconButton(
                  tooltip: OutingsStrings.back,
                  constraints: const BoxConstraints.tightFor(
                    width: OutingsMetrics.backSize,
                    height: OutingsMetrics.backSize,
                  ),
                  color: tokens.textPrimary,
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back),
                ),
                const Spacer(),
                if (menu.isNotEmpty)
                  PopupMenuButton<VoidCallback>(
                    tooltip: OutingsStrings.more,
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
              child: OutingActionBar(actions: bar),
            ),
        ],
      ),
    );
  }
}

/// "Registrar deuda de {nombre}": the author records what the guest owes
/// them in their private ledger (their share, linked to the outing). Only
/// while the guest is still one of the author's contacts.
Future<void> _registerGuestDebt(
  BuildContext context,
  WidgetRef ref,
  OutingProgress progress,
  OutingParticipant guest,
  String me,
) async {
  final contactId = ContactParty.contactIdOf(guest.uid);
  if (contactId == null) return;
  final contact = await ref.read(contactByIdProvider(contactId).future);
  if (!context.mounted) return;
  if (contact == null || contact.isDeleted) {
    FbuToast.show(context, OutingsStrings.guestNotInContacts);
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
    initialOuting: progress.outing,
  );
  if (id == null || !context.mounted) return;
  await HapticFeedback.lightImpact();
  if (context.mounted) {
    FbuToast.show(
      context,
      OutingsStrings.guestDebtRegistered(contact.name),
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

  final OutingProgress progress;
  final String me;
  final String groupName;
  final ValueChanged<String> onOpenPerson;

  /// Only for the author: registers a guest's share in their private
  /// ledger.
  final ValueChanged<OutingParticipant>? onGuest;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final outing = progress.outing;
    Widget entry(Widget child) => StaggeredEntry(
      index: 0,
      duration: OutingsMetrics.detailEntry,
      offset: OutingsMetrics.detailEntryOffset,
      child: child,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.space1),
          child: OutingHeader(
            outing: outing,
            groupName: groupName,
            onCoverTap: outing.photos.isEmpty
                ? null
                : () => context.push(
                    AppRoutes.outingPhotosFor(outing.groupId, outing.id),
                  ),
          ),
        ),
        SizedBox(height: tokens.space3),
        entry(OutingSummaryCard(progress: progress, me: me)),
        if (outing.payers.length > 1) ...[
          const SizedBox(height: OutingsMetrics.sectionGap),
          entry(OutingPayersCard(outing: outing, me: me)),
        ],
        if (progress.pending.isNotEmpty) ...[
          const SizedBox(height: OutingsMetrics.sectionGap),
          entry(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionLabel(
                  OutingsStrings.pendingSection(progress.pending.length),
                ),
                BalancesCard(
                  dividerInset: OutingsMetrics.personDividerInset,
                  children: [
                    for (final row in progress.pending)
                      OutingPersonTile(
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
          const SizedBox(height: OutingsMetrics.sectionGap),
          entry(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionLabel(OutingsStrings.paidSection(progress.paid.length)),
                BalancesCard(
                  dividerInset: OutingsMetrics.personDividerInset,
                  children: [
                    for (final row in progress.paid)
                      OutingPersonTile(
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
        if (outing.guests case final guests when guests.isNotEmpty) ...[
          const SizedBox(height: OutingsMetrics.sectionGap),
          entry(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionLabel(OutingsStrings.guestsSectionCount(guests.length)),
                BalancesCard(
                  dividerInset: OutingsMetrics.personDividerInset,
                  children: [
                    for (final guest in guests)
                      OutingGuestTile(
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
            child: Text(OutingsStrings.closedFootnote, style: styles.detailSub),
          ),
        ],
      ],
    );
  }
}
