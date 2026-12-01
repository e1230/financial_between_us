import '../../balances/domain/ledger_movement.dart';
import 'event_debt_state.dart';
import 'group_event.dart';

/// Where the signed-in user stands in an event (the chip of the card).
enum EventStandingKind {
  /// "Te deben $ X".
  owedToYou,

  /// "Debes $ X".
  youOwe,

  /// "Tu parte pagada": nothing pending for the user, but the event is
  /// still open.
  sharePaid,

  /// "No participaste".
  notParticipant,

  /// "Cerrado": everybody paid.
  closed,
}

final class EventStanding {
  const EventStanding(this.kind, [this.amount = 0]);

  final EventStandingKind kind;

  /// Whole pesos for [EventStandingKind.owedToYou] and
  /// [EventStandingKind.youOwe].
  final int amount;
}

/// A person of the detail: someone who still owes (or rejected their part)
/// or someone who already paid.
final class EventPersonRow {
  const EventPersonRow({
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

  /// Whole pesos they still owe in this event.
  final int remaining;

  /// What they still owe each creditor, in the order of the payers.
  final Map<String, int> owesTo;

  /// They rejected their part and have no active debt in the event.
  final bool rejected;

  /// They paid (part of) the bill.
  final bool paidTheBill;

  /// The payment that last settled their part.
  final LedgerMovement? lastPayment;

  /// Their part was cancelled against something owed back ("compensada").
  final bool offset;
}

/// Everything the list and the detail show about an event, computed from
/// its debts and the active movements of its group (never stored).
///
/// - **Open** while some active debt of the event has something pending.
/// - **Closed** when every active debt is settled (paid or offset), or
///   when there are none (only the payer took part). A rejected payment
///   brings the debt back, so the event opens again by itself.
final class EventProgress {
  const EventProgress._({
    required this.event,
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

  /// [allDebts] are the event's debts in any status (to show who rejected
  /// their part); without them only the active debts in [movements] count.
  factory EventProgress.of({
    required GroupEvent event,
    required Iterable<LedgerMovement> movements,
    required String me,
    Iterable<LedgerMovement>? allDebts,
  }) {
    final all = movements.toList();
    bool ofEvent(LedgerMovement m) => m.isDebt && m.eventId == event.id;
    final active = [
      for (final m in allDebts ?? all)
        if (ofEvent(m) && m.isActive) m,
    ];
    final rejected = [
      for (final m in allDebts ?? const <LedgerMovement>[])
        if (ofEvent(m) && m.isRejected) m,
    ];
    final states = eventDebtStates(debts: active, movements: all);

    final owed = active.fold(0, (sum, d) => sum + d.amount);
    final outstanding = states.values.fold(0, (sum, s) => sum + s.remaining);
    final isOpen = outstanding > 0;

    // People in the order of the event: participants, then anybody else a
    // debt names (an adjustment, or a debt linked by hand).
    final order = <String>{
      for (final p in event.participants) p.uid,
      for (final p in event.payers) p.uid,
      for (final d in [...active, ...rejected]) d.debtorUid,
    };
    final payerOrder = [for (final p in event.payers) p.uid];

    final pending = <EventPersonRow>[];
    final paid = <EventPersonRow>[];
    final debtors = <String>{};
    var settledCount = 0;
    for (final uid in order) {
      final mine = [
        for (final s in states.values)
          if (s.debt.debtorUid == uid) s,
      ];
      final share = event.shareOf(uid);
      final units = event.unitsOf(uid);
      if (mine.isEmpty) {
        final theirRejected = rejected.where((d) => d.debtorUid == uid);
        if (theirRejected.isNotEmpty) {
          pending.add(
            EventPersonRow(
              uid: uid,
              share: share,
              units: units,
              remaining: theirRejected.fold(0, (sum, d) => sum + d.amount),
              owesTo: const {},
              rejected: true,
            ),
          );
        } else if (event.isPayer(uid) && uid != me) {
          paid.add(
            EventPersonRow(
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
      final row = EventPersonRow(
        uid: uid,
        share: share,
        units: units,
        remaining: remaining,
        owesTo: sortedOwesTo,
        paidTheBill: event.isPayer(uid),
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
    int meFirst(EventPersonRow a, EventPersonRow b) =>
        (a.uid == me ? 0 : 1).compareTo(b.uid == me ? 0 : 1);
    _stableSort(pending, meFirst);

    final owedToMe = states.values
        .where((s) => s.debt.creditorUid == me)
        .fold(0, (sum, s) => sum + s.remaining);
    final iOwe = states.values
        .where((s) => s.debt.debtorUid == me)
        .fold(0, (sum, s) => sum + s.remaining);
    final net = owedToMe - iOwe;
    final EventStanding standing;
    if (!isOpen) {
      standing = const EventStanding(EventStandingKind.closed);
    } else if (net > 0) {
      standing = EventStanding(EventStandingKind.owedToYou, net);
    } else if (net < 0) {
      standing = EventStanding(EventStandingKind.youOwe, -net);
    } else if (event.isParticipant(me) ||
        event.isPayer(me) ||
        debtors.contains(me)) {
      standing = const EventStanding(EventStandingKind.sharePaid);
    } else {
      standing = const EventStanding(EventStandingKind.notParticipant);
    }

    DateTime? closedAt;
    if (!isOpen) {
      final last = _newest([for (final s in states.values) ?s.lastPayment]);
      closedAt = last?.date ?? event.date;
    }

    final canDelete =
        states.values.every((s) => s.paid == 0) &&
        !anyPaymentTargets(states.keys, all);

    return EventProgress._(
      event: event,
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

  final GroupEvent event;

  /// Whole pesos the event's debts add up to (the total minus what the
  /// payers' own shares cover).
  final int owed;

  /// Whole pesos of [owed] already paid or offset.
  final int collected;

  /// When it closed (the last payment that settled a part), or `null`
  /// while it is open.
  final DateTime? closedAt;
  final EventStanding standing;

  /// People who still owe (the user first) and people who rejected their
  /// part.
  final List<EventPersonRow> pending;

  /// People who paid their part, and whoever paid the bill (but the user).
  final List<EventPersonRow> paid;

  /// People with a debt in the event, and how many of them are even.
  final int debtorCount;
  final int settledCount;

  /// Nobody paid anything of it yet, so it can be deleted.
  final bool canDelete;

  /// The active debts of the event.
  final List<LedgerMovement> activeDebts;

  /// The state of each active debt, by id.
  final Map<String, EventDebtState> states;

  bool get isOpen => closedAt == null;

  /// From 0 to 1; a full bar when nothing is owed.
  double get fraction => owed == 0 ? 1 : collected / owed;

  /// Uids of who still owes, for the avatars of the card.
  List<String> get pendingUids => [
    for (final row in pending)
      if (!row.rejected) row.uid,
  ];

  /// Pending debts of the event that [debtorUid] owes [creditorUid]: what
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
