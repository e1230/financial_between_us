import 'package:financial_between_us/features/balances/domain/ledger_movement.dart';
import 'package:financial_between_us/features/balances/domain/movement_failure.dart';
import 'package:financial_between_us/features/outings/data/outing_mapper.dart';
import 'package:financial_between_us/features/outings/data/outing_photo_uploader.dart';
import 'package:financial_between_us/features/outings/data/photo_crop.dart';
import 'package:financial_between_us/features/outings/data/price_reader.dart';
import 'package:financial_between_us/features/outings/data/outings_repository.dart';
import 'package:financial_between_us/features/outings/domain/outing_edit_plan.dart';
import 'package:financial_between_us/features/outings/domain/outing_splitter.dart';
import 'package:financial_between_us/features/outings/domain/group_outing.dart';
import 'package:financial_between_us/features/payment_accounts/domain/payment_account.dart';
import 'package:flutter/painting.dart';

import 'movements_fakes.dart';

/// Outings in memory over a [FakeMovementsRepository]: creating, editing or
/// deleting one writes its debts there, so Saldos sees them.
class FakeOutingsRepository implements OutingsRepository {
  FakeOutingsRepository(
    this.movements, [
    Iterable<GroupOuting> outings = const [],
  ]) {
    for (final e in outings) {
      _outings[e.id] = e;
    }
  }

  final FakeMovementsRepository movements;
  final Map<String, GroupOuting> _outings = {};
  int _nextId = 1;

  /// What every write did, like `create:ev1` or `delete:ev1`.
  final List<String> calls = [];

  /// The debts written for each outing, in order.
  final Map<String, List<OutingDebt>> written = {};

  /// Thrown by the next write.
  Object? writeError;

  GroupOuting? outingOf(String id) => _outings[id];

  List<GroupOuting> _list(String groupId) => [
    for (final e in _outings.values)
      if (e.groupId == groupId && !e.deleted) e,
  ]..sort((a, b) => b.date.compareTo(a.date));

  // Any write to the movements (or to the outings, which also write there)
  // re-emits.
  Stream<T> _live<T>(String groupId, T Function() read) =>
      movements.watchGroup(groupId).map((_) => read());

  @override
  Stream<List<GroupOuting>> watch(String groupId) => watchOutings(groupId);

  @override
  Stream<List<GroupOuting>> watchOutings(String groupId) =>
      _live(groupId, () => _list(groupId));

  @override
  Stream<GroupOuting?> watchOuting(String groupId, String outingId) =>
      _live(groupId, () => _outings[outingId]);

  @override
  Stream<List<LedgerMovement>> watchOutingDebts(
    String groupId,
    String outingId,
  ) => _live(
    groupId,
    () => [
      for (final m in movements.movementsOf(groupId))
        if (m.isDebt && m.outingId == outingId) m,
    ],
  );

  void _throwIfNeeded() {
    final error = writeError;
    if (error != null) {
      writeError = null;
      throw error;
    }
  }

  @override
  Future<String> create(GroupOuting outing, List<OutingDebt> debts) async {
    _throwIfNeeded();
    final id = 'ev${_nextId++}';
    final saved = outing.copyWith(id: id, createdAt: DateTime.now());
    _outings[id] = saved;
    calls.add('create:$id');
    written[id] = debts;
    for (final d in debts) {
      await movements.registerDebt(
        OutingMapper.debtOf(saved, d, outing.createdBy),
      );
    }
    return id;
  }

  @override
  Future<void> update({
    required GroupOuting before,
    required GroupOuting outing,
    required OutingEditPlan plan,
    required String uid,
  }) async {
    _throwIfNeeded();
    if (before.createdBy != uid) throw const MovementNotAllowed();
    _outings[outing.id] = outing;
    calls.add('update:${outing.id}');
    for (final d in plan.toDelete) {
      await movements.delete(movement: d, uid: uid);
    }
    for (final d in plan.toCreate) {
      await movements.registerDebt(OutingMapper.debtOf(outing, d, uid));
    }
  }

  @override
  Future<void> delete({
    required GroupOuting outing,
    required List<LedgerMovement> debts,
    required String uid,
  }) async {
    _throwIfNeeded();
    if (outing.createdBy != uid) throw const MovementNotAllowed();
    _outings[outing.id] = outing.copyWith(
      deleted: true,
      deletedAt: DateTime.now(),
    );
    calls.add('delete:${outing.id}');
    for (final d in debts) {
      await movements.delete(movement: d, uid: uid);
    }
  }
}

// --- Data of the captures (section 10 of the handoff) ----------------------

GroupOuting _outing(
  String id,
  String name,
  int month,
  int day, {
  required String payer,
  required List<String> people,
  required int share,
  String description = '',
}) => GroupOuting(
  id: id,
  groupId: sampleGroupId,
  name: name,
  description: description,
  total: share * people.length,
  date: DateTime(2026, month, day, 20),
  createdBy: payer,
  payers: [OutingPayer(uid: payer, amount: share * people.length)],
  participants: [
    for (final uid in people) OutingParticipant(uid: uid, share: share),
  ],
);

/// Open: Crepes & Waffles (Juliana owes), Andrés Carne de Res (Santi
/// owes), Bogotá Beer Company (Carlos paid; the user and Valentina owe)
/// and Bolos en Unicentro (Santi paid 10.000 of 26.000). Closed: Crepes &
/// Waffles of October and Pizza del viernes.
List<GroupOuting> sampleOutings() => [
  _outing(
    'crepes',
    'Crepes & Waffles',
    11,
    25,
    payer: sampleMe,
    people: const [sampleMe, 'juliana', 'santi', 'nico'],
    share: 32000,
  ),
  _outing(
    'carne',
    'Andrés Carne de Res',
    11,
    22,
    payer: sampleMe,
    people: const [sampleMe, 'santi', 'juliana', 'dani', 'nico', 'feli'],
    share: 41000,
    description: 'Cumpleaños de Dani. Pedimos para compartir y una torta.',
  ),
  _outing(
    'beer',
    'Bogotá Beer Company',
    11,
    22,
    payer: 'carlosm',
    people: const [sampleMe, 'carlosm', 'valen', 'nico'],
    share: 41500,
    description: 'Partido de la selección. Carlos puso la tarjeta.',
  ),
  _outing(
    'bolos',
    'Bolos en Unicentro',
    11,
    21,
    payer: sampleMe,
    people: const [sampleMe, 'santi', 'juliana', 'nico', 'dani'],
    share: 26000,
  ),
  _outing(
    'crepes-oct',
    'Crepes & Waffles',
    10,
    27,
    payer: sampleMe,
    people: const [sampleMe, 'santi', 'juliana', 'feli'],
    share: 35000,
    description: 'Almuerzo después del parcial.',
  ),
  _outing(
    'pizza',
    'Pizza del viernes',
    11,
    8,
    payer: 'carlosm',
    people: const [sampleMe, 'carlosm'],
    share: 44000,
  ),
];

/// The debts of [sampleOutings] and the payments that settle them.
List<LedgerMovement> sampleOutingMovements() {
  final movements = <LedgerMovement>[];
  for (final e in sampleOutings()) {
    final payer = e.payers.single.uid;
    for (final p in e.participants) {
      if (p.uid == payer) continue;
      final id = '${e.id}-${p.uid}';
      movements.add(
        LedgerMovement(
          id: id,
          groupId: sampleGroupId,
          type: LedgerMovementType.debt,
          debtorUid: p.uid,
          creditorUid: payer,
          amount: p.share,
          kind: DebtKind.outing,
          outingId: e.id,
          outingName: e.name,
          concept: e.name,
          date: e.date,
          createdBy: payer,
          createdAt: e.date,
          seenBy: [payer, p.uid],
        ),
      );
    }
  }
  // Who still owes.
  const pending = {
    'crepes': ['juliana'],
    'carne': ['santi'],
    'beer': [sampleMe, 'valen'],
    'bolos': ['santi'],
  };
  for (final debt in [...movements]) {
    final owes = pending[debt.outingId]?.contains(debt.debtorUid) ?? false;
    final partial = debt.outingId == 'bolos' && debt.debtorUid == 'santi';
    if (owes && !partial) continue;
    final amount = partial ? 10000 : debt.amount;
    movements.add(
      LedgerMovement(
        id: 'pay-${debt.id}',
        groupId: sampleGroupId,
        type: LedgerMovementType.payment,
        debtorUid: debt.debtorUid,
        creditorUid: debt.creditorUid,
        amount: amount,
        appliedTo: [PaymentApplication(targetId: debt.id, amount: amount)],
        account: const AccountSnapshot(
          type: PaymentAccountType.nequi,
          name: 'Nequi',
        ),
        date: debt.date.add(const Duration(days: 1)),
        createdBy: debt.debtorUid,
        createdAt: debt.date.add(const Duration(days: 1)),
        seenBy: [debt.debtorUid, debt.creditorUid],
      ),
    );
  }
  return movements;
}

/// Returns the next of [readings] for each box (unreadable when empty).
class FakePriceReader implements PriceReader {
  FakePriceReader([Iterable<PriceReading> readings = const []])
    : readings = [...readings];

  final List<PriceReading> readings;

  /// The crops it was asked to read.
  final List<String> paths = [];

  @override
  Future<PriceReading> read(String imagePath) async {
    paths.add(imagePath);
    return readings.isEmpty ? PriceReading.unreadable : readings.removeAt(0);
  }

  @override
  Future<void> close() async {}
}

/// A 1000 × 1500 photo whose crops are not written anywhere.
class FakePhotoProcessor implements PhotoProcessor {
  final List<Rect> crops = [];

  @override
  Future<Size> sizeOf(ImageProvider image) async => const Size(1000, 1500);

  @override
  Future<String> crop(ImageProvider image, Rect box) async {
    crops.add(box);
    return '/tmp/crop-${crops.length}.png';
  }

  @override
  void dispose() {}
}

/// Records uploads instead of calling Cloudinary.
class FakeOutingPhotoUploader implements OutingPhotoUploader {
  final List<String> uploads = [];

  /// How many of the next attempts fail.
  int failures = 0;

  @override
  Future<OutingPhoto> upload(String filePath, {required String groupId}) async {
    uploads.add(filePath);
    if (failures > 0) {
      failures--;
      throw const MovementAttachmentFailure();
    }
    return OutingPhoto(
      url:
          'https://res.cloudinary.com/demo/fbu/outings/$groupId/${uploads.length}.jpg',
      width: 1000,
      height: 1500,
      bytes: 240 * 1024,
    );
  }
}
