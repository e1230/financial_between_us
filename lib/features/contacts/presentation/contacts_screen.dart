import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_tokens.dart';
import '../../balances/domain/balances_overview.dart';
import '../../balances/presentation/widgets/balances_card.dart';
import '../../balances/presentation/widgets/balances_skeleton.dart';
import '../../balances/presentation/widgets/person_row.dart';
import '../../balances/presentation/widgets/staggered_entry.dart';
import '../../groups/presentation/widgets/groups_message.dart';
import '../../payment_accounts/presentation/payment_accounts_metrics.dart';
import '../../payment_accounts/presentation/payment_accounts_text_styles.dart';
import '../../payment_accounts/presentation/widgets/accounts_top_bar.dart';
import '../data/contacts_providers.dart';
import '../domain/contact.dart';
import 'contacts_strings.dart';
import 'dialogs/contact_dialog.dart';
import 'widgets/contacts_empty_view.dart';

/// "Personas externas": the user's private catalog of people without an
/// account, by name, with where they stand with each one. Tapping one opens
/// their balance (where they are also edited or deleted); "+" adds one.
/// Opened from the avatar menu.
class ContactsScreen extends ConsumerWidget {
  const ContactsScreen({super.key});

  static void _open(BuildContext context, ExternalContact contact) =>
      context.push(AppRoutes.contactBalanceFor(contact.id));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = PaymentAccountsTextStyles.of(context);
    final padding = MediaQuery.paddingOf(context);
    final contactsAsync = ref.watch(myContactsProvider);
    final overviewAsync = ref.watch(contactsOverviewProvider);
    final contacts = contactsAsync.value;
    final overview = overviewAsync.value;
    final isEmpty = contacts != null && contacts.isEmpty;

    final Widget content;
    if (isEmpty) {
      content = ContactsEmptyView(onAdd: () => showContactDialog(context));
    } else if (contacts != null && overview != null) {
      content = _ContactsList(
        contacts: contacts,
        overview: overview,
        onOpen: (c) => _open(context, c),
      );
    } else if (contactsAsync.hasError || overviewAsync.hasError) {
      content = GroupsMessage(
        text: ContactsStrings.loadError,
        action: ContactsStrings.retry,
        onAction: () {
          ref.invalidate(contactsCatalogProvider);
          ref.invalidate(contactMovementsProvider);
        },
      );
    } else {
      content = const BalancesSkeleton();
    }

    return Scaffold(
      backgroundColor: tokens.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: padding.top + PaymentAccountsMetrics.barTop),
          AccountsTopBar(
            addTooltip: ContactsStrings.add,
            onAdd: contacts == null ? null : () => showContactDialog(context),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                tokens.space2,
                PaymentAccountsMetrics.titleGap,
                tokens.space2,
                padding.bottom + tokens.space3,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: tokens.space1),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            ContactsStrings.title,
                            style: styles.title,
                          ),
                        ),
                        const SizedBox(
                          height: PaymentAccountsMetrics.subtitleGap,
                        ),
                        Text(ContactsStrings.subtitle, style: styles.subtitle),
                      ],
                    ),
                  ),
                  SizedBox(height: tokens.space3),
                  content,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Every contact by name, with their balance.
class _ContactsList extends StatelessWidget {
  const _ContactsList({
    required this.contacts,
    required this.overview,
    required this.onOpen,
  });

  final List<ExternalContact> contacts;
  final BalancesOverview overview;
  final ValueChanged<ExternalContact> onOpen;

  @override
  Widget build(BuildContext context) {
    final byParty = {
      for (final p in [
        ...overview.owedToMe,
        ...overview.iOwe,
        ...overview.settled,
      ])
        p.uid: p,
    };
    return BalancesCard(
      children: [
        for (final (i, contact) in contacts.indexed)
          StaggeredEntry(
            key: ValueKey(contact.id),
            index: i,
            child: PersonRow(
              person:
                  byParty[contact.partyId] ??
                  PersonBalance(
                    uid: contact.partyId,
                    balance: 0,
                    pendingCount: 0,
                    newCount: 0,
                    groupIds: const [],
                    lastActivityAt: null,
                  ),
              isAllGroups: false,
              groupNames: const {},
              onTap: () => onOpen(contact),
            ),
          ),
      ],
    );
  }
}
