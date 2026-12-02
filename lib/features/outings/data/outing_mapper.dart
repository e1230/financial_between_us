import 'package:cloud_firestore/cloud_firestore.dart';

import '../../balances/domain/ledger_movement.dart';
import '../../groups/data/group_mapper.dart' show AuditLogFields;
import '../domain/outing_splitter.dart';
import '../domain/group_outing.dart';
import 'bill_wire.dart';

/// Field names of `groups/{groupId}/outings/{outingId}`.
abstract final class OutingFields {
  static const String name = 'name';
  static const String description = 'description';
  static const String total = 'total';
  static const String date = 'date';
  static const String createdBy = 'createdBy';
  static const String createdAt = 'createdAt';
  static const String updatedAt = 'updatedAt';

  /// `[{uid, amount}]`.
  static const String payers = 'payers';

  /// `[{uid, share, fixed, units?, note?, name?, color?}]`; `units` only when
  /// above 1 and not fixed; `name` and `color`
  /// (`#RRGGBB`) only for a guest (a contact of the author).
  static const String participants = 'participants';
  static const String uid = 'uid';
  static const String amount = 'amount';
  static const String share = 'share';
  static const String fixed = 'fixed';
  static const String units = 'units';
  static const String note = 'note';
  static const String guestName = 'name';
  static const String guestColor = 'color';

  /// Payers and participants with an account, for `array-contains`
  /// queries.
  static const String memberUids = 'memberUids';

  /// `[{url, width, height, bytes, label?}]`, at most 4.
  static const String photos = 'photos';
  static const String photoUrl = 'url';
  static const String photoWidth = 'width';
  static const String photoHeight = 'height';
  static const String photoBytes = 'bytes';
  static const String photoLabel = 'label';

  /// `[{uid, left, top, width, height, amount, source}]` of a photo: the
  /// prices marked on it, as fractions of the upright photo.
  static const String photoMarks = 'marks';
  static const String markLeft = 'left';
  static const String markTop = 'top';
  static const String markWidth = 'width';
  static const String markHeight = 'height';
  static const String markSource = 'source';

  /// Soft delete: `deleted` (for the list query) and `deletedAt`.
  static const String deleted = 'deleted';
  static const String deletedAt = 'deletedAt';

  /// `entity` of their `auditLog` entries.
  static const String auditEntity = 'outing';
}

/// Converts outing documents to domain objects and back.
abstract final class OutingMapper {
  /// Reads an outing, or `null` when the document is not a valid one.
  static GroupOuting? fromFirestore(
    String groupId,
    String id,
    Map<String, dynamic> data,
  ) {
    final name = data[OutingFields.name];
    final total = data[OutingFields.total];
    final date = _date(data[OutingFields.date]);
    final createdBy = data[OutingFields.createdBy];
    if (name is! String ||
        total is! int ||
        total <= 0 ||
        date == null ||
        createdBy is! String) {
      return null;
    }
    return GroupOuting(
      id: id,
      groupId: groupId,
      name: name,
      description: data[OutingFields.description] as String? ?? '',
      total: total,
      date: date,
      createdBy: createdBy,
      createdAt: _date(data[OutingFields.createdAt]),
      updatedAt: _date(data[OutingFields.updatedAt]),
      payers: BillWire.payersFrom(data[OutingFields.payers]),
      participants: BillWire.participantsFrom(data[OutingFields.participants]),
      photos: BillWire.photosFrom(data[OutingFields.photos]),
      deleted: data[OutingFields.deleted] == true,
      deletedAt: _date(data[OutingFields.deletedAt]),
    );
  }

  /// What [outing] says, as stored (also the `after` of its audit entry).
  static Map<String, Object?> content(GroupOuting outing) => {
    OutingFields.name: outing.name.trim(),
    OutingFields.description: outing.description.trim(),
    OutingFields.total: outing.total,
    OutingFields.date: Timestamp.fromDate(outing.date),
    OutingFields.payers: BillWire.payersToWire(outing.payers),
    OutingFields.participants: BillWire.participantsToWire(outing.participants),
    OutingFields.memberUids: outing.memberUids,
    OutingFields.photos: BillWire.photosToWire(outing.photos),
  };

  /// Document of a new outing, created by `outing.createdBy`.
  static Map<String, Object?> create(GroupOuting outing) => {
    ...content(outing),
    OutingFields.createdBy: outing.createdBy,
    OutingFields.createdAt: FieldValue.serverTimestamp(),
    OutingFields.updatedAt: FieldValue.serverTimestamp(),
    OutingFields.deleted: false,
  };

  /// Changes of an edited outing.
  static Map<String, Object?> update(GroupOuting outing) => {
    ...content(outing),
    OutingFields.updatedAt: FieldValue.serverTimestamp(),
  };

  /// Changes of a deleted outing (soft delete).
  static Map<String, Object?> softDelete() => {
    OutingFields.deleted: true,
    OutingFields.deletedAt: FieldValue.serverTimestamp(),
    OutingFields.updatedAt: FieldValue.serverTimestamp(),
  };

  /// The debt [debt] of [outing], written by [uid] (who created the outing).
  static LedgerMovement debtOf(
    GroupOuting outing,
    OutingDebt debt,
    String uid,
  ) => LedgerMovement(
    id: '',
    groupId: outing.groupId,
    type: LedgerMovementType.debt,
    debtorUid: debt.debtorUid,
    creditorUid: debt.creditorUid,
    amount: debt.amount,
    kind: DebtKind.outing,
    outingId: outing.id,
    outingName: outing.name.trim(),
    concept: outing.name.trim(),
    date: outing.date,
    createdBy: uid,
  );

  /// An entry of `groups/{groupId}/auditLog` about an outing.
  static Map<String, Object?> auditEntry({
    required String action,
    required String outingId,
    required String uid,
    Map<String, Object?>? before,
    Map<String, Object?>? after,
  }) => {
    AuditLogFields.action: action,
    AuditLogFields.entity: OutingFields.auditEntity,
    AuditLogFields.entityId: outingId,
    AuditLogFields.before: before,
    AuditLogFields.after: after,
    AuditLogFields.uid: uid,
    AuditLogFields.timestamp: FieldValue.serverTimestamp(),
  };

  static DateTime? _date(Object? value) => BillWire.dateOf(value);
}
