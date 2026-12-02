import '../../balances/domain/ledger_movement.dart';
import '../../balances/domain/pair_ledger.dart';

/// How a debt of an outing stands in the ledger.
final class OutingDebtState {
  const OutingDebtState({
    required this.debt,
    required this.remaining,
    required this.offset,
    this.lastPayment,
  });

  final LedgerMovement debt;

  /// Whole pesos still owed.
  final int remaining;

  /// Whole pesos cancelled against an opposite debt ("compensada").
  final int offset;

  /// The payment that last settled (part of) it, when one did.
  final LedgerMovement? lastPayment;

  /// Whole pesos paid with payments.
  int get paid {
    final value = debt.amount - remaining - offset;
    return value < 0 ? 0 : value;
  }

  bool get isSettled => remaining == 0;
}

/// The state of each active debt in [debts] (by id), computed with
/// [PairLedger] from the active [movements] of their group, so a debt of an
/// outing counts as settled exactly when Saldos says so (paid or offset).
// DECISIÓN: a debt fully cancelled against an opposite one ("compensada")
// counts as settled; the ledger does not say how much of it was paid before
// the offset, so all of it counts as offset unless a payment targeted it.
Map<String, OutingDebtState> outingDebtStates({
  required Iterable<LedgerMovement> debts,
  required Iterable<LedgerMovement> movements,
}) {
  final active = [
    for (final d in debts)
      if (d.isActive && d.isDebt) d,
  ];
  final all = movements.toList();
  final ledgers = <String, PairLedger>{};
  final states = <String, OutingDebtState>{};
  for (final debt in active) {
    final ledger = ledgers.putIfAbsent(
      debt.pairKey,
      () => PairLedger.compute(
        me: debt.debtorUid,
        other: debt.creditorUid,
        movements: all,
      ),
    );
    final pending = ledger.pendings.where((p) => p.id == debt.id).firstOrNull;
    final payment = _lastPaymentFor(debt, all);
    final int remaining;
    final int offset;
    if (pending != null) {
      remaining = pending.remaining;
      offset = pending.offset;
    } else if (ledger.offsetIds.contains(debt.id)) {
      remaining = 0;
      final targeted = _targetedAmount(debt, all);
      offset = (debt.amount - targeted).clamp(0, debt.amount);
    } else {
      remaining = 0;
      offset = 0;
    }
    final paid = debt.amount - remaining - offset;
    states[debt.id] = OutingDebtState(
      debt: debt,
      remaining: remaining,
      offset: offset,
      lastPayment: paid > 0 ? payment : null,
    );
  }
  return states;
}

/// Whole pesos of active payments whose `appliedTo` names [debt].
int _targetedAmount(LedgerMovement debt, List<LedgerMovement> movements) {
  var sum = 0;
  for (final m in movements) {
    if (!m.isActive || !m.isPayment) continue;
    for (final a in m.appliedTo) {
      if (a.targetId == debt.id) sum += a.amount;
    }
  }
  return sum;
}

/// The newest active payment that names [debt] in its `appliedTo`, or else
/// the newest one from its debtor to its creditor on or after its date (a
/// payment's leftover settles the oldest pending items too).
LedgerMovement? _lastPaymentFor(
  LedgerMovement debt,
  List<LedgerMovement> movements,
) {
  final payments = [
    for (final m in movements)
      if (m.isActive &&
          m.isPayment &&
          m.debtorUid == debt.debtorUid &&
          m.creditorUid == debt.creditorUid)
        m,
  ]..sort((a, b) => compareChronologically(b, a));
  return payments
          .where((p) => p.appliedTo.any((a) => a.targetId == debt.id))
          .firstOrNull ??
      payments.where((p) => !p.date.isBefore(debt.date)).firstOrNull;
}

/// Whether some active payment of [movements] targets one of [debtIds].
bool anyPaymentTargets(
  Iterable<String> debtIds,
  Iterable<LedgerMovement> movements,
) {
  final ids = debtIds.toSet();
  return movements.any(
    (m) =>
        m.isActive &&
        m.isPayment &&
        m.appliedTo.any((a) => ids.contains(a.targetId)),
  );
}
