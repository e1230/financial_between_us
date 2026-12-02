import '../../profile/domain/user_profile.dart';

/// How a person without an account (an external contact) takes part in a
/// ledger or an outing: as the party id `contact:{contactId}`.
///
/// Firebase uids never contain `:`, so a party id is never mistaken for a
/// user.
abstract final class ContactParty {
  static const String _prefix = 'contact:';

  /// Party id of the contact [contactId].
  static String idOf(String contactId) => '$_prefix$contactId';

  /// Whether [id] is a contact (not a user).
  static bool isContact(String id) => id.startsWith(_prefix);

  /// The contact id of the party [id], or `null` when it is a user.
  static String? contactIdOf(String id) =>
      isContact(id) ? id.substring(_prefix.length) : null;

  /// A profile that draws the contact like a user (initial over its color,
  /// no nickname), so the balances and outings widgets show both alike.
  static UserProfile profileOf({
    required String partyId,
    required String name,
    required int colorValue,
  }) => UserProfile(
    uid: partyId,
    displayName: name,
    nickname: '',
    email: '',
    colorValue: colorValue,
    profileCompleted: true,
  );
}

/// The private ledger of the user with their contacts.
abstract final class ContactLedger {
  /// `groupId` of the contact movements as [LedgerMovement]s, so the
  /// balances code (one ledger per group) treats them as one more ledger.
  /// Firestore ids never look like this, so it is never a real group.
  static const String id = 'contacts';

  /// Whether [groupId] is the contacts ledger.
  static bool isContacts(String groupId) => groupId == id;
}
