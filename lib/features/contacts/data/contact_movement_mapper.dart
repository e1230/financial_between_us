import 'package:cloud_firestore/cloud_firestore.dart';

import '../../balances/data/movement_mapper.dart';
import '../../balances/domain/ledger_movement.dart';
import '../../groups/data/group_mapper.dart' show AuditLogFields;
import '../domain/contact_party.dart';

/// Field names of `users/{uid}/contactMovements/{movementId}` beyond the
/// ones it shares with a group movement ([MovementFields]).
abstract final class ContactMovementFields {
  /// The contact it is with (without the `contact:` prefix).
  static const String contactId = 'contactId';

  /// `entity` of their `auditLog` entries.
  static const String auditEntity = 'contactMovement';
}

/// Converts contact movement documents to [LedgerMovement]s (of the
/// [ContactLedger]) and back. The shared fields are written and read like a
/// group movement; there is no `participants`, `pairKey` nor `seenBy`
/// because only the owner ever reads them.
abstract final class ContactMovementMapper {
  /// Reads a movement, or `null` when the document is not a valid one (see
  /// [MovementMapper.fromFirestore]) or is not with a contact.
  static LedgerMovement? fromFirestore(String id, Map<String, dynamic> data) {
    final movement = MovementMapper.fromFirestore(ContactLedger.id, id, data);
    if (movement == null) return null;
    final contactId = data[ContactMovementFields.contactId];
    if (contactId is! String ||
        !movement.involves(ContactParty.idOf(contactId))) {
      return null;
    }
    return movement;
  }

  /// The contact id of [movement]: its party that is a contact.
  static String contactIdOf(LedgerMovement movement) =>
      ContactParty.contactIdOf(movement.debtorUid) ??
      ContactParty.contactIdOf(movement.creditorUid) ??
      (throw ArgumentError.value(movement, 'movement', 'not with a contact'));

  /// Document of a new movement, registered by `movement.createdBy`.
  static Map<String, Object?> create(LedgerMovement movement) => {
    ...MovementMapper.content(movement),
    ContactMovementFields.contactId: contactIdOf(movement),
    MovementFields.createdBy: movement.createdBy,
    MovementFields.createdAt: FieldValue.serverTimestamp(),
    MovementFields.status: MovementStatus.active.wire,
  };

  /// What [movement] says, as stored (the `before`/`after` of its audit
  /// entries).
  static Map<String, Object?> content(LedgerMovement movement) => {
    ...MovementMapper.content(movement),
    ContactMovementFields.contactId: contactIdOf(movement),
  };

  /// An entry of `users/{uid}/auditLog`.
  static Map<String, Object?> auditEntry({
    required String action,
    required String movementId,
    required String uid,
    Map<String, Object?>? before,
    Map<String, Object?>? after,
  }) => {
    AuditLogFields.action: action,
    AuditLogFields.entity: ContactMovementFields.auditEntity,
    AuditLogFields.entityId: movementId,
    AuditLogFields.before: before,
    AuditLogFields.after: after,
    AuditLogFields.uid: uid,
    AuditLogFields.timestamp: FieldValue.serverTimestamp(),
  };
}
