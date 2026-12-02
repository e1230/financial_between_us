import 'package:financial_between_us/features/balances/domain/debt.dart';
import 'package:financial_between_us/features/balances/domain/ledger_movement.dart';
import 'package:financial_between_us/features/events/domain/event_close_plan.dart';
import 'package:financial_between_us/features/events/domain/event_ledger.dart';
import 'package:financial_between_us/features/outings/domain/outing_debt_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/events_fakes.dart';
import '../../support/ledger_builders.dart';
import '../../support/movements_fakes.dart';

LedgerMovement _eventDebt(
  String id,
  String from,
  String to,
  int amount, {
  MovementStatus status = MovementStatus.active,
}) => debtOf(
  id,
  from,
  to,
  amount,
  kind: DebtKind.event,
  createdBy: sampleMe,
  status: status,
).copyWith(eventId: 'leyva', eventName: 'Viaje a Villa de Leyva');

void main() {
  final balances = EventLedger.of(leyvaSections()).balance;

  test('the first close creates the minimal settlement', () {
    final plan = EventClosePlan.of(balances);
    expect(plan.toCreate, const [
      Debt(fromUid: 'santi', toUid: sampleMe, amount: 220000),
      Debt(fromUid: 'nico', toUid: sampleMe, amount: 155000),
      Debt(fromUid: 'carlosm', toUid: 'valen', amount: 105000),
      Debt(fromUid: 'nico', toUid: 'juliana', amount: 15000),
    ]);
    expect(plan.toDelete, isEmpty);
    expect(plan.kept, isEmpty);
    expect(plan.transferCount, 4);
  });

  group('closing again after a reopen', () {
    // The first settlement, in the ledger: Santi paid 100.000 of his 220.000,
    // nobody touched Nico's two debts and Carlos rejected his.
    final santi = _eventDebt('d1', 'santi', sampleMe, 220000);
    final nicoMe = _eventDebt('d2', 'nico', sampleMe, 155000);
    final carlos = _eventDebt(
      'd3',
      'carlosm',
      'valen',
      105000,
      status: MovementStatus.rejected,
    );
    final nicoJuliana = _eventDebt('d4', 'nico', 'juliana', 15000);
    final payment = paymentOf(
      'p1',
      'santi',
      sampleMe,
      100000,
      day: 2,
      applied: {'d1': 100000},
    );
    final active = [santi, nicoMe, nicoJuliana, payment];
    final states = outingDebtStates(
      debts: [santi, nicoMe, carlos, nicoJuliana],
      movements: active,
    );
    final plan = EventClosePlan.of(
      balances,
      previous: states,
      movements: active,
    );

    test('a debt with something paid is kept', () {
      expect(plan.kept.map((d) => d.id), ['d1']);
    });

    test('debts nobody paid are deleted', () {
      expect(plan.toDelete.map((d) => d.id), unorderedEquals(['d2', 'd4']));
    });

    test('a rejected debt is worked out again', () {
      expect(
        plan.toCreate,
        contains(
          const Debt(fromUid: 'carlosm', toUid: 'valen', amount: 105000),
        ),
      );
      expect(plan.toDelete.map((d) => d.id), isNot(contains('d3')));
    });

    test('the whole amount of what is kept is discounted', () {
      // Santi's 220.000 are already a debt, so only Nico is left to pay me.
      expect(plan.toCreate, const [
        Debt(fromUid: 'nico', toUid: sampleMe, amount: 155000),
        Debt(fromUid: 'carlosm', toUid: 'valen', amount: 105000),
        Debt(fromUid: 'nico', toUid: 'juliana', amount: 15000),
      ]);
      expect(plan.transferCount, 4);
    });
  });

  test('a debt a payment targets is kept even with nothing paid yet', () {
    final debt = _eventDebt('d1', 'santi', sampleMe, 220000);
    final targeting = paymentOf(
      'p1',
      'santi',
      sampleMe,
      0 + 1,
      applied: {'d1': 1},
      status: MovementStatus.active,
    );
    final states = outingDebtStates(
      debts: [debt],
      movements: [debt, targeting],
    );
    final plan = EventClosePlan.of(
      balances,
      previous: states,
      movements: [debt, targeting],
    );
    expect(plan.kept.map((d) => d.id), ['d1']);
  });

  test('when the sections change, an untouched settlement is replaced', () {
    final debt = _eventDebt('d1', 'santi', sampleMe, 220000);
    final states = outingDebtStates(debts: [debt], movements: [debt]);
    // A smaller event: only Santi owes 50.000 to me.
    final plan = EventClosePlan.of(
      {sampleMe: 50000, 'santi': -50000},
      previous: states,
      movements: [debt],
    );
    expect(plan.toDelete.map((d) => d.id), ['d1']);
    expect(plan.toCreate, const [
      Debt(fromUid: 'santi', toUid: sampleMe, amount: 50000),
    ]);
  });

  test(
    'a kept debt bigger than what is now owed makes a debt the other way',
    () {
      final debt = _eventDebt('d1', 'santi', sampleMe, 220000);
      final pay = paymentOf(
        'p1',
        'santi',
        sampleMe,
        220000,
        applied: {'d1': 220000},
      );
      final states = outingDebtStates(debts: [debt], movements: [debt, pay]);
      // Now Santi only owes 100.000: I owe him 120.000 back.
      final plan = EventClosePlan.of(
        {sampleMe: 100000, 'santi': -100000},
        previous: states,
        movements: [debt, pay],
      );
      expect(plan.kept.map((d) => d.id), ['d1']);
      expect(plan.toCreate, const [
        Debt(fromUid: sampleMe, toUid: 'santi', amount: 120000),
      ]);
    },
  );
}
