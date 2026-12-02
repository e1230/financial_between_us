/// Names of the Firestore collections, so no widget or repository hardcodes
/// them.
abstract final class FirestoreCollections {
  /// `appConfig/{platform}` → `{minBuild, latestBuild, latestVersion,
  /// updateUrl?, message?}`: remote version policy, edited by hand from the
  /// Firebase console and readable by anyone (even before signing in).
  static const String appConfig = 'appConfig';

  /// `users/{uid}`: profile of each user.
  static const String users = 'users';

  /// `nicknames/{nickname}` → `{uid, email}`: guarantees unique nicknames
  /// and lets users sign in with their nickname.
  static const String nicknames = 'nicknames';

  /// `groups/{groupId}`: groups of friends.
  static const String groups = 'groups';

  /// `groupCodes/{code}` → `{gid, name, hasPassword, requiresApproval,
  /// salt}`: unique join codes, readable by anyone who knows the code.
  static const String groupCodes = 'groupCodes';

  /// `groups/{groupId}/members/{uid}`: role and status of each member.
  static const String groupMembers = 'members';

  /// `groups/{groupId}/secrets/{doc}`: never readable by the app.
  static const String groupSecrets = 'secrets';

  /// `groups/{groupId}/secrets/password` → `{hash}`.
  static const String groupPasswordDoc = 'password';

  /// `groups/{groupId}/joinProofs/{uid}` → `{hash}`: the password hash a
  /// user sent to join; the security rules compare it with the secret.
  static const String groupJoinProofs = 'joinProofs';

  /// `groups/{groupId}/movements/{movementId}`: debts and payments between
  /// members, the ledger every balance is computed from.
  static const String groupMovements = 'movements';

  /// `groups/{groupId}/outings/{outingId}`: outings with a bill split among
  /// who took part; their debts live in [groupMovements].
  static const String groupOutings = 'outings';

  /// `groups/{groupId}/events/{eventId}`: plans with several sections (a
  /// trip, a birthday); their settlement debts live in [groupMovements].
  static const String groupEvents = 'events';

  /// `groups/{groupId}/events/{eventId}/sections/{sectionId}`: the bills of
  /// an event, each one filled like an outing.
  static const String eventSections = 'sections';

  /// `groups/{groupId}/auditLog/{logId}`: write-only change log.
  static const String groupAuditLog = 'auditLog';

  /// `users/{uid}/paymentAccounts/{accountId}`: where the user receives
  /// payments. Readable by the owner and by whoever shares a group with
  /// them.
  static const String paymentAccounts = 'paymentAccounts';

  /// `users/{uid}/contacts/{contactId}`: people without an account the
  /// user keeps debts with. Only the owner reads and writes them.
  static const String contacts = 'contacts';

  /// `users/{uid}/contactMovements/{movementId}`: debts and payments with
  /// the user's contacts (private, never notified). Only the owner.
  static const String contactMovements = 'contactMovements';

  /// `users/{uid}/auditLog/{logId}`: write-only log of the user's own
  /// changes (payment accounts, contacts and their movements).
  static const String userAuditLog = 'auditLog';

  /// `userGroups/{uid}` → `{groupIds}`: groups where the user is an active
  /// member. Lets the security rules tell whether two users share a group.
  static const String userGroups = 'userGroups';

  /// `users/{uid}/fcmTokens/{token}` → `{token, createdAt, updatedAt,
  /// deletedAt}`: devices where the user receives push notifications. Only
  /// the owner reads and writes them; the notifications Worker reads them
  /// with a service account.
  static const String fcmTokens = 'fcmTokens';

  /// `notificationLog/{key}`: notifications already sent, written only by
  /// the notifications Worker (each key is sent once). Not readable by the
  /// app.
  static const String notificationLog = 'notificationLog';
}
