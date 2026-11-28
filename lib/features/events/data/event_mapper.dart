import 'package:cloud_firestore/cloud_firestore.dart';

import '../../balances/domain/ledger_movement.dart';
import '../../groups/data/group_mapper.dart' show AuditLogFields;
import '../domain/event_splitter.dart';
import '../domain/group_event.dart';

/// Field names of `groups/{groupId}/events/{eventId}`.
abstract final class EventFields {
  static const String name = 'name';
  static const String description = 'description';
  static const String total = 'total';
  static const String date = 'date';
  static const String createdBy = 'createdBy';
  static const String createdAt = 'createdAt';
  static const String updatedAt = 'updatedAt';

  /// `[{uid, amount}]`.
  static const String payers = 'payers';

  /// `[{uid, share, fixed, note?}]`.
  static const String participants = 'participants';
  static const String uid = 'uid';
  static const String amount = 'amount';
  static const String share = 'share';
  static const String fixed = 'fixed';
  static const String note = 'note';

  /// Payers and participants, for `array-contains` queries.
  static const String memberUids = 'memberUids';

  /// `[{url, width, height, bytes, label?}]`, at most 4.
  static const String photos = 'photos';
  static const String photoUrl = 'url';
  static const String photoWidth = 'width';
  static const String photoHeight = 'height';
  static const String photoBytes = 'bytes';
  static const String photoLabel = 'label';

  /// Soft delete: `deleted` (for the list query) and `deletedAt`.
  static const String deleted = 'deleted';
  static const String deletedAt = 'deletedAt';

  /// `entity` of their `auditLog` entries.
  static const String auditEntity = 'event';
}

/// Converts event documents to domain objects and back.
abstract final class EventMapper {
  /// Reads an event, or `null` when the document is not a valid one.
  static GroupEvent? fromFirestore(
    String groupId,
    String id,
    Map<String, dynamic> data,
  ) {
    final name = data[EventFields.name];
    final total = data[EventFields.total];
    final date = _date(data[EventFields.date]);
    final createdBy = data[EventFields.createdBy];
    if (name is! String ||
        total is! int ||
        total <= 0 ||
        date == null ||
        createdBy is! String) {
      return null;
    }
    return GroupEvent(
      id: id,
      groupId: groupId,
      name: name,
      description: data[EventFields.description] as String? ?? '',
      total: total,
      date: date,
      createdBy: createdBy,
      createdAt: _date(data[EventFields.createdAt]),
      updatedAt: _date(data[EventFields.updatedAt]),
      payers: [
        for (final item in _maps(data[EventFields.payers]))
          if (item[EventFields.uid] is String &&
              item[EventFields.amount] is int)
            EventPayer(
              uid: item[EventFields.uid] as String,
              amount: item[EventFields.amount] as int,
            ),
      ],
      participants: [
        for (final item in _maps(data[EventFields.participants]))
          if (item[EventFields.uid] is String && item[EventFields.share] is int)
            EventParticipant(
              uid: item[EventFields.uid] as String,
              share: item[EventFields.share] as int,
              fixed: item[EventFields.fixed] == true,
              note: item[EventFields.note] as String?,
            ),
      ],
      photos: [
        for (final item in _maps(data[EventFields.photos]))
          if (item[EventFields.photoUrl] is String)
            EventPhoto(
              url: item[EventFields.photoUrl] as String,
              width: _int(item[EventFields.photoWidth]),
              height: _int(item[EventFields.photoHeight]),
              bytes: _int(item[EventFields.photoBytes]),
              label: item[EventFields.photoLabel] as String?,
            ),
      ],
      deleted: data[EventFields.deleted] == true,
      deletedAt: _date(data[EventFields.deletedAt]),
    );
  }

  /// What [event] says, as stored (also the `after` of its audit entry).
  static Map<String, Object?> content(GroupEvent event) => {
    EventFields.name: event.name.trim(),
    EventFields.description: event.description.trim(),
    EventFields.total: event.total,
    EventFields.date: Timestamp.fromDate(event.date),
    EventFields.payers: [
      for (final p in event.payers)
        {EventFields.uid: p.uid, EventFields.amount: p.amount},
    ],
    EventFields.participants: [
      for (final p in event.participants)
        {
          EventFields.uid: p.uid,
          EventFields.share: p.share,
          EventFields.fixed: p.fixed,
          EventFields.note: ?p.note,
        },
    ],
    EventFields.memberUids: event.memberUids,
    EventFields.photos: [
      for (final p in event.photos)
        {
          EventFields.photoUrl: p.url,
          EventFields.photoWidth: p.width,
          EventFields.photoHeight: p.height,
          EventFields.photoBytes: p.bytes,
          EventFields.photoLabel: ?p.label,
        },
    ],
  };

  /// Document of a new event, created by `event.createdBy`.
  static Map<String, Object?> create(GroupEvent event) => {
    ...content(event),
    EventFields.createdBy: event.createdBy,
    EventFields.createdAt: FieldValue.serverTimestamp(),
    EventFields.updatedAt: FieldValue.serverTimestamp(),
    EventFields.deleted: false,
  };

  /// Changes of an edited event.
  static Map<String, Object?> update(GroupEvent event) => {
    ...content(event),
    EventFields.updatedAt: FieldValue.serverTimestamp(),
  };

  /// Changes of a deleted event (soft delete).
  static Map<String, Object?> softDelete() => {
    EventFields.deleted: true,
    EventFields.deletedAt: FieldValue.serverTimestamp(),
    EventFields.updatedAt: FieldValue.serverTimestamp(),
  };

  /// The debt [debt] of [event], written by [uid] (who created the event).
  static LedgerMovement debtOf(GroupEvent event, EventDebt debt, String uid) =>
      LedgerMovement(
        id: '',
        groupId: event.groupId,
        type: LedgerMovementType.debt,
        debtorUid: debt.debtorUid,
        creditorUid: debt.creditorUid,
        amount: debt.amount,
        kind: DebtKind.event,
        eventId: event.id,
        eventName: event.name.trim(),
        concept: event.name.trim(),
        date: event.date,
        createdBy: uid,
      );

  /// An entry of `groups/{groupId}/auditLog` about an event.
  static Map<String, Object?> auditEntry({
    required String action,
    required String eventId,
    required String uid,
    Map<String, Object?>? before,
    Map<String, Object?>? after,
  }) => {
    AuditLogFields.action: action,
    AuditLogFields.entity: EventFields.auditEntity,
    AuditLogFields.entityId: eventId,
    AuditLogFields.before: before,
    AuditLogFields.after: after,
    AuditLogFields.uid: uid,
    AuditLogFields.timestamp: FieldValue.serverTimestamp(),
  };

  static Iterable<Map<Object?, Object?>> _maps(Object? value) =>
      value is List ? value.whereType<Map<Object?, Object?>>() : const [];

  static int _int(Object? value) => value is int ? value : 0;

  static DateTime? _date(Object? value) =>
      value is Timestamp ? value.toDate() : null;
}
