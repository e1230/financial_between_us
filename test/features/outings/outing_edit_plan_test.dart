import 'package:financial_between_us/features/balances/domain/ledger_movement.dart';
import 'package:financial_between_us/features/outings/domain/outing_debt_state.dart';
import 'package:financial_between_us/features/outings/domain/outing_edit_plan.dart';
import 'package:financial_between_us/features/outings/domain/outing_splitter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/ledger_builders.dart';

LedgerMovement _debt(String id, String from, int amount) => debtOf(
  id,
  from,
  'me',
  amount,
  day: 22,
  kind: DebtKind.outing,
  outingId: 'e1',
  createdBy: 'me',
);

OutingDebt _target(String from, int amount) =>
    OutingDebt(debtorUid: from, creditorUid: 'me', amount: amount);

Map<String, OutingDebtState> _states(List<LedgerMovement> movements) =>
    outingDebtStates(
      debts: movements.where((m) => m.isDebt),
      movements: movements,
    );

void main() {
  group('OutingEditPlan', () {
    test('nothing changes when the debts are the same', () {
      final plan = OutingEditPlan.of(
        states: _states([_debt('d1', 'santi', 30000)]),
        target: [_target('santi', 30000)],
        author: 'me',
      );
      expect(plan.isEmpty, isTrue);
    });

    test('without payments the old debt is deleted and a new one written', () {
      final old = _debt('d1', 'santi', 30000);
      final plan = OutingEditPlan.of(
        states: _states([old]),
        target: [_target('santi', 25000), _target('juli', 25000)],
        author: 'me',
      );
      expect(plan.toDelete, [old]);
      expect(plan.toCreate, [_target('santi', 25000), _target('juli', 25000)]);
    });

    test('someone taken out of the outing loses their debt', () {
      final old = _debt('d1', 'santi', 30000);
      final plan = OutingEditPlan.of(
        states: _states([old]),
        target: const [],
        author: 'me',
      );
      expect(plan.toDelete, [old]);
      expect(plan.toCreate, isEmpty);
    });

    test('with payments and a higher amount only the difference is added', () {
      final movements = [
        _debt('d1', 'santi', 30000),
        paymentOf('p1', 'santi', 'me', 10000, day: 23, applied: {'d1': 10000}),
      ];
      final plan = OutingEditPlan.of(
        states: _states(movements),
        target: [_target('santi', 35000)],
        author: 'me',
      );
      expect(plan.toDelete, isEmpty);
      expect(plan.toCreate, [_target('santi', 5000)]);
    });

    test('with payments and a lower amount a debt goes the other way', () {
      final movements = [
        _debt('d1', 'santi', 30000),
        paymentOf('p1', 'santi', 'me', 30000, day: 23, applied: {'d1': 30000}),
      ];
      final plan = OutingEditPlan.of(
        states: _states(movements),
        target: [_target('santi', 20000)],
        author: 'me',
      );
      expect(plan.toDelete, isEmpty);
      expect(plan.toCreate, const [
        OutingDebt(debtorUid: 'me', creditorUid: 'santi', amount: 10000),
      ]);
    });

    test('debts linked by hand by someone else stay as they are', () {
      final theirs = _debt('d1', 'santi', 30000).copyWith(createdBy: 'santi');
      final plan = OutingEditPlan.of(
        states: _states([theirs]),
        target: const [],
        author: 'me',
      );
      expect(plan.isEmpty, isTrue);
    });
  });
}
