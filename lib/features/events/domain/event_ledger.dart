import '../../balances/domain/debt.dart';
import '../../balances/domain/debt_simplification.dart';
import '../../outings/domain/outing_splitter.dart';
import 'group_event.dart';

/// What each person spent and put in an event, and who pays whom in the
/// fewest payments. Pure: computed from the sections, never stored.
final class EventLedger {
  const EventLedger._({
    required this.spent,
    required this.paid,
    required this.balance,
    required this.total,
    required this.naivePairs,
  });

  /// Adds up [sections] (the ones that are not deleted).
  ///
  /// - `spent[u]`: the sum of the shares of `u`. The share of a guest (a
  ///   person without an account) is spread among the payers of its section
  ///   in proportion to what each put, with the largest remainder method:
  ///   the payers cover it.
  /// - `paid[u]`: what `u` put as a payer.
  /// - `balance[u] = paid − spent`: positive when they are owed.
  factory EventLedger.of(Iterable<EventSection> sections) {
    final spent = <String, int>{};
    final paid = <String, int>{};
    var total = 0;
    var naivePairs = 0;
    for (final section in sections) {
      if (section.deleted) continue;
      total += section.total;
      for (final payer in section.payers) {
        paid[payer.uid] = (paid[payer.uid] ?? 0) + payer.amount;
      }
      for (final p in section.participants) {
        if (p.share <= 0) continue;
        if (p.isGuest) {
          if (section.payers.isEmpty || section.total <= 0) continue;
          final parts = OutingSplitter.proportional(
            p.share,
            section.payers,
            section.total,
          );
          for (var i = 0; i < section.payers.length; i++) {
            final uid = section.payers[i].uid;
            spent[uid] = (spent[uid] ?? 0) + parts[i];
          }
        } else {
          spent[p.uid] = (spent[p.uid] ?? 0) + p.share;
        }
      }
      naivePairs += OutingSplitter.debtsOf(
        total: section.total,
        payers: section.payers,
        participants: section.participants,
      ).length;
    }
    final balance = {
      for (final uid in {...spent.keys, ...paid.keys})
        uid: (paid[uid] ?? 0) - (spent[uid] ?? 0),
    };
    assert(
      balance.values.fold(0, (sum, v) => sum + v) == 0,
      'The balances of an event must add up to zero',
    );
    return EventLedger._(
      spent: spent,
      paid: paid,
      balance: balance,
      total: total,
      naivePairs: naivePairs,
    );
  }

  /// Whole pesos each person's shares add up to.
  final Map<String, int> spent;

  /// Whole pesos each person put to pay the bills.
  final Map<String, int> paid;

  /// `paid − spent` of everybody who spent or put something.
  final Map<String, int> balance;

  /// Whole pesos of all the sections.
  final int total;

  /// How many debts there would be without crossing them: for each section,
  /// everyone who took part owes each payer ("N pagos en lugar de M").
  final int naivePairs;

  int spentBy(String uid) => spent[uid] ?? 0;
  int paidBy(String uid) => paid[uid] ?? 0;
  int balanceOf(String uid) => balance[uid] ?? 0;

  /// The fewest payments that settle the balances (see [simplifyDebts]).
  /// Ties are broken by uid, so every device gets the same payments.
  List<Debt> get transfers => simplifyDebts(balance);
}
