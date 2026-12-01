import 'dart:async';

import 'package:financial_between_us/features/balances/data/movements_repository.dart';
import 'package:financial_between_us/features/balances/domain/ledger_movement.dart';
import 'package:financial_between_us/features/balances/domain/movement_failure.dart';
import 'package:financial_between_us/features/contacts/data/contact_movement_mapper.dart';
import 'package:financial_between_us/features/contacts/data/contact_movements_repository.dart';
import 'package:financial_between_us/features/contacts/data/contact_mapper.dart';
import 'package:financial_between_us/features/contacts/data/contacts_repository.dart';
import 'package:financial_between_us/features/contacts/domain/contact.dart';
import 'package:financial_between_us/features/contacts/domain/contact_failure.dart';
import 'package:financial_between_us/features/contacts/domain/contact_party.dart';

/// The catalog of contacts in memory (one user). Writes show up in [watch]
/// right away.
class FakeContactsRepository implements ContactsRepository {
  FakeContactsRepository([Iterable<ExternalContact> contacts = const []]) {
    for (final c in contacts) {
      _byId[c.id] = c;
    }
  }

  final Map<String, ExternalContact> _byId = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _nextId = 1;

  /// What every write did, like `create:Tío Carlos` or `delete:c1`.
  final List<String> calls = [];

  List<ExternalContact> get all => sortContacts(_byId.values);

  @override
  Stream<List<ExternalContact>> watch(String uid) async* {
    yield all;
    yield* _changes.stream.map((_) => all);
  }

  @override
  Future<String> create({
    required String uid,
    required ExternalContact contact,
  }) async {
    final id = 'k${_nextId++}';
    _byId[id] = contact.copyWith(
      id: id,
      name: contact.name.trim(),
      createdAt: DateTime(2026, 11, 30),
    );
    calls.add('create:${contact.name.trim()}');
    _changes.add(null);
    return id;
  }

  @override
  Future<void> update({
    required String uid,
    required ExternalContact contact,
  }) async {
    if (!_byId.containsKey(contact.id)) throw const ContactNotFound();
    _byId[contact.id] = contact;
    calls.add('update:${contact.id}');
    _changes.add(null);
  }

  @override
  Future<void> delete({
    required String uid,
    required ExternalContact contact,
  }) async {
    _byId[contact.id] = contact.copyWith(deletedAt: DateTime(2026, 12));
    calls.add('delete:${contact.id}');
    _changes.add(null);
  }
}

/// The private ledger with the contacts in memory. Writes show up right
/// away, like Firestore's local cache.
class FakeContactMovementsRepository implements ContactMovementsRepository {
  FakeContactMovementsRepository([
    Iterable<LedgerMovement> movements = const [],
  ]) : _movements = [...movements];

  final List<LedgerMovement> _movements;
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _nextId = 1;

  /// What every write did, like `register:debt:cm1` or `delete:cm1`.
  final List<String> calls = [];

  List<LedgerMovement> get movements => List.unmodifiable(_movements);

  List<LedgerMovement> _active() => [
    for (final m in _movements)
      if (m.isActive) m,
  ];

  List<LedgerMovement> _history(String contactId) => [
    for (final m in _movements)
      if (ContactMovementMapper.contactIdOf(m) == contactId) m,
  ]..sort((a, b) => b.date.compareTo(a.date));

  MovementPage _page(List<LedgerMovement> items, int limit) => MovementPage(
    items: items.take(limit).toList(),
    cursor: items.isEmpty ? null : items.take(limit).length,
    hasMore: items.length > limit,
  );

  @override
  Stream<List<LedgerMovement>> watchActive(String uid) async* {
    yield _active();
    yield* _changes.stream.map((_) => _active());
  }

  @override
  Stream<MovementPage> watchHistory({
    required String uid,
    required String contactId,
    required int limit,
  }) async* {
    yield _page(_history(contactId), limit);
    yield* _changes.stream.map((_) => _page(_history(contactId), limit));
  }

  @override
  Future<MovementPage> fetchHistory({
    required String uid,
    required String contactId,
    required int limit,
    required Object after,
  }) async {
    final skip = after as int;
    final rest = _history(contactId).skip(skip).toList();
    return MovementPage(
      items: rest.take(limit).toList(),
      cursor: skip + rest.take(limit).length,
      hasMore: rest.length > limit,
    );
  }

  @override
  Future<String> register(LedgerMovement movement) async {
    if (!ContactLedger.isContacts(movement.groupId)) {
      throw const MovementNotAllowed();
    }
    final id = 'cm${_nextId++}';
    _movements.add(
      movement.copyWith(id: id, createdAt: DateTime(2026, 11, 30, 12)),
    );
    calls.add('register:${movement.type.wire}:$id');
    _changes.add(null);
    return id;
  }

  @override
  Future<void> delete({
    required LedgerMovement movement,
    required String uid,
  }) async {
    if (!movement.canDelete(uid)) throw const MovementNotAllowed();
    final i = _movements.indexWhere((m) => m.id == movement.id);
    _movements[i] = _movements[i].copyWith(
      status: MovementStatus.deleted,
      deletedAt: DateTime(2026, 12),
    );
    calls.add('delete:${movement.id}');
    _changes.add(null);
  }
}

// --- Sample contacts ------------------------------------------------------

const ExternalContact sampleCarlos = ExternalContact(
  id: 'carlos',
  name: 'Tío Carlos',
  colorValue: 0xFFFF8A65,
);

const ExternalContact sampleLaura = ExternalContact(
  id: 'laura',
  name: 'Laura Gómez',
  colorValue: 0xFF4DD0E1,
);

/// A movement of [me] with a contact (see [ContactParty]).
LedgerMovement contactMovement({
  required String id,
  required LedgerMovementType type,
  required String debtor,
  required String creditor,
  required int amount,
  required String me,
  String concept = '',
  DateTime? date,
  List<PaymentApplication> appliedTo = const [],
}) => LedgerMovement(
  id: id,
  groupId: ContactLedger.id,
  type: type,
  debtorUid: debtor,
  creditorUid: creditor,
  amount: amount,
  concept: concept,
  appliedTo: appliedTo,
  date: date ?? DateTime(2026, 11, 20),
  createdBy: me,
  createdAt: date ?? DateTime(2026, 11, 20),
);
