import 'package:cloud_firestore/cloud_firestore.dart';

import '../../balances/domain/debt.dart';
import '../../balances/domain/ledger_movement.dart';
import '../../groups/data/group_mapper.dart' show AuditLogFields;
import '../../outings/data/bill_wire.dart';
import '../domain/group_event.dart';

/// Field names of `groups/{groupId}/events/{eventId}`.
abstract final class EventFields {
  static const String name = 'name';
  static const String description = 'description';
  static const String dateFrom = 'dateFrom';
  static const String dateTo = 'dateTo';
  static const String participantUids = 'participantUids';

  /// `[{url, width, height, bytes}]`, at most 4 (no prices marked).
  static const String photos = 'photos';
  static const String status = 'status';
  static const String closedAt = 'closedAt';
  static const String closedBy = 'closedBy';
  static const String settlementVersion = 'settlementVersion';

  /// `[{from, to, amount, movementId}]`.
  static const String settlement = 'settlement';
  static const String from = 'from';
  static const String to = 'to';
  static const String amount = 'amount';
  static const String movementId = 'movementId';
  static const String createdBy = 'createdBy';
  static const String createdAt = 'createdAt';
  static const String updatedAt = 'updatedAt';

  /// Soft delete: `deleted` (for the list query) and `deletedAt`.
  static const String deleted = 'deleted';
  static const String deletedAt = 'deletedAt';

  /// `entity` of their `auditLog` entries.
  static const String auditEntity = 'event';
}

/// Field names of `groups/{groupId}/events/{eventId}/sections/{sectionId}`.
/// `payers`, `participants` and `photos` are stored like an outing's (see
/// `BillWire`).
abstract final class SectionFields {
  static const String name = 'name';
  static const String total = 'total';
  static const String date = 'date';
  static const String order = 'order';
  static const String payers = 'payers';
  static const String participants = 'participants';
  static const String photos = 'photos';
  static const String createdBy = 'createdBy';
  static const String createdAt = 'createdAt';
  static const String updatedAt = 'updatedAt';
  static const String deleted = 'deleted';
  static const String deletedAt = 'deletedAt';

  /// `entity` of their `auditLog` entries.
  static const String auditEntity = 'section';
}

/// Converts event documents (and their sections) to domain objects and back.
abstract final class EventMapper {
  /// Reads an event, or `null` when the document is not a valid one. A
  /// document without `dateFrom` is an old outing that was never migrated
  /// (outings used this collection before), so it is ignored.
  static GroupEvent? fromFirestore(
    String groupId,
    String id,
    Map<String, dynamic> data,
  ) {
    final name = data[EventFields.name];
    final dateFrom = BillWire.dateOf(data[EventFields.dateFrom]);
    final createdBy = data[EventFields.createdBy];
    if (name is! String || dateFrom == null || createdBy is! String) {
      return null;
    }
    return GroupEvent(
      id: id,
      groupId: groupId,
      name: name,
      description: data[EventFields.description] as String? ?? '',
      dateFrom: dateFrom,
      dateTo: BillWire.dateOf(data[EventFields.dateTo]),
      participantUids: data[EventFields.participantUids] is List
          ? (data[EventFields.participantUids] as List)
                .whereType<String>()
                .toList()
          : const [],
      photos: BillWire.photosFrom(data[EventFields.photos]),
      status: EventStatus.fromWire(data[EventFields.status]),
      closedAt: BillWire.dateOf(data[EventFields.closedAt]),
      closedBy: data[EventFields.closedBy] as String?,
      settlementVersion: BillWire.intOf(data[EventFields.settlementVersion]),
      settlement: [
        for (final item in BillWire.maps(data[EventFields.settlement]))
          if (item[EventFields.from] is String &&
              item[EventFields.to] is String &&
              item[EventFields.amount] is int &&
              (item[EventFields.amount] as int) > 0 &&
              item[EventFields.movementId] is String)
            SettlementTransfer(
              from: item[EventFields.from] as String,
              to: item[EventFields.to] as String,
              amount: item[EventFields.amount] as int,
              movementId: item[EventFields.movementId] as String,
            ),
      ],
      createdBy: createdBy,
      createdAt: BillWire.dateOf(data[EventFields.createdAt]),
      updatedAt: BillWire.dateOf(data[EventFields.updatedAt]),
      deleted: data[EventFields.deleted] == true,
      deletedAt: BillWire.dateOf(data[EventFields.deletedAt]),
    );
  }

  /// What [event] says about itself while it is edited, as stored (also the
  /// `after` of its audit entry).
  static Map<String, Object?> content(GroupEvent event) => {
    EventFields.name: event.name.trim(),
    EventFields.description: event.description.trim(),
    EventFields.dateFrom: Timestamp.fromDate(event.dateFrom),
    EventFields.dateTo: event.dateTo == null
        ? null
        : Timestamp.fromDate(event.dateTo!),
    EventFields.participantUids: event.participantUids,
    EventFields.photos: BillWire.photosToWire(event.photos),
  };

  /// [content] plus the status and the settlement (the whole state, for
  /// audit entries).
  static Map<String, Object?> snapshot(GroupEvent event) => {
    ...content(event),
    EventFields.status: event.status.wire,
    EventFields.settlementVersion: event.settlementVersion,
    EventFields.settlement: settlementToWire(event.settlement),
  };

  static List<Map<String, Object?>> settlementToWire(
    List<SettlementTransfer> settlement,
  ) => [
    for (final t in settlement)
      {
        EventFields.from: t.from,
        EventFields.to: t.to,
        EventFields.amount: t.amount,
        EventFields.movementId: t.movementId,
      },
  ];

  /// Document of a new event, created by `event.createdBy`: open and never
  /// closed.
  static Map<String, Object?> create(GroupEvent event) => {
    ...content(event),
    EventFields.status: EventStatus.open.wire,
    EventFields.settlementVersion: 0,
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

  /// Changes of an event that is closed by [uid] with [settlement].
  static Map<String, Object?> close({
    required String uid,
    required int version,
    required List<SettlementTransfer> settlement,
  }) => {
    EventFields.status: EventStatus.closed.wire,
    EventFields.closedAt: FieldValue.serverTimestamp(),
    EventFields.closedBy: uid,
    EventFields.settlementVersion: version,
    EventFields.settlement: settlementToWire(settlement),
    EventFields.updatedAt: FieldValue.serverTimestamp(),
  };

  /// Changes of a reopened event.
  static Map<String, Object?> reopen() => {
    EventFields.status: EventStatus.open.wire,
    EventFields.updatedAt: FieldValue.serverTimestamp(),
  };

  /// Changes of a deleted event (soft delete).
  static Map<String, Object?> softDelete() => {
    EventFields.deleted: true,
    EventFields.deletedAt: FieldValue.serverTimestamp(),
    EventFields.updatedAt: FieldValue.serverTimestamp(),
  };

  /// The payment [debt] of the settlement of [event], written by [uid] (its
  /// author): a normal debt of the ledger that links back to the event.
  static LedgerMovement debtOf(GroupEvent event, Debt debt, String uid) =>
      LedgerMovement(
        id: '',
        groupId: event.groupId,
        type: LedgerMovementType.debt,
        debtorUid: debt.fromUid,
        creditorUid: debt.toUid,
        amount: debt.amount,
        kind: DebtKind.event,
        eventId: event.id,
        eventName: event.name.trim(),
        concept: 'Evento · ${event.name.trim()}',
        date: DateTime.now(),
        createdBy: uid,
      );

  /// Reads a section, or `null` when the document is not a valid one.
  static EventSection? sectionFromFirestore(
    String groupId,
    String eventId,
    String id,
    Map<String, dynamic> data,
  ) {
    final name = data[SectionFields.name];
    final total = data[SectionFields.total];
    final date = BillWire.dateOf(data[SectionFields.date]);
    final createdBy = data[SectionFields.createdBy];
    if (name is! String ||
        total is! int ||
        total <= 0 ||
        date == null ||
        createdBy is! String) {
      return null;
    }
    return EventSection(
      id: id,
      eventId: eventId,
      groupId: groupId,
      name: name,
      total: total,
      date: date,
      order: BillWire.intOf(data[SectionFields.order]),
      payers: BillWire.payersFrom(data[SectionFields.payers]),
      participants: BillWire.participantsFrom(data[SectionFields.participants]),
      photos: BillWire.photosFrom(data[SectionFields.photos]),
      createdBy: createdBy,
      createdAt: BillWire.dateOf(data[SectionFields.createdAt]),
      updatedAt: BillWire.dateOf(data[SectionFields.updatedAt]),
      deleted: data[SectionFields.deleted] == true,
      deletedAt: BillWire.dateOf(data[SectionFields.deletedAt]),
    );
  }

  /// What [section] says, as stored (also the `after` of its audit entry).
  static Map<String, Object?> sectionContent(EventSection section) => {
    SectionFields.name: section.name.trim(),
    SectionFields.total: section.total,
    SectionFields.date: Timestamp.fromDate(section.date),
    SectionFields.order: section.order,
    SectionFields.payers: BillWire.payersToWire(section.payers),
    SectionFields.participants: BillWire.participantsToWire(
      section.participants,
    ),
    SectionFields.photos: BillWire.photosToWire(section.photos),
  };

  /// Document of a new section, created by `section.createdBy`.
  static Map<String, Object?> sectionCreate(EventSection section) => {
    ...sectionContent(section),
    SectionFields.createdBy: section.createdBy,
    SectionFields.createdAt: FieldValue.serverTimestamp(),
    SectionFields.updatedAt: FieldValue.serverTimestamp(),
    SectionFields.deleted: false,
  };

  /// Changes of an edited section.
  static Map<String, Object?> sectionUpdate(EventSection section) => {
    ...sectionContent(section),
    SectionFields.updatedAt: FieldValue.serverTimestamp(),
  };

  /// Changes of a section moved to [order].
  static Map<String, Object?> sectionMove(int order) => {
    SectionFields.order: order,
    SectionFields.updatedAt: FieldValue.serverTimestamp(),
  };

  /// Changes of a deleted section (soft delete).
  static Map<String, Object?> sectionSoftDelete() => {
    SectionFields.deleted: true,
    SectionFields.deletedAt: FieldValue.serverTimestamp(),
    SectionFields.updatedAt: FieldValue.serverTimestamp(),
  };

  /// An entry of `groups/{groupId}/auditLog` about an event or a section.
  static Map<String, Object?> auditEntry({
    required String action,
    required String entity,
    required String entityId,
    required String uid,
    Map<String, Object?>? before,
    Map<String, Object?>? after,
  }) => {
    AuditLogFields.action: action,
    AuditLogFields.entity: entity,
    AuditLogFields.entityId: entityId,
    AuditLogFields.before: before,
    AuditLogFields.after: after,
    AuditLogFields.uid: uid,
    AuditLogFields.timestamp: FieldValue.serverTimestamp(),
  };
}
