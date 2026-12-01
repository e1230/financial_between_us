import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/data/firestore_collections.dart';
import '../../balances/data/movement_mapper.dart';
import '../../balances/data/movements_repository.dart' show MovementPage;
import '../../balances/domain/ledger_movement.dart';
import '../../balances/domain/movement_failure.dart';
import '../../groups/data/group_mapper.dart' show AuditLogFields;
import 'contact_movement_mapper.dart';

/// Debts and payments of a user with their contacts: a private ledger that
/// nobody else reads and that never notifies anyone. Its movements are
/// [LedgerMovement]s of the `ContactLedger`. Every method throws a
/// [MovementFailure] on error.
abstract interface class ContactMovementsRepository {
  /// Live **active** movements of [uid] with all their contacts, in no
  /// particular order: what the balances need.
  Stream<List<LedgerMovement>> watchActive(String uid);

  /// Live newest [limit] movements (any status) of [uid] with the contact
  /// [contactId]: the first page of its history.
  Stream<MovementPage> watchHistory({
    required String uid,
    required String contactId,
    required int limit,
  });

  /// The [limit] movements of the same history older than [after].
  Future<MovementPage> fetchHistory({
    required String uid,
    required String contactId,
    required int limit,
    required Object after,
  });

  /// Saves the new [movement] (a debt or a payment; its id is ignored) and
  /// returns its id.
  Future<String> register(LedgerMovement movement);

  /// [uid], the author of [movement], deletes it (soft delete).
  Future<void> delete({required LedgerMovement movement, required String uid});
}

class FirestoreContactMovementsRepository
    implements ContactMovementsRepository {
  FirestoreContactMovementsRepository(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _firestore.collection(FirestoreCollections.users).doc(uid);

  CollectionReference<Map<String, dynamic>> _movements(String uid) =>
      _user(uid).collection(FirestoreCollections.contactMovements);

  DocumentReference<Map<String, dynamic>> _newAuditEntry(String uid) =>
      _user(uid).collection(FirestoreCollections.userAuditLog).doc();

  static List<LedgerMovement> _items(
    Iterable<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) => [
    for (final doc in docs)
      ?ContactMovementMapper.fromFirestore(doc.id, doc.data()),
  ];

  @override
  Stream<List<LedgerMovement>> watchActive(String uid) =>
      _movements(uid)
          .where(MovementFields.status, isEqualTo: MovementStatus.active.wire)
          .snapshots()
          .map((snapshot) => _items(snapshot.docs))
          .handleError((Object error, StackTrace stackTrace) {
            throw _map(error, stackTrace);
          });

  /// The history with [contactId], newest first (index `contactId` +
  /// `date`).
  Query<Map<String, dynamic>> _historyQuery(String uid, String contactId) =>
      _movements(uid)
          .where(ContactMovementFields.contactId, isEqualTo: contactId)
          .orderBy(MovementFields.date, descending: true);

  static MovementPage _page(
    QuerySnapshot<Map<String, dynamic>> snapshot,
    int limit,
  ) {
    final docs = snapshot.docs;
    return MovementPage(
      items: _items(docs),
      cursor: docs.isEmpty ? null : docs.last,
      hasMore: docs.length >= limit,
    );
  }

  @override
  Stream<MovementPage> watchHistory({
    required String uid,
    required String contactId,
    required int limit,
  }) => _historyQuery(uid, contactId)
      .limit(limit)
      .snapshots()
      .map((snapshot) => _page(snapshot, limit))
      .handleError((Object error, StackTrace stackTrace) {
        throw _map(error, stackTrace);
      });

  @override
  Future<MovementPage> fetchHistory({
    required String uid,
    required String contactId,
    required int limit,
    required Object after,
  }) => _guard(() async {
    if (after is! DocumentSnapshot) {
      throw ArgumentError.value(after, 'after', 'not a cursor of this query');
    }
    final snapshot = await _historyQuery(
      uid,
      contactId,
    ).startAfterDocument(after).limit(limit).get();
    return _page(snapshot, limit);
  });

  @override
  Future<String> register(LedgerMovement movement) => _guard(() async {
    final uid = movement.createdBy;
    final ref = _movements(uid).doc();
    await (_firestore.batch()
          ..set(ref, ContactMovementMapper.create(movement))
          ..set(
            _newAuditEntry(uid),
            ContactMovementMapper.auditEntry(
              action: AuditLogFields.actionCreate,
              movementId: ref.id,
              uid: uid,
              after: ContactMovementMapper.content(movement),
            ),
          ))
        .commit();
    return ref.id;
  });

  @override
  Future<void> delete({
    required LedgerMovement movement,
    required String uid,
  }) => _guard(() async {
    if (!movement.canDelete(uid)) throw const MovementNotAllowed();
    await (_firestore.batch()
          ..update(
            _movements(uid).doc(movement.id),
            MovementMapper.softDelete(),
          )
          ..set(
            _newAuditEntry(uid),
            ContactMovementMapper.auditEntry(
              action: AuditLogFields.actionDelete,
              movementId: movement.id,
              uid: uid,
              before: ContactMovementMapper.content(movement),
            ),
          ))
        .commit();
  });

  /// Runs [action] and converts any error into a [MovementFailure].
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error, stackTrace) {
      throw _map(error, stackTrace);
    }
  }

  static MovementFailure _map(Object error, StackTrace stackTrace) {
    if (error is MovementFailure) return error;
    developer.log(
      'Contact movement request failed',
      name: 'fbu.contactMovements',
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
