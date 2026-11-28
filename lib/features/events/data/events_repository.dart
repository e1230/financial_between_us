import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/data/firestore_collections.dart';
import '../../balances/data/group_events_repository.dart';
import '../../balances/data/movement_mapper.dart';
import '../../balances/domain/ledger_movement.dart';
import '../../balances/domain/movement_failure.dart';
import '../../groups/data/group_mapper.dart' show AuditLogFields;
import '../domain/event_edit_plan.dart';
import '../domain/event_splitter.dart';
import '../domain/group_event.dart';
import 'event_mapper.dart';

/// Events of the groups and the debts they create. Every method throws a
/// [MovementFailure] on error (events are part of the ledger).
abstract interface class EventsRepository implements GroupEventsRepository {
  /// Live events of [groupId] that are not deleted, newest first.
  Stream<List<GroupEvent>> watchEvents(String groupId);

  /// Live event [eventId] of [groupId] (also once deleted), or `null` when
  /// it does not exist.
  Stream<GroupEvent?> watchEvent(String groupId, String eventId);

  /// Live debts of the event [eventId] in any status (rejected ones show
  /// who rejected their part).
  Stream<List<LedgerMovement>> watchEventDebts(String groupId, String eventId);

  /// Saves the new [event] (its id is ignored) and its [debts], written by
  /// `event.createdBy`, in one batch. Returns the new id.
  Future<String> create(GroupEvent event, List<EventDebt> debts);

  /// Saves the edited [event] (by its author [uid]) and applies [plan] to
  /// its debts, in one batch. [before] is the event as it was.
  Future<void> update({
    required GroupEvent before,
    required GroupEvent event,
    required EventEditPlan plan,
    required String uid,
  });

  /// [uid], the author of [event], deletes it and its active [debts]
  /// (soft delete), in one batch.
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

  CollectionReference<Map<String, dynamic>> _movements(String groupId) =>
      _group(groupId).collection(FirestoreCollections.groupMovements);

  DocumentReference<Map<String, dynamic>> _newAuditEntry(String groupId) =>
      _group(groupId).collection(FirestoreCollections.groupAuditLog).doc();

  @override
  Stream<List<GroupEvent>> watch(String groupId) => watchEvents(groupId);

  /// Index `deleted` + `date` (see `firestore.indexes.json`).
  @override
  Stream<List<GroupEvent>> watchEvents(String groupId) =>
      _events(groupId)
          .where(EventFields.deleted, isEqualTo: false)
          .orderBy(EventFields.date, descending: true)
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
  Future<String> create(GroupEvent event, List<EventDebt> debts) =>
      _guard(() async {
        final ref = _events(event.groupId).doc();
        final saved = event.copyWith(id: ref.id);
        final batch = _firestore.batch()
          ..set(ref, EventMapper.create(saved))
          ..set(
            _newAuditEntry(event.groupId),
            EventMapper.auditEntry(
              action: AuditLogFields.actionCreate,
              eventId: ref.id,
              uid: event.createdBy,
              after: EventMapper.content(saved),
            ),
          );
        for (final debt in debts) {
          _addDebt(batch, EventMapper.debtOf(saved, debt, event.createdBy));
        }
        await batch.commit();
        return ref.id;
      });

  @override
  Future<void> update({
    required GroupEvent before,
    required GroupEvent event,
    required EventEditPlan plan,
    required String uid,
  }) => _guard(() async {
    if (before.createdBy != uid) throw const MovementNotAllowed();
    final batch = _firestore.batch()
      ..update(_events(event.groupId).doc(event.id), EventMapper.update(event))
      ..set(
        _newAuditEntry(event.groupId),
        EventMapper.auditEntry(
          action: AuditLogFields.actionUpdate,
          eventId: event.id,
          uid: uid,
          before: EventMapper.content(before),
          after: EventMapper.content(event),
        ),
      );
    for (final debt in plan.toDelete) {
      _addDebtDelete(batch, debt, uid);
    }
    for (final debt in plan.toCreate) {
      _addDebt(batch, EventMapper.debtOf(event, debt, uid));
    }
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
          eventId: event.id,
          uid: uid,
          before: EventMapper.content(event),
        ),
      );
    for (final debt in debts) {
      if (debt.isActive) _addDebtDelete(batch, debt, uid);
    }
    await batch.commit();
  });

  /// Adds the creation of [debt] and its audit entry to [batch].
  void _addDebt(WriteBatch batch, LedgerMovement debt) {
    final ref = _movements(debt.groupId).doc();
    batch
      ..set(ref, MovementMapper.create(debt))
      ..set(
        _newAuditEntry(debt.groupId),
        MovementMapper.auditEntry(
          action: AuditLogFields.actionCreate,
          movementId: ref.id,
          uid: debt.createdBy,
          after: MovementMapper.content(debt),
        ),
      );
  }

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

  static MovementFailure _map(Object error, StackTrace stackTrace) {
    if (error is MovementFailure) return error;
    developer.log(
      'Event request failed',
      name: 'fbu.events',
      error: error,
      stackTrace: stackTrace,
    );
    if (error is FirebaseException) {
      return switch (error.code) {
        'unavailable' || 'deadline-exceeded' => const MovementNetworkFailure(),
        'permission-denied' || 'not-found' => const MovementNotAllowed(),
        _ => UnknownMovementFailure(error.code),
      };
    }
    return const UnknownMovementFailure();
  }
}
