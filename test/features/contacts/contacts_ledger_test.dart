import 'package:financial_between_us/features/balances/domain/balances_overview.dart';
import 'package:financial_between_us/features/balances/domain/ledger_movement.dart';
import 'package:financial_between_us/features/balances/domain/pair_ledger.dart';
import 'package:financial_between_us/features/contacts/domain/contact_party.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/contacts_fakes.dart';

/// The private ledger with the contacts reuses the group balances code.
void main() {
  const me = 'me';
  final carlos = ContactParty.idOf('carlos');
  final laura = ContactParty.idOf('laura');

  LedgerMovement debt(String id, String debtor, String creditor, int amount) =>
      contactMovement(
        id: id,
        type: LedgerMovementType.debt,
        debtor: debtor,
        creditor: creditor,
        amount: amount,
        me: me,
        concept: 'Préstamo',
        date: DateTime(2026, 11, int.parse(id.substring(1))),
      );

  test('a partial payment leaves the rest pending', () {
    final movements = [
      debt('d1', carlos, me, 50000),
      contactMovement(
        id: 'p2',
        type: LedgerMovementType.payment,
        debtor: carlos,
        creditor: me,
        amount: 20000,
        me: me,
        appliedTo: const [PaymentApplication(targetId: 'd1', amount: 20000)],
        date: DateTime(2026, 11, 2),
      ),
    ];
    final ledger = PairLedger.compute(
      me: me,
      other: carlos,
      movements: movements,
    );
    expect(ledger.balance, 30000);
    expect(ledger.pendings.single.remaining, 30000);
    expect(ledger.pendings.single.isPartiallyPaid, isTrue);
  });

  test('what each side owes cancels out ("compensada")', () {
    final ledger = PairLedger.compute(
      me: me,
      other: carlos,
      movements: [debt('d1', carlos, me, 50000), debt('d2', me, carlos, 20000)],
    );
    expect(ledger.balance, 30000);
    expect(ledger.pendings.single.offset, 20000);
  });

  test('the overview lists every contact, even with nothing pending', () {
    final overview = BalancesOverview.compute(
      me: me,
      groups: [
        GroupLedgerInput(
          groupId: ContactLedger.id,
          memberUids: [carlos, laura],
          movements: [debt('d1', carlos, me, 50000)],
        ),
      ],
    );
    expect([for (final p in overview.owedToMe) p.uid], [carlos]);
    expect(overview.iOwe, isEmpty);
    expect([for (final p in overview.settled) p.uid], [laura]);
    expect(overview.net, 50000);
  });

  test('a deleted contact with nothing pending drops out', () {
    final overview = BalancesOverview.compute(
      me: me,
      groups: [
        GroupLedgerInput(
          groupId: ContactLedger.id,
          memberUids: [laura],
          movements: [
            debt(
              'd1',
              carlos,
              me,
              50000,
            ).copyWith(status: MovementStatus.deleted),
          ],
        ),
      ],
    );
    expect([for (final p in overview.settled) p.uid], [laura]);
  });
}
