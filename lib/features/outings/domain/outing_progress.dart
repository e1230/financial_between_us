import '../../balances/domain/ledger_movement.dart';
import 'outing_debt_state.dart';
import 'group_outing.dart';

/// Where the signed-in user stands in an outing (the chip of the card).
enum OutingStandingKind {
  /// "Te deben $ X".
  owedToYou,

  /// "Debes $ X".
  youOwe,

  /// "Tu parte pagada": nothing pending for the user, but the outing is
  /// still open.
  sharePaid,

  /// "No participaste".
  notParticipant,

  /// "Cerrada": everybody paid.
  closed,
}

final class OutingStanding {
  const OutingStanding(this.kind, [this.amount = 0]);

  final OutingStandingKind kind;

  /// Whole pesos for [OutingStandingKind.owedToYou] and
  /// [OutingStandingKind.youOwe].
  final int amount;
}

/// A person of the detail: someone who still owes (or rejected their part)
/// or someone who already paid.
final class OutingPersonRow {
  const OutingPersonRow({
    required this.uid,
    required this.share,
    this.units = 1,
    required this.remaining,
    required this.owesTo,
    this.rejected = false,
    this.paidTheBill = false,
    this.lastPayment,
    this.offset = false,
  });

  final String uid;

  /// Their share of the bill, or `null` when they did not take part.
  final int? share;

  /// Parts of the bill that are theirs (1 when they did not take part).
  final int units;

  /// Whole pesos they still owe in this outing.
  final int remaining;

  /// What they still owe each creditor, in the order of the payers.
  final Map<String, int> owesTo;

  /// They rejected their part and have no active debt in the outing.
  final bool rejected;

  /// They paid (part of) the bill.
  final bool paidTheBill;

  /// The payment that last settled their part.
  final LedgerMovement? lastPayment;

  /// Their part was cancelled against something owed back ("compensada").
  final bool offset;
}

/// Everything the list and the detail show about an outing, computed from
/// its debts and the active movements of its group (never stored).
///
/// - **Open** while some active debt of the outing has something pending.
/// - **Closed** when every active debt is settled (paid or offset), or
///   when there are none (only the payer took part). A rejected payment
///   brings the debt back, so the outing opens again by itself.
final class OutingProgress {
  const OutingProgress._({
    required this.outing,
    required this.owed,
    required this.collected,
    required this.closedAt,
    required this.standing,
    required this.pending,
    required this.paid,
    required this.debtorCount,
    required this.settledCount,
    required this.canDelete,
    required this.activeDebts,
    required this.states,
  });

  /// [allDebts] are the outing's debts in any status (to show who rejected
  /// their part); without them only the active debts in [movements] count.
  factory OutingProgress.of({
    required GroupOuting outing,
    required Iterable<LedgerMovement> movements,
    required String me,
    Iterable<LedgerMovement>? allDebts,
  }) {
    final all = movements.toList();
    bool ofOuting(LedgerMovement m) => m.isDebt && m.outingId == outing.id;
    final active = [
      for (final m in allDebts ?? all)
        if (ofOuting(m) && m.isActive) m,
    ];
    final rejected = [
      for (final m in allDebts ?? const <LedgerMovement>[])
        if (ofOuting(m) && m.isRejected) m,
    ];
    final states = outingDebtStates(debts: active, movements: all);

    final owed = active.fold(0, (sum, d) => sum + d.amount);
    final outstanding = states.values.fold(0, (sum, s) => sum + s.remaining);
    final isOpen = outstanding > 0;

    // People in the order of the outing: participants, then anybody else a
    // debt names (an adjustment, or a debt linked by hand).
    final order = <String>{
      for (final p in outing.participants) p.uid,
      for (final p in outing.payers) p.uid,
      for (final d in [...active, ...rejected]) d.debtorUid,
    };
    final payerOrder = [for (final p in outing.payers) p.uid];

    final pending = <OutingPersonRow>[];
    final paid = <OutingPersonRow>[];
    final debtors = <String>{};
    var settledCount = 0;
    for (final uid in order) {
      final mine = [
        for (final s in states.values)
          if (s.debt.debtorUid == uid) s,
      ];
      final share = outing.shareOf(uid);
      final units = outing.unitsOf(uid);
      if (mine.isEmpty) {
        final theirRejected = rejected.where((d) => d.debtorUid == uid);
        if (theirRejected.isNotEmpty) {
          pending.add(
            OutingPersonRow(
              uid: uid,
              share: share,
              units: units,
              remaining: theirRejected.fold(0, (sum, d) => sum + d.amount),
              owesTo: const {},
              rejected: true,
            ),
          );
        } else if (outing.isPayer(uid) && uid != me) {
          paid.add(
            OutingPersonRow(
              uid: uid,
              share: share,
              units: units,
              remaining: 0,
              owesTo: const {},
              paidTheBill: true,
            ),
          );
        }
        continue;
      }
      debtors.add(uid);
      final owesTo = <String, int>{};
      for (final s in mine) {
        if (s.remaining == 0) continue;
        owesTo[s.debt.creditorUid] =
            (owesTo[s.debt.creditorUid] ?? 0) + s.remaining;
      }
      final sortedOwesTo = {
        for (final c in [...payerOrder, ...owesTo.keys])
          if (owesTo.containsKey(c)) c: owesTo[c]!,
      };
      final remaining = owesTo.values.fold(0, (sum, v) => sum + v);
      final lastPayment = _newest([for (final s in mine) ?s.lastPayment]);
      final row = OutingPersonRow(
        uid: uid,
        share: share,
        units: units,
        remaining: remaining,
        owesTo: sortedOwesTo,
        paidTheBill: outing.isPayer(uid),
        lastPayment: lastPayment,
        offset: lastPayment == null && mine.any((s) => s.offset > 0),
      );
      if (remaining > 0) {
        pending.add(row);
      } else {
        settledCount++;
        paid.add(row);
      }
    }
    // The user's own row first.
    int meFirst(OutingPersonRow a, OutingPersonRow b) =>
        (a.uid == me ? 0 : 1).compareTo(b.uid == me ? 0 : 1);
    _stableSort(pending, meFirst);

    final owedToMe = states.values
        .where((s) => s.debt.creditorUid == me)
        .fold(0, (sum, s) => sum + s.remaining);
    final iOwe = states.values
        .where((s) => s.debt.debtorUid == me)
        .fold(0, (sum, s) => sum + s.remaining);
    final net = owedToMe - iOwe;
    final OutingStanding standing;
    if (!isOpen) {
      standing = const OutingStanding(OutingStandingKind.closed);
    } else if (net > 0) {
      standing = OutingStanding(OutingStandingKind.owedToYou, net);
    } else if (net < 0) {
      standing = OutingStanding(OutingStandingKind.youOwe, -net);
    } else if (outing.isParticipant(me) ||
        outing.isPayer(me) ||
        debtors.contains(me)) {
      standing = const OutingStanding(OutingStandingKind.sharePaid);
    } else {
      standing = const OutingStanding(OutingStandingKind.notParticipant);
    }

    DateTime? closedAt;
    if (!isOpen) {
      final last = _newest([for (final s in states.values) ?s.lastPayment]);
      closedAt = last?.date ?? outing.date;
    }

    final canDelete =
        states.values.every((s) => s.paid == 0) &&
        !anyPaymentTargets(states.keys, all);

    return OutingProgress._(
      outing: outing,
      owed: owed,
      collected: owed - outstanding,
      closedAt: closedAt,
      standing: standing,
      pending: pending,
      paid: paid,
      debtorCount: debtors.length,
      settledCount: settledCount,
      canDelete: canDelete,
      activeDebts: active,
      states: states,
    );
  }

  final GroupOuting outing;

  /// Whole pesos the outing's debts add up to (the total minus what the
  /// payers' own shares cover).
  final int owed;

  /// Whole pesos of [owed] already paid or offset.
  final int collected;

  /// When it closed (the last payment that settled a part), or `null`
  /// while it is open.
  final DateTime? closedAt;
  final OutingStanding standing;

  /// People who still owe (the user first) and people who rejected their
  /// part.
  final List<OutingPersonRow> pending;

  /// People who paid their part, and whoever paid the bill (but the user).
  final List<OutingPersonRow> paid;

  /// People with a debt in the outing, and how many of them are even.
  final int debtorCount;
  final int settledCount;

  /// Nobody paid anything of it yet, so it can be deleted.
  final bool canDelete;

  /// The active debts of the outing.
  final List<LedgerMovement> activeDebts;

  /// The state of each active debt, by id.
  final Map<String, OutingDebtState> states;

  bool get isOpen => closedAt == null;

  /// From 0 to 1; a full bar when nothing is owed.
  double get fraction => owed == 0 ? 1 : collected / owed;

  /// Uids of who still owes, for the avatars of the card.
  List<String> get pendingUids => [
    for (final row in pending)
      if (!row.rejected) row.uid,
  ];

  /// Pending debts of the outing that [debtorUid] owes [creditorUid]: what
  /// "Registrar pago" preselects.
  List<String> pendingDebtIds({String? debtorUid, String? creditorUid}) => [
    for (final s in states.values)
      if (s.remaining > 0 &&
          (debtorUid == null || s.debt.debtorUid == debtorUid) &&
          (creditorUid == null || s.debt.creditorUid == creditorUid))
        s.debt.id,
  ];

  /// The active debt of [me] that they can still reject (nothing paid yet).
  LedgerMovement? rejectableDebtOf(String me) => states.values
      .where((s) => s.debt.canReject(me) && s.paid == 0)
      .map((s) => s.debt)
      .firstOrNull;

  static LedgerMovement? _newest(List<LedgerMovement> payments) {
    if (payments.isEmpty) return null;
    return payments.reduce((a, b) => compareChronologically(a, b) >= 0 ? a : b);
  }

  static void _stableSort<T>(List<T> list, int Function(T, T) compare) {
    final indexed = [for (var i = 0; i < list.length; i++) (i, list[i])];
    indexed.sort((a, b) {
      final c = compare(a.$2, b.$2);
      return c != 0 ? c : a.$1.compareTo(b.$1);
    });
    list
      ..clear()
      ..addAll([for (final e in indexed) e.$2]);
  }
}
