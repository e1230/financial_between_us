import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/data/firestore_collections.dart';
import '../../groups/data/group_mapper.dart' show AuditLogFields;
import '../domain/contact.dart';
import '../domain/contact_failure.dart';
import 'contact_mapper.dart';

/// The catalog of contacts (people without an account) of a user. Every
/// method throws a [ContactFailure] on error.
abstract interface class ContactsRepository {
  /// Live contacts of [uid], the deleted ones included (their movements
  /// still need a name), by name.
  Stream<List<ExternalContact>> watch(String uid);

  /// Saves a new contact of [uid] (its `id` is ignored) and returns its id.
  Future<String> create({
    required String uid,
    required ExternalContact contact,
  });

  /// Saves the changes of [contact].
  Future<void> update({required String uid, required ExternalContact contact});

  /// Deletes [contact] (soft delete: it and its movements stay).
  Future<void> delete({required String uid, required ExternalContact contact});
}

class FirestoreContactsRepository implements ContactsRepository {
  FirestoreContactsRepository(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _firestore.collection(FirestoreCollections.users).doc(uid);

  CollectionReference<Map<String, dynamic>> _contacts(String uid) =>
      _user(uid).collection(FirestoreCollections.contacts);

  DocumentReference<Map<String, dynamic>> _newAuditEntry(String uid) =>
      _user(uid).collection(FirestoreCollections.userAuditLog).doc();

  // DECISIÓN: filtered and sorted here instead of in the query: a catalog
  // has a few dozen contacts at most and it saves a composite index.
  @override
  Stream<List<ExternalContact>> watch(String uid) =>
      _contacts(uid)
          .snapshots()
          .map(
            (snapshot) => sortContacts([
              for (final doc in snapshot.docs)
                ContactMapper.fromFirestore(doc.id, doc.data()),
            ]),
          )
          .handleError((Object error, StackTrace stackTrace) {
            throw _map(error, stackTrace);
          });

  @override
  Future<String> create({
    required String uid,
    required ExternalContact contact,
  }) => _guard(() async {
    final ref = _contacts(uid).doc();
    await (_firestore.batch()
          ..set(ref, ContactMapper.create(contact))
          ..set(
            _newAuditEntry(uid),
            ContactMapper.auditEntry(
              action: AuditLogFields.actionCreate,
              contactId: ref.id,
              uid: uid,
              after: ContactMapper.content(contact),
            ),
          ))
        .commit();
    return ref.id;
  });

  @override
  Future<void> update({
    required String uid,
    required ExternalContact contact,
  }) => _guard(() async {
    final ref = _contacts(uid).doc(contact.id);
    await _firestore.runTransaction((tx) async {
      final data = (await tx.get(ref)).data();
      if (data == null) throw const ContactNotFound();
      final before = ContactMapper.fromFirestore(ref.id, data);
      if (before.isDeleted) throw const ContactNotFound();
      tx
        ..update(ref, ContactMapper.update(contact))
        ..set(
          _newAuditEntry(uid),
          ContactMapper.auditEntry(
            action: AuditLogFields.actionUpdate,
            contactId: ref.id,
            uid: uid,
            before: ContactMapper.content(before),
            after: ContactMapper.content(contact),
          ),
        );
    });
  });

  @override
  Future<void> delete({
    required String uid,
    required ExternalContact contact,
  }) => _guard(() async {
    final ref = _contacts(uid).doc(contact.id);
    await (_firestore.batch()
          ..update(ref, ContactMapper.softDelete())
          ..set(
            _newAuditEntry(uid),
            ContactMapper.auditEntry(
              action: AuditLogFields.actionDelete,
              contactId: ref.id,
              uid: uid,
              before: ContactMapper.content(contact),
            ),
          ))
        .commit();
  });

  /// Runs [action] and converts any error into a [ContactFailure].
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error, stackTrace) {
      throw _map(error, stackTrace);
    }
  }

  static ContactFailure _map(Object error, StackTrace stackTrace) {
    if (error is ContactFailure) return error;
    developer.log(
      'Contact request failed',
      name: 'fbu.contacts',
      error: error,
      stackTrace: stackTrace,
    );
    if (error is FirebaseException) {
      return switch (error.code) {
        'unavailable' || 'deadline-exceeded' => const ContactNetworkFailure(),
        'not-found' => const ContactNotFound(),
        _ => UnknownContactFailure(error.code),
      };
    }
    return const UnknownContactFailure();
  }
}
