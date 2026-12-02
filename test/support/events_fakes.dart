import 'dart:async';

import 'package:financial_between_us/features/balances/domain/debt.dart';
import 'package:financial_between_us/features/balances/domain/ledger_movement.dart';
import 'package:financial_between_us/features/balances/domain/movement_failure.dart';
import 'package:financial_between_us/features/events/data/event_mapper.dart';
import 'package:financial_between_us/features/events/data/events_repository.dart';
import 'package:financial_between_us/features/events/domain/event_close_plan.dart';
import 'package:financial_between_us/features/events/domain/group_event.dart';
import 'package:financial_between_us/features/outings/domain/group_outing.dart';
import 'package:financial_between_us/features/outings/domain/outing_splitter.dart';
import 'package:financial_between_us/features/payment_accounts/domain/payment_account.dart';

import 'movements_fakes.dart';

/// Events and their sections in memory over a [FakeMovementsRepository]:
/// closing one writes its payments there, so Saldos sees them.
class FakeEventsRepository implements EventsRepository {
  FakeEventsRepository(
    this.movements, {
    Iterable<GroupEvent> events = const [],
    Iterable<EventSection> sections = const [],
  }) {
    for (final e in events) {
      _events[e.id] = e;
    }
    for (final s in sections) {
      _sections[s.id] = s;
    }
  }

  final FakeMovementsRepository movements;
  final Map<String, GroupEvent> _events = {};
  final Map<String, EventSection> _sections = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _nextId = 1;

  /// What every write did, like `create:ev1` or `close:ev1`.
  final List<String> calls = [];

  /// Thrown by the next write.
  Object? writeError;

  /// Makes every watch fail (the error state of the screens).
  Object? watchError;

  GroupEvent? eventOf(String id) => _events[id];

  List<EventSection> sectionsOf(String eventId) => [
    for (final s in _sections.values)
      if (s.eventId == eventId && !s.deleted) s,
  ]..sort((a, b) => a.order.compareTo(b.order));

  /// Emits now and after any change of the events or of the movements (the
  /// payments of a settlement live there).
  Stream<T> _live<T>(String groupId, T Function() read) {
    late StreamController<T> controller;
    final subscriptions = <StreamSubscription<void>>[];
    controller = StreamController<T>(
      onListen: () {
        if (watchError case final error?) {
          controller.addError(error);
          return;
        }
        controller.add(read());
        subscriptions
          ..add(_changes.stream.listen((_) => controller.add(read())))
          ..add(
            movements
                .watchGroup(groupId)
                .skip(1)
                .listen((_) => controller.add(read())),
          );
      },
      onCancel: () async {
        for (final s in subscriptions) {
          await s.cancel();
        }
      },
    );
    return controller.stream;
  }

  @override
  Stream<List<GroupEvent>> watchEvents(String groupId) => _live(
    groupId,
    () => [
      for (final e in _events.values)
        if (e.groupId == groupId && !e.deleted) e,
    ]..sort((a, b) => b.dateFrom.compareTo(a.dateFrom)),
  );

  @override
  Stream<GroupEvent?> watchEvent(String groupId, String eventId) =>
      _live(groupId, () => _events[eventId]);

  @override
  Stream<List<EventSection>> watchSections(String groupId, String eventId) =>
      _live(groupId, () => sectionsOf(eventId));

  @override
  Stream<List<LedgerMovement>> watchEventDebts(
    String groupId,
    String eventId,
  ) => _live(
    groupId,
    () => [
      for (final m in movements.movementsOf(groupId))
        if (m.isDebt && m.eventId == eventId) m,
    ],
  );

  void _throwIfNeeded() {
    final error = writeError;
    if (error != null) {
      writeError = null;
      throw error;
    }
  }

  void _emit() => _changes.add(null);

  @override
  Future<String> create(GroupEvent event, List<EventSection> sections) async {
    _throwIfNeeded();
    final id = 'ev${_nextId++}';
    _events[id] = event.copyWith(id: id, createdAt: DateTime(2026, 11, 28));
    calls.add('create:$id');
    for (final (i, s) in sections.indexed) {
      final sid = 's${_nextId++}';
      _sections[sid] = s.copyWith(
        id: sid,
        eventId: id,
        groupId: event.groupId,
        order: i,
        createdAt: DateTime(2026, 11, 28),
      );
    }
    _emit();
    return id;
  }

  @override
  Future<void> update({
    required GroupEvent before,
    required GroupEvent event,
    required String uid,
  }) async {
    _throwIfNeeded();
    if (before.createdBy != uid || !before.isOpen) {
      throw const MovementNotAllowed();
    }
    _events[event.id] = event;
    calls.add('update:${event.id}');
    _emit();
  }

  @override
  Future<String> addSection(EventSection section) async {
    _throwIfNeeded();
    final event = _events[section.eventId]!;
    if (!event.isOpen || !event.isParticipant(section.createdBy)) {
      throw const MovementNotAllowed();
    }
    final id = 's${_nextId++}';
    _sections[id] = section.copyWith(id: id, createdAt: DateTime(2026, 11, 29));
    calls.add('addSection:$id');
    _emit();
    return id;
  }

  @override
  Future<void> updateSection({
    required EventSection before,
    required EventSection section,
    required String uid,
  }) async {
    _throwIfNeeded();
    final event = _events[section.eventId]!;
    if (!event.isOpen || (before.createdBy != uid && event.createdBy != uid)) {
      throw const MovementNotAllowed();
    }
    _sections[section.id] = section;
    calls.add('updateSection:${section.id}');
    _emit();
  }

  @override
  Future<void> deleteSection({
    required EventSection section,
    required String uid,
  }) async {
    _throwIfNeeded();
    final event = _events[section.eventId]!;
    if (!event.isOpen || (section.createdBy != uid && event.createdBy != uid)) {
      throw const MovementNotAllowed();
    }
    _sections[section.id] = section.copyWith(
      deleted: true,
      deletedAt: DateTime(2026, 11, 29),
    );
    calls.add('deleteSection:${section.id}');
    _emit();
  }

  @override
  Future<void> reorderSections({
    required GroupEvent event,
    required List<EventSection> sections,
    required String uid,
  }) async {
    _throwIfNeeded();
    if (event.createdBy != uid || !event.isOpen) {
      throw const MovementNotAllowed();
    }
    for (final (i, s) in sections.indexed) {
      _sections[s.id] = s.copyWith(order: i);
    }
    calls.add('reorder:${event.id}');
    _emit();
  }

  @override
  Future<void> close({
    required GroupEvent event,
    required EventClosePlan plan,
    required String uid,
  }) async {
    _throwIfNeeded();
    if (event.createdBy != uid || !event.isOpen) {
      throw const MovementNotAllowed();
    }
    calls.add('close:${event.id}');
    for (final debt in plan.toDelete) {
      await movements.delete(movement: debt, uid: uid);
    }
    final settlement = [
      for (final d in plan.kept)
        SettlementTransfer(
          from: d.debtorUid,
          to: d.creditorUid,
          amount: d.amount,
          movementId: d.id,
        ),
    ];
    for (final Debt transfer in plan.toCreate) {
      final id = await movements.registerDebt(
        EventMapper.debtOf(event, transfer, uid),
      );
      settlement.add(
        SettlementTransfer(
          from: transfer.fromUid,
          to: transfer.toUid,
          amount: transfer.amount,
          movementId: id,
        ),
      );
    }
    _events[event.id] = event.copyWith(
      status: EventStatus.closed,
      closedAt: DateTime(2026, 11, 30),
      closedBy: uid,
      settlementVersion: event.settlementVersion + 1,
      settlement: settlement,
    );
    _emit();
  }

  @override
  Future<void> reopen({required GroupEvent event, required String uid}) async {
    _throwIfNeeded();
    if (event.createdBy != uid || !event.isClosed) {
      throw const MovementNotAllowed();
    }
    calls.add('reopen:${event.id}');
    _events[event.id] = event.copyWith(status: EventStatus.open);
    _emit();
  }

  @override
  Future<void> delete({
    required GroupEvent event,
    required List<LedgerMovement> debts,
    required String uid,
  }) async {
    _throwIfNeeded();
    if (event.createdBy != uid) throw const MovementNotAllowed();
    calls.add('delete:${event.id}');
    for (final d in debts) {
      if (d.isActive) await movements.delete(movement: d, uid: uid);
    }
    _events[event.id] = event.copyWith(
      deleted: true,
      deletedAt: DateTime(2026, 11, 30),
    );
    _emit();
  }
}

// --- Data of the captures (sections 2 and 8 of the handoff) ----------------

/// Everybody of "Viaje a Villa de Leyva": the user, Santiago, Juliana,
/// Carlos, Valentina and Nicolás.
const List<String> leyvaPeople = [
  sampleMe,
  'santi',
  'juliana',
  'carlosm',
  'valen',
  'nico',
];

/// The shares of [total] split by parts: [people] with their parts (a
/// number, or a fixed share with `-`), paid by [payers].
List<OutingParticipant> _shares(
  int total,
  List<OutingPayer> payers,
  Map<String, int> parts,
) => OutingSplitter.split(
  total: total,
  payers: payers,
  participants: [
    for (final MapEntry(key: uid, value: units) in parts.entries)
      SplitParticipant(uid: uid, units: units),
  ],
).participants;

EventSection _section(
  String id,
  String eventId,
  String name,
  int order,
  int total,
  List<OutingPayer> payers,
  Map<String, int> parts, {
  required String createdBy,
  DateTime? date,
}) => EventSection(
  id: id,
  eventId: eventId,
  groupId: sampleGroupId,
  name: name,
  total: total,
  date: date ?? DateTime(2026, 11, 28, 12),
  order: order,
  payers: payers,
  participants: _shares(total, payers, parts),
  createdBy: createdBy,
  createdAt: DateTime(2026, 11, 28, 12, order),
);

/// The sections of the example of the handoff (section 8).
List<EventSection> leyvaSections() => [
  _section(
    's-hospedaje',
    'leyva',
    'Hospedaje',
    0,
    600000,
    const [OutingPayer(uid: sampleMe, amount: 600000)],
    {for (final u in leyvaPeople) u: 1},
    createdBy: sampleMe,
  ),
  _section(
    's-gasolina',
    'leyva',
    'Gasolina y peajes',
    1,
    180000,
    const [
      OutingPayer(uid: 'carlosm', amount: 120000),
      OutingPayer(uid: 'santi', amount: 60000),
    ],
    {for (final u in leyvaPeople) u: 1},
    createdBy: 'carlosm',
  ),
  _section(
    's-mercado',
    'leyva',
    'Mercado',
    2,
    240000,
    const [OutingPayer(uid: 'juliana', amount: 240000)],
    {for (final u in leyvaPeople) u: 1},
    createdBy: 'juliana',
  ),
  _section(
    's-cena',
    'leyva',
    'Cena del sábado',
    3,
    330000,
    const [OutingPayer(uid: 'valen', amount: 330000)],
    {
      for (final u in leyvaPeople)
        if (u != 'nico') u: u == 'santi' ? 2 : 1,
    },
    createdBy: 'valen',
    date: DateTime(2026, 11, 29, 21),
  ),
];

/// "Viaje a Villa de Leyva": open, 28 to 30 of November, $ 1.350.000.
GroupEvent leyvaEvent() => GroupEvent(
  id: 'leyva',
  groupId: sampleGroupId,
  name: 'Viaje a Villa de Leyva',
  description: 'Puente festivo en la finca.',
  dateFrom: DateTime(2026, 11, 28),
  dateTo: DateTime(2026, 11, 30),
  participantUids: leyvaPeople,
  createdBy: sampleMe,
  createdAt: DateTime(2026, 11, 27),
);

/// A closed event with its settlement (each entry is `(from, to, amount,
/// paid)`), written by [creator].
({GroupEvent event, List<LedgerMovement> movements}) _closedEvent({
  required String id,
  required String name,
  required DateTime from,
  DateTime? to,
  required String creator,
  required List<String> people,
  required List<(String, String, int, bool)> transfers,
}) {
  final movements = <LedgerMovement>[];
  final settlement = <SettlementTransfer>[];
  for (final (i, (debtor, creditor, amount, paid)) in transfers.indexed) {
    final debtId = '$id-d$i';
    final date = (to ?? from).add(const Duration(days: 1));
    settlement.add(
      SettlementTransfer(
        from: debtor,
        to: creditor,
        amount: amount,
        movementId: debtId,
      ),
    );
    movements.add(
      LedgerMovement(
        id: debtId,
        groupId: sampleGroupId,
        type: LedgerMovementType.debt,
        debtorUid: debtor,
        creditorUid: creditor,
        amount: amount,
        kind: DebtKind.event,
        eventId: id,
        eventName: name,
        concept: 'Evento · $name',
        date: date,
        createdBy: creator,
        createdAt: date,
        seenBy: [creator, debtor],
      ),
    );
    if (paid) {
      movements.add(
        LedgerMovement(
          id: '$id-p$i',
          groupId: sampleGroupId,
          type: LedgerMovementType.payment,
          debtorUid: debtor,
          creditorUid: creditor,
          amount: amount,
          appliedTo: [PaymentApplication(targetId: debtId, amount: amount)],
          account: const AccountSnapshot(
            type: PaymentAccountType.nequi,
            name: 'Nequi',
          ),
          date: date.add(const Duration(days: 1)),
          createdBy: debtor,
          createdAt: date.add(const Duration(days: 1)),
          seenBy: [debtor, creditor],
        ),
      );
    }
  }
  return (
    event: GroupEvent(
      id: id,
      groupId: sampleGroupId,
      name: name,
      dateFrom: from,
      dateTo: to,
      participantUids: people,
      status: EventStatus.closed,
      closedAt: (to ?? from).add(const Duration(days: 1)),
      closedBy: creator,
      settlementVersion: 1,
      settlement: settlement,
      createdBy: creator,
      createdAt: from,
    ),
    movements: movements,
  );
}

({GroupEvent event, List<LedgerMovement> movements}) daniEvent() =>
    _closedEvent(
      id: 'dani',
      name: 'Cumpleaños de Dani',
      from: DateTime(2026, 11, 22),
      creator: 'dani',
      people: const [sampleMe, 'dani', 'nico', 'feli', 'santi', 'juliana'],
      transfers: const [
        ('santi', sampleMe, 41000, false),
        ('nico', sampleMe, 60000, true),
        ('feli', sampleMe, 30000, true),
        ('juliana', 'dani', 50000, true),
        ('santi', 'dani', 30000, true),
        ('feli', 'dani', 35000, true),
        ('carlosm', 'dani', 44000, false),
      ],
    );

({GroupEvent event, List<LedgerMovement> movements}) melgarEvent() =>
    _closedEvent(
      id: 'melgar',
      name: 'Paseo a Melgar',
      from: DateTime(2026, 11, 1),
      to: DateTime(2026, 11, 3),
      creator: 'carlosm',
      people: const [
        sampleMe,
        'carlosm',
        'juliana',
        'nico',
        'valen',
        'santi',
        'laura',
      ],
      transfers: const [
        (sampleMe, 'valen', 64000, false),
        ('santi', 'laura', 66000, false),
        ('juliana', 'carlosm', 100000, true),
        ('nico', 'valen', 56000, true),
        ('santi', 'carlosm', 40000, true),
      ],
    );

/// Two closed events where everybody already paid.
List<({GroupEvent event, List<LedgerMovement> movements})> settledEvents() => [
  _closedEvent(
    id: 'grado',
    name: 'Asado de grado',
    from: DateTime(2026, 10, 12),
    creator: sampleMe,
    people: const [sampleMe, 'santi', 'juliana'],
    transfers: const [
      ('santi', sampleMe, 45000, true),
      ('juliana', sampleMe, 45000, true),
    ],
  ),
  _closedEvent(
    id: 'girardot',
    name: 'Fin de semana en Girardot',
    from: DateTime(2026, 9, 5),
    to: DateTime(2026, 9, 7),
    creator: 'valen',
    people: const [sampleMe, 'valen', 'nico'],
    transfers: const [(sampleMe, 'valen', 80000, true)],
  ),
];

/// All the events of the captures: the open one, two with payments pending
/// and two settled. Their movements are in [sampleEventMovements].
List<GroupEvent> sampleEvents() => [
  leyvaEvent(),
  daniEvent().event,
  melgarEvent().event,
  for (final s in settledEvents()) s.event,
];

/// The sections of [sampleEvents]: four for Villa de Leyva and one (or
/// more) for the others, with the totals of the captures.
List<EventSection> sampleEventSections() => [
  ...leyvaSections(),
  ..._split('dani', 486000, const ['Comida', 'Torta', 'Decoración']),
  ..._split('melgar', 1120000, const [
    'Hospedaje',
    'Gasolina',
    'Mercado',
    'Cena',
    'Paseo',
  ]),
  _fullSection('grado', 'Asado', 90000, ['santi', 'juliana']),
  _fullSection('girardot', 'Hospedaje', 160000, ['nico']),
];

List<EventSection> _split(String eventId, int total, List<String> names) {
  final each = total ~/ names.length;
  final sections = <EventSection>[];
  for (final (i, name) in names.indexed) {
    final amount = i == names.length - 1 ? total - each * i : each;
    sections.add(
      _section(
        's-$eventId-$i',
        eventId,
        name,
        i,
        amount,
        [OutingPayer(uid: sampleMe, amount: amount)],
        {sampleMe: 1, 'santi': 1},
        createdBy: sampleMe,
      ),
    );
  }
  return sections;
}

EventSection _fullSection(
  String eventId,
  String name,
  int total,
  List<String> others,
) => _section(
  's-$eventId',
  eventId,
  name,
  0,
  total,
  [OutingPayer(uid: sampleMe, amount: total)],
  {sampleMe: 1, for (final o in others) o: 1},
  createdBy: sampleMe,
);

/// The debts and payments of the closed events of [sampleEvents].
List<LedgerMovement> sampleEventMovements() => [
  ...daniEvent().movements,
  ...melgarEvent().movements,
  for (final s in settledEvents()) ...s.movements,
];
