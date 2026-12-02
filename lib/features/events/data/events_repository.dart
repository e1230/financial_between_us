import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/data/firestore_collections.dart';
import '../../balances/data/movement_mapper.dart';
import '../../balances/domain/ledger_movement.dart';
import '../../balances/domain/movement_failure.dart';
import '../../groups/data/group_mapper.dart' show AuditLogFields;
import '../../outings/data/outings_repository.dart';
import '../domain/event_close_plan.dart';
import '../domain/group_event.dart';
import 'event_mapper.dart';

/// Events of the groups, their sections and the settlement debts they
/// create. Every method throws a [MovementFailure] on error (events are part
/// of the ledger).
abstract interface class EventsRepository {
  /// Live events of [groupId] that are not deleted, newest first.
  Stream<List<GroupEvent>> watchEvents(String groupId);

  /// Live event [eventId] of [groupId] (also once deleted), or `null` when
  /// it does not exist.
  Stream<GroupEvent?> watchEvent(String groupId, String eventId);

  /// Live sections of the event that are not deleted, in order.
  Stream<List<EventSection>> watchSections(String groupId, String eventId);

  /// Live debts of the settlement of [eventId] in any status (rejected ones
  /// show who rejected their payment).
  Stream<List<LedgerMovement>> watchEventDebts(String groupId, String eventId);

  /// Saves the new [event] (its id is ignored) and its [sections] (the ones
  /// of the form, in order), in one batch. Returns the new id.
  Future<String> create(GroupEvent event, List<EventSection> sections);

  /// Saves the edited [event] (by its author [uid]). [before] is it as it
  /// was.
  Future<void> update({
    required GroupEvent before,
    required GroupEvent event,
    required String uid,
  });

  /// Adds [section] (its id is ignored) to its event, written by
  /// `section.createdBy`. Returns the new id.
  Future<String> addSection(EventSection section);

  /// Saves the edited [section] by [uid] (who added it or the author of the
  /// event). [before] is it as it was.
  Future<void> updateSection({
    required EventSection before,
    required EventSection section,
    required String uid,
  });

  /// [uid] deletes [section] (soft delete).
  Future<void> deleteSection({
    required EventSection section,
    required String uid,
  });

  /// The author [uid] of [event] puts its [sections] in the order given.
  Future<void> reorderSections({
    required GroupEvent event,
    required List<EventSection> sections,
    required String uid,
  });

  /// The author [uid] closes the open [event]: applies [plan] to the debts
  /// and stores the settlement, in one batch.
  Future<void> close({
    required GroupEvent event,
    required EventClosePlan plan,
    required String uid,
  });

  /// The author [uid] reopens the closed [event]; its payments stay in
  /// Saldos.
  Future<void> reopen({required GroupEvent event, required String uid});

  /// The author [uid] deletes [event] and its active [debts] (soft delete),
  /// in one batch.
  Future<void> delete({
    required GroupEvent event,
    required List<LedgerMovement> debts,
    required String uid,
  });
}

class FirestoreEventsRepository implements EventsRepository {
  FirestoreEventsRepository(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _group(String groupId) =>
      _firestore.collection(FirestoreCollections.groups).doc(groupId);

  CollectionReference<Map<String, dynamic>> _events(String groupId) =>
      _group(groupId).collection(FirestoreCollections.groupEvents);

  CollectionReference<Map<String, dynamic>> _sections(
    String groupId,
    String eventId,
  ) =>
      _events(groupId)
          .doc(eventId)
          .collection(FirestoreCollections.eventSections);

  CollectionReference<Map<String, dynamic>> _movements(String groupId) =>
      _group(groupId).collection(FirestoreCollections.groupMovements);

  DocumentReference<Map<String, dynamic>> _newAuditEntry(String groupId) =>
      _group(groupId).collection(FirestoreCollections.groupAuditLog).doc();

  /// Index `deleted` + `dateFrom` (see `firestore.indexes.json`). Old outings
  /// that were never migrated have no `dateFrom`, so they are left out.
  @override
  Stream<List<GroupEvent>> watchEvents(String groupId) =>
      _events(groupId)
          .where(EventFields.deleted, isEqualTo: false)
          .orderBy(EventFields.dateFrom, descending: true)
          .snapshots()
          .map(
            (snapshot) => [
              for (final doc in snapshot.docs)
                ?EventMapper.fromFirestore(groupId, doc.id, doc.data()),
            ],
          )
          .handleError(_rethrow);

  @override
  Stream<GroupEvent?> watchEvent(String groupId, String eventId) =>
      _events(groupId)
          .doc(eventId)
          .snapshots()
          .map((doc) {
            final data = doc.data();
            return data == null
                ? null
                : EventMapper.fromFirestore(groupId, doc.id, data);
          })
          .handleError(_rethrow);

  /// Index `deleted` + `order` (see `firestore.indexes.json`).
  @override
  Stream<List<EventSection>> watchSections(String groupId, String eventId) =>
      _sections(groupId, eventId)
          .where(SectionFields.deleted, isEqualTo: false)
          .orderBy(SectionFields.order)
          .snapshots()
          .map(
            (snapshot) => [
              for (final doc in snapshot.docs)
                ?EventMapper.sectionFromFirestore(
                  groupId,
                  eventId,
                  doc.id,
                  doc.data(),
                ),
            ],
          )
          .handleError(_rethrow);

  @override
  Stream<List<LedgerMovement>> watchEventDebts(
    String groupId,
    String eventId,
  ) =>
      _movements(groupId)
          .where(MovementFields.eventId, isEqualTo: eventId)
          .snapshots()
          .map(
            (snapshot) => [
              for (final doc in snapshot.docs)
                ?MovementMapper.fromFirestore(groupId, doc.id, doc.data()),
            ],
          )
          .handleError(_rethrow);

  @override
  Future<String> create(GroupEvent event, List<EventSection> sections) =>
      _guard(() async {
        final ref = _events(event.groupId).doc();
        final saved = event.copyWith(id: ref.id);
        final batch = _firestore.batch()
          ..set(ref, EventMapper.create(saved))
          ..set(
            _newAuditEntry(event.groupId),
            EventMapper.auditEntry(
              action: AuditLogFields.actionCreate,
              entity: EventFields.auditEntity,
              entityId: ref.id,
              uid: event.createdBy,
              after: EventMapper.snapshot(saved),
            ),
          );
        for (var i = 0; i < sections.length; i++) {
          final section = sections[i].copyWith(
            eventId: ref.id,
            groupId: event.groupId,
            order: i,
          );
          _addSection(batch, section);
        }
        await batch.commit();
        return ref.id;
      });

  @override
  Future<void> update({
    required GroupEvent before,
    required GroupEvent event,
    required String uid,
  }) => _guard(() async {
    if (before.createdBy != uid || !before.isOpen) {
      throw const MovementNotAllowed();
    }
    final batch = _firestore.batch()
      ..update(_events(event.groupId).doc(event.id), EventMapper.update(event))
      ..set(
        _newAuditEntry(event.groupId),
        EventMapper.auditEntry(
          action: AuditLogFields.actionUpdate,
          entity: EventFields.auditEntity,
          entityId: event.id,
          uid: uid,
          before: EventMapper.snapshot(before),
          after: EventMapper.snapshot(event),
        ),
      );
    await batch.commit();
  });

  /// Adds the creation of [section] and its audit entry to [batch].
  String _addSection(WriteBatch batch, EventSection section) {
    final ref = _sections(section.groupId, section.eventId).doc();
    batch
      ..set(ref, EventMapper.sectionCreate(section))
      ..set(
        _newAuditEntry(section.groupId),
        EventMapper.auditEntry(
          action: AuditLogFields.actionCreate,
          entity: SectionFields.auditEntity,
          entityId: ref.id,
          uid: section.createdBy,
          after: {
            ...EventMapper.sectionContent(section),
            'eventId': section.eventId,
          },
        ),
      );
    return ref.id;
  }

  @override
  Future<String> addSection(EventSection section) => _guard(() async {
    final batch = _firestore.batch();
    final id = _addSection(batch, section);
    await batch.commit();
    return id;
  });

  @override
  Future<void> updateSection({
    required EventSection before,
    required EventSection section,
    required String uid,
  }) => _guard(() async {
    final batch = _firestore.batch()
      ..update(
        _sections(section.groupId, section.eventId).doc(section.id),
        EventMapper.sectionUpdate(section),
      )
      ..set(
        _newAuditEntry(section.groupId),
        EventMapper.auditEntry(
          action: AuditLogFields.actionUpdate,
          entity: SectionFields.auditEntity,
          entityId: section.id,
          uid: uid,
          before: {
            ...EventMapper.sectionContent(before),
            'eventId': before.eventId,
          },
          after: {
            ...EventMapper.sectionContent(section),
            'eventId': section.eventId,
          },
        ),
      );
    await batch.commit();
  });

  @override
  Future<void> deleteSection({
    required EventSection section,
    required String uid,
  }) => _guard(() async {
    final batch = _firestore.batch()
      ..update(
        _sections(section.groupId, section.eventId).doc(section.id),
        EventMapper.sectionSoftDelete(),
      )
      ..set(
        _newAuditEntry(section.groupId),
        EventMapper.auditEntry(
          action: AuditLogFields.actionDelete,
          entity: SectionFields.auditEntity,
          entityId: section.id,
          uid: uid,
          before: {
            ...EventMapper.sectionContent(section),
            'eventId': section.eventId,
          },
        ),
      );
    await batch.commit();
  });

  @override
  Future<void> reorderSections({
    required GroupEvent event,
    required List<EventSection> sections,
    required String uid,
  }) => _guard(() async {
    if (event.createdBy != uid || !event.isOpen) {
      throw const MovementNotAllowed();
    }
    final batch = _firestore.batch();
    for (var i = 0; i < sections.length; i++) {
      final section = sections[i];
      if (section.order == i) continue;
      batch
        ..update(
          _sections(event.groupId, event.id).doc(section.id),
          EventMapper.sectionMove(i),
        )
        ..set(
          _newAuditEntry(event.groupId),
          EventMapper.auditEntry(
            action: AuditLogFields.actionUpdate,
            entity: SectionFields.auditEntity,
            entityId: section.id,
            uid: uid,
            before: {SectionFields.order: section.order},
            after: {SectionFields.order: i},
          ),
        );
    }
    await batch.commit();
  });

  @override
  Future<void> close({
    required GroupEvent event,
    required EventClosePlan plan,
    required String uid,
  }) => _guard(() async {
    if (event.createdBy != uid || !event.isOpen) {
      throw const MovementNotAllowed();
    }
    final batch = _firestore.batch();
    for (final debt in plan.toDelete) {
      _addDebtDelete(batch, debt, uid);
    }
    // The settlement in force: what stays plus what is created now.
    final settlement = <SettlementTransfer>[
      for (final debt in plan.kept)
        SettlementTransfer(
          from: debt.debtorUid,
          to: debt.creditorUid,
          amount: debt.amount,
          movementId: debt.id,
        ),
    ];
    for (final transfer in plan.toCreate) {
      final debt = EventMapper.debtOf(event, transfer, uid);
      final ref = _movements(event.groupId).doc();
      batch
        ..set(ref, MovementMapper.create(debt))
        ..set(
          _newAuditEntry(event.groupId),
          MovementMapper.auditEntry(
            action: AuditLogFields.actionCreate,
            movementId: ref.id,
            uid: uid,
            after: MovementMapper.content(debt),
          ),
        );
      settlement.add(
        SettlementTransfer(
          from: transfer.fromUid,
          to: transfer.toUid,
          amount: transfer.amount,
          movementId: ref.id,
        ),
      );
    }
    final version = event.settlementVersion + 1;
    final closed = event.copyWith(
      status: EventStatus.closed,
      settlementVersion: version,
      settlement: settlement,
    );
    batch
      ..update(
        _events(event.groupId).doc(event.id),
        EventMapper.close(uid: uid, version: version, settlement: settlement),
      )
      ..set(
        _newAuditEntry(event.groupId),
        EventMapper.auditEntry(
          action: AuditLogFields.actionUpdate,
          entity: EventFields.auditEntity,
          entityId: event.id,
          uid: uid,
          before: EventMapper.snapshot(event),
          after: EventMapper.snapshot(closed),
        ),
      );
    await batch.commit();
  });

  @override
  Future<void> reopen({required GroupEvent event, required String uid}) =>
      _guard(() async {
        if (event.createdBy != uid || !event.isClosed) {
          throw const MovementNotAllowed();
        }
        final batch = _firestore.batch()
          ..update(_events(event.groupId).doc(event.id), EventMapper.reopen())
          ..set(
            _newAuditEntry(event.groupId),
            EventMapper.auditEntry(
              action: AuditLogFields.actionUpdate,
              entity: EventFields.auditEntity,
              entityId: event.id,
              uid: uid,
              before: EventMapper.snapshot(event),
              after: EventMapper.snapshot(
                event.copyWith(status: EventStatus.open),
              ),
            ),
          );
        await batch.commit();
      });

  @override
  Future<void> delete({
    required GroupEvent event,
    required List<LedgerMovement> debts,
    required String uid,
  }) => _guard(() async {
    if (event.createdBy != uid) throw const MovementNotAllowed();
    final batch = _firestore.batch()
      ..update(_events(event.groupId).doc(event.id), EventMapper.softDelete())
      ..set(
        _newAuditEntry(event.groupId),
        EventMapper.auditEntry(
          action: AuditLogFields.actionDelete,
          entity: EventFields.auditEntity,
          entityId: event.id,
          uid: uid,
          before: EventMapper.snapshot(event),
        ),
      );
    for (final debt in debts) {
      if (debt.isActive) _addDebtDelete(batch, debt, uid);
    }
    await batch.commit();
  });

  /// Adds the soft delete of [debt] by [uid] and its audit entry to
  /// [batch].
  void _addDebtDelete(WriteBatch batch, LedgerMovement debt, String uid) {
    if (!debt.canDelete(uid)) throw const MovementNotAllowed();
    batch
      ..update(
        _movements(debt.groupId).doc(debt.id),
        MovementMapper.softDelete(),
      )
      ..set(
        _newAuditEntry(debt.groupId),
        MovementMapper.auditEntry(
          action: AuditLogFields.actionDelete,
          movementId: debt.id,
          uid: uid,
          before: MovementMapper.content(debt),
        ),
      );
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error, stackTrace) {
      throw _map(error, stackTrace);
    }
  }

  static Never _rethrow(Object error, StackTrace stackTrace) =>
      throw _map(error, stackTrace);

  static MovementFailure _map(Object error, StackTrace stackTrace) =>
      FirestoreOutingsRepository.mapError(
        error,
        stackTrace,
        name: 'fbu.events',
      );
}
