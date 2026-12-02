import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/fbu_secondary_button.dart';
import '../../../balances/presentation/balances_metrics.dart';
import '../../../balances/presentation/balances_text_styles.dart';
import '../../../balances/presentation/sheets/balances_sheet.dart';
import '../../../balances/presentation/widgets/balances_card.dart';
import '../../../balances/presentation/widgets/balances_skeleton.dart';
import '../../../balances/presentation/widgets/person_avatar.dart';
import '../../../contacts/data/contacts_providers.dart';
import '../../../contacts/domain/contact.dart';
import '../../../contacts/presentation/contacts_strings.dart';
import '../../../contacts/presentation/dialogs/contact_dialog.dart';
import '../outings_strings.dart';
import '../../domain/bill_draft.dart';

/// "Agregar persona externa": the user's contacts that are not in the outing
/// yet ([added] are their `contact:{id}`), and "Nueva persona" to create
/// one. Completes with the chosen guest, or `null` when dismissed.
Future<DraftGuest?> showGuestPicker(
  BuildContext context, {
  required Set<String> added,
}) => showBalancesSheet<DraftGuest>(
  context: context,
  builder: (_) => _GuestPicker(added: added),
);

DraftGuest _guestOf(ExternalContact c) =>
    DraftGuest(uid: c.partyId, name: c.name, colorValue: c.colorValue);

class _GuestPicker extends ConsumerWidget {
  const _GuestPicker({required this.added});

  final Set<String> added;

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final id = await showContactDialog(context);
    if (id == null || !context.mounted) return;
    final contact = await ref.read(contactByIdProvider(id).future);
    if (contact == null || !context.mounted) return;
    Navigator.of(context).pop(_guestOf(contact));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = BalancesTextStyles.of(context);
    final contactsAsync = ref.watch(myContactsProvider);
    final contacts = contactsAsync.value;

    final Widget content;
    if (contacts != null) {
      final left = [
        for (final c in contacts)
          if (!added.contains(c.partyId)) c,
      ];
      content = left.isEmpty
          ? Text(
              contacts.isEmpty
                  ? OutingsStrings.noContactsYet
                  : OutingsStrings.noMoreContacts,
              style: styles.body,
            )
          : BalancesCard(
              children: [
                for (final c in left)
                  _GuestOption(
                    contact: c,
                    onTap: () => Navigator.of(context).pop(_guestOf(c)),
                  ),
              ],
            );
    } else if (contactsAsync.hasError) {
      content = Text(ContactsStrings.loadError, style: styles.body);
    } else {
      content = const BalancesSkeleton();
    }

    return BalancesSheetFrame(
      title: OutingsStrings.pickGuest,
      subtitle: OutingsStrings.pickGuestSubtitle,
      children: [
        content,
        SizedBox(height: tokens.space2),
        FbuSecondaryButton(
          onPressed: contacts == null ? null : () => _create(context, ref),
          child: const Text(OutingsStrings.newGuest),
        ),
      ],
    );
  }
}

class _GuestOption extends StatelessWidget {
  const _GuestOption({required this.contact, required this.onTap});

  final ExternalContact contact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final styles = BalancesTextStyles.of(context);
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: BalancesMetrics.rowMinHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: BalancesMetrics.rowPaddingH,
              vertical: BalancesMetrics.rowPaddingV,
            ),
            child: Row(
              children: [
                PersonAvatar(
                  profile: contact.asProfile,
                  size: BalancesMetrics.avatar,
                ),
                const SizedBox(width: BalancesMetrics.rowGap),
                Expanded(
                  child: Text(
                    contact.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: styles.rowTitle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
