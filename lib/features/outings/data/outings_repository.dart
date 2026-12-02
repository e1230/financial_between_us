import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/data/firestore_collections.dart';
import '../../balances/data/group_outings_repository.dart';
import '../../balances/data/movement_mapper.dart';
import '../../balances/domain/ledger_movement.dart';
import '../../balances/domain/movement_failure.dart';
import '../../groups/data/group_mapper.dart' show AuditLogFields;
import '../domain/outing_edit_plan.dart';
import '../domain/outing_splitter.dart';
import '../domain/group_outing.dart';
import 'outing_mapper.dart';

/// Outings of the groups and the debts they create. Every method throws a
/// [MovementFailure] on error (outings are part of the ledger).
abstract interface class OutingsRepository implements GroupOutingsRepository {
  /// Live outings of [groupId] that are not deleted, newest first.
  Stream<List<GroupOuting>> watchOutings(String groupId);

  /// Live outing [outingId] of [groupId] (also once deleted), or `null` when
  /// it does not exist.
  Stream<GroupOuting?> watchOuting(String groupId, String outingId);

  /// Live debts of the outing [outingId] in any status (rejected ones show
  /// who rejected their part).
  Stream<List<LedgerMovement>> watchOutingDebts(
    String groupId,
    String outingId,
  );

  /// Saves the new [outing] (its id is ignored) and its [debts], written by
  /// `outing.createdBy`, in one batch. Returns the new id.
  Future<String> create(GroupOuting outing, List<OutingDebt> debts);

  /// Saves the edited [outing] (by its author [uid]) and applies [plan] to
  /// its debts, in one batch. [before] is the outing as it was.
  Future<void> update({
    required GroupOuting before,
    required GroupOuting outing,
    required OutingEditPlan plan,
    required String uid,
  });

  /// [uid], the author of [outing], deletes it and its active [debts]
  /// (soft delete), in one batch.
  Future<void> delete({
    required GroupOuting outing,
    required List<LedgerMovement> debts,
    required String uid,
  });
}

class FirestoreOutingsRepository implements OutingsRepository {
  FirestoreOutingsRepository(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _group(String groupId) =>
      _firestore.collection(FirestoreCollections.groups).doc(groupId);

  CollectionReference<Map<String, dynamic>> _outings(String groupId) =>
      _group(groupId).collection(FirestoreCollections.groupOutings);

  CollectionReference<Map<String, dynamic>> _movements(String groupId) =>
      _group(groupId).collection(FirestoreCollections.groupMovements);

  DocumentReference<Map<String, dynamic>> _newAuditEntry(String groupId) =>
      _group(groupId).collection(FirestoreCollections.groupAuditLog).doc();

  @override
  Stream<List<GroupOuting>> watch(String groupId) => watchOutings(groupId);

  /// Index `deleted` + `date` (see `firestore.indexes.json`).
  @override
  Stream<List<GroupOuting>> watchOutings(String groupId) =>
      _outings(groupId)
          .where(OutingFields.deleted, isEqualTo: false)
          .orderBy(OutingFields.date, descending: true)
          .snapshots()
          .map(
            (snapshot) => [
              for (final doc in snapshot.docs)
                ?OutingMapper.fromFirestore(groupId, doc.id, doc.data()),
            ],
          )
          .handleError(_rethrow);

  @override
  Stream<GroupOuting?> watchOuting(String groupId, String outingId) =>
      _outings(groupId)
          .doc(outingId)
          .snapshots()
          .map((doc) {
            final data = doc.data();
            return data == null
                ? null
                : OutingMapper.fromFirestore(groupId, doc.id, data);
          })
          .handleError(_rethrow);

  @override
  Stream<List<LedgerMovement>> watchOutingDebts(
    String groupId,
    String outingId,
  ) =>
      _movements(groupId)
          .where(MovementFields.outingId, isEqualTo: outingId)
          .snapshots()
          .map(
            (snapshot) => [
              for (final doc in snapshot.docs)
                ?MovementMapper.fromFirestore(groupId, doc.id, doc.data()),
            ],
          )
          .handleError(_rethrow);

  @override
  Future<String> create(GroupOuting outing, List<OutingDebt> debts) =>
      _guard(() async {
        final ref = _outings(outing.groupId).doc();
        final saved = outing.copyWith(id: ref.id);
        final batch = _firestore.batch()
          ..set(ref, OutingMapper.create(saved))
          ..set(
            _newAuditEntry(outing.groupId),
            OutingMapper.auditEntry(
              action: AuditLogFields.actionCreate,
              outingId: ref.id,
              uid: outing.createdBy,
              after: OutingMapper.content(saved),
            ),
          );
        for (final debt in debts) {
          _addDebt(batch, OutingMapper.debtOf(saved, debt, outing.createdBy));
        }
        await batch.commit();
        return ref.id;
      });

  @override
  Future<void> update({
    required GroupOuting before,
    required GroupOuting outing,
    required OutingEditPlan plan,
    required String uid,
  }) => _guard(() async {
    if (before.createdBy != uid) throw const MovementNotAllowed();
    final batch = _firestore.batch()
      ..update(
        _outings(outing.groupId).doc(outing.id),
        OutingMapper.update(outing),
      )
      ..set(
        _newAuditEntry(outing.groupId),
        OutingMapper.auditEntry(
          action: AuditLogFields.actionUpdate,
          outingId: outing.id,
          uid: uid,
          before: OutingMapper.content(before),
          after: OutingMapper.content(outing),
        ),
      );
    for (final debt in plan.toDelete) {
      _addDebtDelete(batch, debt, uid);
    }
    for (final debt in plan.toCreate) {
      _addDebt(batch, OutingMapper.debtOf(outing, debt, uid));
    }
    await batch.commit();
  });

  @override
  Future<void> delete({
    required GroupOuting outing,
    required List<LedgerMovement> debts,
    required String uid,
  }) => _guard(() async {
    if (outing.createdBy != uid) throw const MovementNotAllowed();
    final batch = _firestore.batch()
      ..update(
        _outings(outing.groupId).doc(outing.id),
        OutingMapper.softDelete(),
      )
      ..set(
        _newAuditEntry(outing.groupId),
        OutingMapper.auditEntry(
          action: AuditLogFields.actionDelete,
          outingId: outing.id,
          uid: uid,
          before: OutingMapper.content(outing),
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
      throw mapError(error, stackTrace);
    }
  }

  static Never _rethrow(Object error, StackTrace stackTrace) =>
      throw mapError(error, stackTrace);

  /// The [MovementFailure] of [error], logged under [name] (also used by
  /// the events repository).
  static MovementFailure mapError(
    Object error,
    StackTrace stackTrace, {
    String name = 'fbu.outings',
  }) {
    if (error is MovementFailure) return error;
    developer.log(
      'Outing request failed',
      name: name,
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
