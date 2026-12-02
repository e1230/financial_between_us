import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/data/firestore_providers.dart';
import '../../auth/data/auth_providers.dart';
import '../../balances/domain/balances_overview.dart';
import '../../balances/domain/ledger_movement.dart';
import '../../profile/data/profile_providers.dart';
import '../../profile/domain/user_profile.dart';
import '../domain/contact.dart';
import '../domain/contact_party.dart';
import 'contact_movements_repository.dart';
import 'contacts_repository.dart';

part 'contacts_providers.g.dart';

@Riverpod(keepAlive: true)
ContactsRepository contactsRepository(Ref ref) =>
    FirestoreContactsRepository(ref.watch(firebaseFirestoreProvider));

/// The private ledger with the contacts. It never notifies anyone.
@Riverpod(keepAlive: true)
ContactMovementsRepository contactMovementsRepository(Ref ref) =>
    FirestoreContactMovementsRepository(ref.watch(firebaseFirestoreProvider));

/// Every contact of the signed-in user, the deleted ones included (their
/// old movements still show their name), by name. Empty when signed out.
@Riverpod(keepAlive: true)
Stream<List<ExternalContact>> contactsCatalog(Ref ref) async* {
  final user = await ref.watch(authStateChangesProvider.future);
  if (user == null) {
    yield const [];
    return;
  }
  yield* ref.watch(contactsRepositoryProvider).watch(user.uid);
}

/// The contacts of the signed-in user that are not deleted, by name.
@riverpod
Future<List<ExternalContact>> myContacts(Ref ref) async => [
  for (final c in await ref.watch(contactsCatalogProvider.future))
    if (!c.isDeleted) c,
];

/// The contact [contactId] (deleted or not), or `null` when it does not
/// exist.
@riverpod
Future<ExternalContact?> contactById(Ref ref, String contactId) async {
  final contacts = await ref.watch(contactsCatalogProvider.future);
  return contacts.where((c) => c.id == contactId).firstOrNull;
}

/// How a party of a ledger or an outing looks: the profile of a user, or a
/// contact drawn like one (see [ContactParty.profileOf]). `null` while it
/// loads or when it does not exist.
@riverpod
Stream<UserProfile?> partyProfile(Ref ref, String id) async* {
  final contactId = ContactParty.contactIdOf(id);
  if (contactId == null) {
    yield* ref.watch(userProfileRepositoryProvider).watch(id);
    return;
  }
  final contact = await ref.watch(contactByIdProvider(contactId).future);
  yield contact?.asProfile;
}

/// Live **active** movements of the signed-in user with their contacts.
///
/// Not retried on error: Firestore already reconnects by itself, and the
/// screens offer "Reintentar".
@Riverpod(retry: _noRetry)
Stream<List<LedgerMovement>> contactMovements(Ref ref) async* {
  final user = await ref.watch(authStateChangesProvider.future);
  if (user == null) {
    yield const [];
    return;
  }
  yield* ref.watch(contactMovementsRepositoryProvider).watchActive(user.uid);
}

/// The contacts ledger as one more "group" of the balances code: its
/// members are the contacts that are not deleted.
@Riverpod(retry: _noRetry)
Future<GroupLedgerInput> contactsLedgerInput(Ref ref) async {
  final contacts = await ref.watch(myContactsProvider.future);
  final movements = await ref.watch(contactMovementsProvider.future);
  return GroupLedgerInput(
    groupId: ContactLedger.id,
    memberUids: [for (final c in contacts) c.partyId],
    movements: movements,
  );
}

/// "Saldos › Externos": what the user's contacts owe them and what they owe
/// their contacts.
@Riverpod(retry: _noRetry)
Future<BalancesOverview> contactsOverview(Ref ref) async {
  final user = await ref.watch(authStateChangesProvider.future);
  final input = await ref.watch(contactsLedgerInputProvider.future);
  return BalancesOverview.compute(me: user?.uid ?? '', groups: [input]);
}

Duration? _noRetry(int retryCount, Object error) => null;
