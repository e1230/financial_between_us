import 'package:financial_between_us/features/balances/domain/ledger_movement.dart';
import 'package:financial_between_us/features/events/domain/event_progress.dart';
import 'package:financial_between_us/features/events/domain/group_event.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/ledger_builders.dart';

const _me = 'me';

GroupEvent _event({
  String payer = _me,
  List<String> people = const [_me, 'santi', 'juli'],
  int share = 41000,
}) => GroupEvent(
  id: 'e1',
  groupId: 'g1',
  name: 'Andrés Carne de Res',
  total: share * people.length,
  date: DateTime(2026, 11, 22),
  createdBy: payer,
  payers: [EventPayer(uid: payer, amount: share * people.length)],
  participants: [
    for (final uid in people) EventParticipant(uid: uid, share: share),
  ],
);

LedgerMovement _share(
  String id,
  String from, {
  String to = _me,
  int day = 22,
}) => debtOf(
  id,
  from,
  to,
  41000,
  day: day,
  kind: DebtKind.event,
  eventId: 'e1',
  eventName: 'Andrés Carne de Res',
  createdBy: to,
);

void main() {
  group('EventProgress', () {
    test('open while someone still owes: you are owed', () {
      final movements = [
        _share('d-santi', 'santi'),
        _share('d-juli', 'juli'),
        paymentOf(
          'p1',
          'juli',
          _me,
          41000,
          day: 23,
          applied: {'d-juli': 41000},
        ),
      ];
      final progress = EventProgress.of(
        event: _event(),
        movements: movements,
        me: _me,
      );
      expect(progress.isOpen, isTrue);
      expect(progress.owed, 82000);
      expect(progress.collected, 41000);
      expect(progress.fraction, 0.5);
      expect(progress.standing.kind, EventStandingKind.owedToYou);
      expect(progress.standing.amount, 41000);
      expect(progress.pendingUids, ['santi']);
      expect(progress.paid.single.uid, 'juli');
      expect(progress.paid.single.lastPayment?.id, 'p1');
      expect(progress.debtorCount, 2);
      expect(progress.settledCount, 1);
      expect(progress.canDelete, isFalse);
    });

    test('closes when everybody paid, with the date of the last payment', () {
      final movements = [
        _share('d-santi', 'santi'),
        _share('d-juli', 'juli'),
        paymentOf(
          'p1',
          'juli',
          _me,
          41000,
          day: 23,
          applied: {'d-juli': 41000},
        ),
        paymentOf(
          'p2',
          'santi',
          _me,
          41000,
          day: 25,
          applied: {'d-santi': 41000},
        ),
      ];
      final progress = EventProgress.of(
        event: _event(),
        movements: movements,
        me: _me,
      );
      expect(progress.isOpen, isFalse);
      expect(progress.closedAt, DateTime(2026, 11, 25));
      expect(progress.standing.kind, EventStandingKind.closed);
      expect(progress.pending, isEmpty);
    });

    test('a partial payment keeps the rest pending', () {
      final progress = EventProgress.of(
        event: _event(),
        movements: [
          _share('d-santi', 'santi'),
          _share('d-juli', 'juli'),
          paymentOf(
            'p1',
            'santi',
            _me,
            10000,
            day: 23,
            applied: {'d-santi': 10000},
          ),
        ],
        me: _me,
      );
      final santi = progress.pending.firstWhere((r) => r.uid == 'santi');
      expect(santi.remaining, 31000);
      expect(santi.owesTo, {_me: 31000});
      expect(progress.collected, 10000);
    });

    test('a debt offset against an opposite one counts as settled', () {
      final progress = EventProgress.of(
        event: _event(people: const [_me, 'santi']),
        movements: [
          _share('d-santi', 'santi'),
          debtOf('taxi', _me, 'santi', 41000, day: 10),
        ],
        me: _me,
      );
      expect(progress.isOpen, isFalse);
      expect(progress.paid.single.offset, isTrue);
      expect(progress.canDelete, isTrue);
    });

    test('a rejected payment opens the event again', () {
      final rejected = paymentOf(
        'p1',
        'santi',
        _me,
        41000,
        day: 23,
        applied: {'d-santi': 41000},
        status: MovementStatus.rejected,
      );
      final progress = EventProgress.of(
        event: _event(people: const [_me, 'santi']),
        movements: [
          _share('d-santi', 'santi'),
          // Saldos only listens to active movements.
          if (rejected.isActive) rejected,
        ],
        me: _me,
      );
      expect(progress.isOpen, isTrue);
      expect(progress.pendingUids, ['santi']);
    });

    test('someone who rejected their part shows as pending, not counted', () {
      final rejectedDebt = _share(
        'd-juli',
        'juli',
      ).copyWith(status: MovementStatus.rejected);
      final santi = _share('d-santi', 'santi');
      final progress = EventProgress.of(
        event: _event(),
        movements: [santi],
        me: _me,
        allDebts: [santi, rejectedDebt],
      );
      expect(progress.owed, 41000);
      final juli = progress.pending.firstWhere((r) => r.uid == 'juli');
      expect(juli.rejected, isTrue);
      expect(progress.pendingUids, ['santi']);
    });

    test('when someone else paid, you owe them', () {
      final event = _event(
        payer: 'carlos',
        people: const [_me, 'carlos', 'vale'],
      );
      final progress = EventProgress.of(
        event: event,
        movements: [
          _share('d-me', _me, to: 'carlos'),
          _share('d-vale', 'vale', to: 'carlos'),
        ],
        me: _me,
      );
      expect(progress.standing.kind, EventStandingKind.youOwe);
      expect(progress.standing.amount, 41000);
      // Your row first.
      expect(progress.pending.first.uid, _me);
      // Carlos paid the bill.
      expect(progress.paid.single.paidTheBill, isTrue);
      expect(progress.pendingDebtIds(debtorUid: _me), ['d-me']);
      expect(progress.rejectableDebtOf(_me)?.id, 'd-me');
      expect(progress.canDelete, isTrue);
    });

    test('your part paid while the event is still open', () {
      final event = _event(
        payer: 'carlos',
        people: const [_me, 'carlos', 'vale'],
      );
      final progress = EventProgress.of(
        event: event,
        movements: [
          _share('d-me', _me, to: 'carlos'),
          _share('d-vale', 'vale', to: 'carlos'),
          paymentOf(
            'p1',
            _me,
            'carlos',
            41000,
            day: 23,
            applied: {'d-me': 41000},
          ),
        ],
        me: _me,
      );
      expect(progress.standing.kind, EventStandingKind.sharePaid);
    });

    test('someone outside the event did not take part', () {
      final progress = EventProgress.of(
        event: _event(),
        movements: [_share('d-santi', 'santi'), _share('d-juli', 'juli')],
        me: 'nico',
      );
      expect(progress.standing.kind, EventStandingKind.notParticipant);
    });

    test('only the payer took part: closed with nothing owed', () {
      final progress = EventProgress.of(
        event: _event(people: const [_me]),
        movements: const [],
        me: _me,
      );
      expect(progress.isOpen, isFalse);
      expect(progress.fraction, 1);
    });
  });
}
