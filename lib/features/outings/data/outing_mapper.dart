import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/utils/accent_color.dart';
import '../../balances/domain/ledger_movement.dart';
import '../../groups/data/group_mapper.dart' show AuditLogFields;
import '../domain/outing_splitter.dart';
import '../domain/group_outing.dart';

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
      payers: [
        for (final item in _maps(data[OutingFields.payers]))
          if (item[OutingFields.uid] is String &&
              item[OutingFields.amount] is int)
            OutingPayer(
              uid: item[OutingFields.uid] as String,
              amount: item[OutingFields.amount] as int,
            ),
      ],
      participants: [
        for (final item in _maps(data[OutingFields.participants]))
          if (item[OutingFields.uid] is String &&
              item[OutingFields.share] is int)
            OutingParticipant(
              uid: item[OutingFields.uid] as String,
              share: item[OutingFields.share] as int,
              fixed: item[OutingFields.fixed] == true,
              units: switch (item[OutingFields.units]) {
                final int value when value >= 1 => value,
                _ => 1,
              },
              note: item[OutingFields.note] as String?,
              name: item[OutingFields.guestName] as String?,
              colorValue: AccentColor.fromHex(
                item[OutingFields.guestColor] as String?,
              ),
            ),
      ],
      photos: [
        for (final item in _maps(data[OutingFields.photos]))
          if (item[OutingFields.photoUrl] is String)
            OutingPhoto(
              url: item[OutingFields.photoUrl] as String,
              width: _int(item[OutingFields.photoWidth]),
              height: _int(item[OutingFields.photoHeight]),
              bytes: _int(item[OutingFields.photoBytes]),
              label: item[OutingFields.photoLabel] as String?,
              marks: [
                for (final mark in _maps(item[OutingFields.photoMarks]))
                  ?_mark(mark),
              ],
            ),
      ],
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
    OutingFields.payers: [
      for (final p in outing.payers)
        {OutingFields.uid: p.uid, OutingFields.amount: p.amount},
    ],
    OutingFields.participants: [
      for (final p in outing.participants)
        {
          OutingFields.uid: p.uid,
          OutingFields.share: p.share,
          OutingFields.fixed: p.fixed,
          if (p.units > 1 && !p.fixed) OutingFields.units: p.units,
          OutingFields.note: ?p.note,
          OutingFields.guestName: ?p.name,
          if (p.colorValue case final color? when p.isGuest)
            OutingFields.guestColor: AccentColor.toHex(color),
        },
    ],
    OutingFields.memberUids: outing.memberUids,
    OutingFields.photos: [
      for (final p in outing.photos)
        {
          OutingFields.photoUrl: p.url,
          OutingFields.photoWidth: p.width,
          OutingFields.photoHeight: p.height,
          OutingFields.photoBytes: p.bytes,
          OutingFields.photoLabel: ?p.label,
          OutingFields.photoMarks: [
            for (final m in p.marks)
              {
                OutingFields.uid: m.uid,
                OutingFields.markLeft: m.left,
                OutingFields.markTop: m.top,
                OutingFields.markWidth: m.width,
                OutingFields.markHeight: m.height,
                OutingFields.amount: m.amount,
                OutingFields.markSource: m.source.wire,
              },
          ],
        },
    ],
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

  /// A mark, or `null` when it is not a valid one (outside the photo, no
  /// person, no positive amount).
  static PriceMark? _mark(Map<Object?, Object?> data) {
    double? fraction(String key) {
      final value = data[key];
      return value is num && value >= 0 && value <= 1 ? value.toDouble() : null;
    }

    final uid = data[OutingFields.uid];
    final amount = data[OutingFields.amount];
    final left = fraction(OutingFields.markLeft);
    final top = fraction(OutingFields.markTop);
    final width = fraction(OutingFields.markWidth);
    final height = fraction(OutingFields.markHeight);
    if (uid is! String ||
        uid.isEmpty ||
        amount is! int ||
        amount <= 0 ||
        left == null ||
        top == null ||
        width == null ||
        height == null ||
        width == 0 ||
        height == 0) {
      return null;
    }
    return PriceMark(
      uid: uid,
      left: left,
      top: top,
      width: width,
      height: height,
      amount: amount,
      source: PriceSource.fromWire(data[OutingFields.markSource]),
    );
  }

  static Iterable<Map<Object?, Object?>> _maps(Object? value) =>
      value is List ? value.whereType<Map<Object?, Object?>>() : const [];

  static int _int(Object? value) => value is int ? value : 0;

  static DateTime? _date(Object? value) =>
      value is Timestamp ? value.toDate() : null;
}
