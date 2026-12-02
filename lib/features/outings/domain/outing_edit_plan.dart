import '../../balances/domain/ledger_movement.dart';
import 'outing_debt_state.dart';
import 'outing_splitter.dart';

/// What editing an outing does to its debts. Movements are never edited in
/// place, so the audit log keeps every version.
final class OutingEditPlan {
  const OutingEditPlan({required this.toDelete, required this.toCreate});

  /// Active debts to mark as deleted.
  final List<LedgerMovement> toDelete;

  /// New debts to write.
  final List<OutingDebt> toCreate;

  bool get isEmpty => toDelete.isEmpty && toCreate.isEmpty;

  /// Compares the active debts of the outing ([states], by id) with the
  /// debts of the new split ([target]), pair of people by pair of people:
  ///
  /// - Nothing paid between them in the outing: the old debts are deleted
  ///   and the new ones written (nothing changes when they are the same).
  /// - Something paid: the old debts stay and only the difference is
  ///   written, as an extra debt when the new amount is higher or as a debt
  ///   the other way when it is lower.
  // DECISIÓN: when the new amount of a pair with payments is lower, the
  // difference becomes a debt the other way; Saldos offsets it against what
  // is pending, and whatever was paid on top shows up as "Saldo a favor".
  // A rejected debt is no longer active, so editing writes it again. Debts
  // linked to the outing by hand from "Registrar deuda" (written by someone
  // else than [author]) are not the outing's own: they stay as they are.
  factory OutingEditPlan.of({
    required Map<String, OutingDebtState> states,
    required List<OutingDebt> target,
    required String author,
  }) {
    final oldByPair = <String, List<OutingDebtState>>{};
    for (final s in states.values) {
      if (!s.debt.isActive || s.debt.createdBy != author) continue;
      oldByPair.putIfAbsent(s.debt.pairKey, () => []).add(s);
    }
    final newByPair = <String, List<OutingDebt>>{};
    for (final d in target) {
      newByPair
          .putIfAbsent(pairKeyOf(d.debtorUid, d.creditorUid), () => [])
          .add(d);
    }

    final toDelete = <LedgerMovement>[];
    final toCreate = <OutingDebt>[];
    for (final key in {...oldByPair.keys, ...newByPair.keys}) {
      final olds = oldByPair[key] ?? const [];
      final news = newByPair[key] ?? const [];
      if (_same(olds, news)) continue;
      final anyPaid = olds.any((s) => s.paid > 0);
      if (!anyPaid) {
        toDelete.addAll([for (final s in olds) s.debt]);
        toCreate.addAll(news);
        continue;
      }
      // Net of the pair, seen from the debtor of the first old debt.
      final a = olds.first.debt.debtorUid;
      final b = olds.first.debt.creditorUid;
      int net(String debtor, int amount) => debtor == a ? amount : -amount;
      final oldNet = olds.fold(
        0,
        (sum, s) => sum + net(s.debt.debtorUid, s.debt.amount),
      );
      final newNet = news.fold(0, (sum, d) => sum + net(d.debtorUid, d.amount));
      final delta = newNet - oldNet;
      if (delta > 0) {
        toCreate.add(OutingDebt(debtorUid: a, creditorUid: b, amount: delta));
      } else if (delta < 0) {
        toCreate.add(OutingDebt(debtorUid: b, creditorUid: a, amount: -delta));
      }
    }
    return OutingEditPlan(toDelete: toDelete, toCreate: toCreate);
  }

  /// The same debts (direction and amount), in any order.
  static bool _same(List<OutingDebtState> olds, List<OutingDebt> news) {
    if (olds.length != news.length) return false;
    final left = [
      for (final s in olds)
        OutingDebt(
          debtorUid: s.debt.debtorUid,
          creditorUid: s.debt.creditorUid,
          amount: s.debt.amount,
        ),
    ];
    for (final d in news) {
      if (!left.remove(d)) return false;
    }
    return left.isEmpty;
  }
}
