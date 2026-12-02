import 'package:financial_between_us/features/balances/domain/debt.dart';
import 'package:financial_between_us/features/events/domain/event_ledger.dart';
import 'package:financial_between_us/features/events/domain/group_event.dart';
import 'package:financial_between_us/features/outings/domain/group_outing.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/events_fakes.dart';
import '../../support/movements_fakes.dart';

EventSection _section({
  required int total,
  required List<OutingPayer> payers,
  required List<OutingParticipant> participants,
}) => EventSection(
  id: 's',
  eventId: 'e',
  groupId: sampleGroupId,
  name: 'Sección',
  total: total,
  date: DateTime(2026, 11, 28),
  payers: payers,
  participants: participants,
  createdBy: sampleMe,
);

void main() {
  group('the example of the handoff (Villa de Leyva)', () {
    final ledger = EventLedger.of(leyvaSections());

    test('the sections add up to 1.350.000 pesos', () {
      expect(ledger.total, 1350000);
    });

    test('what each person spent and put', () {
      expect(ledger.spent, {
        sampleMe: 225000,
        'santi': 280000,
        'juliana': 225000,
        'carlosm': 225000,
        'valen': 225000,
        'nico': 170000,
      });
      expect(ledger.paid, {
        sampleMe: 600000,
        'carlosm': 120000,
        'santi': 60000,
        'juliana': 240000,
        'valen': 330000,
      });
    });

    test('balances: +375.000 +105.000 +15.000 −105.000 −170.000 −220.000', () {
      expect(ledger.balance, {
        sampleMe: 375000,
        'valen': 105000,
        'juliana': 15000,
        'carlosm': -105000,
        'nico': -170000,
        'santi': -220000,
      });
      expect(ledger.balance.values.fold(0, (a, b) => a + b), 0);
    });

    test('24 debts without crossing them', () {
      expect(ledger.naivePairs, 24);
    });

    test('4 payments in the minimal settlement, 495.000 pesos in all', () {
      expect(ledger.transfers, const [
        Debt(fromUid: 'santi', toUid: sampleMe, amount: 220000),
        Debt(fromUid: 'nico', toUid: sampleMe, amount: 155000),
        Debt(fromUid: 'carlosm', toUid: 'valen', amount: 105000),
        Debt(fromUid: 'nico', toUid: 'juliana', amount: 15000),
      ]);
      expect(ledger.transfers.fold(0, (sum, t) => sum + t.amount), 495000);
    });

    test('the accessors answer zero for a stranger', () {
      expect(ledger.spentBy('x'), 0);
      expect(ledger.paidBy('x'), 0);
      expect(ledger.balanceOf('x'), 0);
    });
  });

  group('guests (people without an account)', () {
    // 90.000 paid by Ana 60.000 and Beto 30.000; Ana, Beto and a guest take a
    // share of 30.000 each.
    final section = _section(
      total: 90000,
      payers: const [
        OutingPayer(uid: 'ana', amount: 60000),
        OutingPayer(uid: 'beto', amount: 30000),
      ],
      participants: const [
        OutingParticipant(uid: 'ana', share: 30000),
        OutingParticipant(uid: 'beto', share: 30000),
        OutingParticipant(
          uid: 'contact:c1',
          share: 30000,
          name: 'Tía Marta',
          colorValue: 0xFFFF7A7A,
        ),
      ],
    );
    final ledger = EventLedger.of([section]);

    test('the payers cover their share in proportion to what they put', () {
      // Ana covers 20.000 and Beto 10.000 of the guest's 30.000.
      expect(ledger.spentBy('ana'), 50000);
      expect(ledger.spentBy('beto'), 40000);
      expect(ledger.spent.containsKey('contact:c1'), isFalse);
      expect(ledger.balance, {'ana': 10000, 'beto': -10000});
    });

    test('everything still adds up to zero', () {
      expect(ledger.balance.values.fold(0, (a, b) => a + b), 0);
      expect(ledger.total, 90000);
    });

    test('a guest creates no debts of their own', () {
      expect(ledger.naivePairs, 2);
    });

    test('a share that does not divide evenly keeps adding up', () {
      final odd = _section(
        total: 100,
        payers: const [
          OutingPayer(uid: 'ana', amount: 50),
          OutingPayer(uid: 'beto', amount: 30),
          OutingPayer(uid: 'caro', amount: 20),
        ],
        participants: const [
          OutingParticipant(uid: 'ana', share: 33),
          OutingParticipant(uid: 'beto', share: 33),
          OutingParticipant(uid: 'contact:c1', share: 34, name: 'X'),
        ],
      );
      final result = EventLedger.of([odd]);
      expect(result.spent.values.fold(0, (a, b) => a + b), 100);
      expect(result.balance.values.fold(0, (a, b) => a + b), 0);
    });
  });

  group('deleted sections do not count', () {
    test('only the live ones add up', () {
      final live = leyvaSections();
      final deleted = live.first.copyWith(deleted: true);
      final ledger = EventLedger.of([deleted, ...live.skip(1)]);
      expect(ledger.total, 750000);
      expect(ledger.balance.values.fold(0, (a, b) => a + b), 0);
    });

    test('an event without sections is even', () {
      final ledger = EventLedger.of(const []);
      expect(ledger.total, 0);
      expect(ledger.naivePairs, 0);
      expect(ledger.transfers, isEmpty);
    });
  });
}
