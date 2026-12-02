import '../../balances/domain/debt.dart';
import '../../balances/domain/debt_simplification.dart';
import '../../balances/domain/ledger_movement.dart';
import '../../outings/domain/outing_debt_state.dart';

/// What closing an event does to the payments in Saldos. Movements are never
/// edited in place, so the audit log keeps every version.
///
/// The first time, every payment of the minimal settlement is created. Closing
/// again after a reopen keeps what somebody already paid, deletes what nobody
/// touched and creates only what is missing.
final class EventClosePlan {
  const EventClosePlan({
    required this.toDelete,
    required this.toCreate,
    required this.kept,
  });

  /// Active payments of the previous settlement that nobody paid: to mark as
  /// deleted.
  final List<LedgerMovement> toDelete;

  /// New payments to write (who owes whom).
  final List<Debt> toCreate;

  /// Payments of the previous settlement that stay because something was
  /// paid on them.
  final List<LedgerMovement> kept;

  /// How many payments the settlement in force has once it is applied.
  int get transferCount => kept.length + toCreate.length;

  /// Plans closing an event whose people end up with [balances] (uid → whole
  /// pesos, positive when owed to them; see `EventLedger`).
  ///
  /// [previous] are the active debts of the previous settlement with their
  /// state (see `outingDebtStates`) and [movements] the active movements of
  /// the group.
  ///
  /// - A debt with something paid or targeted by a payment is kept and its
  ///   whole amount is discounted from the balances (it already covers that
  ///   part of what its debtor owes).
  /// - The others are deleted.
  /// - The minimal settlement (`simplifyDebts`) of what is left is created.
  ///
  /// A rejected debt is no longer active, so it is not in [previous] and its
  /// amount is worked out again.
  // DECISIÓN: the whole amount of a kept debt is discounted, not only what
  // was paid: the debt stays in Saldos with its pending part, so creating
  // the pending part again would charge it twice.
  factory EventClosePlan.of(
    Map<String, int> balances, {
    Map<String, OutingDebtState> previous = const {},
    Iterable<LedgerMovement> movements = const [],
  }) {
    final all = movements.toList();
    final toDelete = <LedgerMovement>[];
    final kept = <LedgerMovement>[];
    final left = {...balances};
    for (final state in previous.values) {
      final debt = state.debt;
      if (!debt.isActive) continue;
      final touched = state.paid > 0 || anyPaymentTargets([debt.id], all);
      if (!touched) {
        toDelete.add(debt);
        continue;
      }
      kept.add(debt);
      left[debt.debtorUid] = (left[debt.debtorUid] ?? 0) + debt.amount;
      left[debt.creditorUid] = (left[debt.creditorUid] ?? 0) - debt.amount;
    }
    return EventClosePlan(
      toDelete: toDelete,
      toCreate: simplifyDebts(left),
      kept: kept,
    );
  }
}
