import '../../balances/domain/debt.dart';
import '../../balances/domain/ledger_movement.dart';
import '../../outings/domain/outing_debt_state.dart';
import 'event_close_plan.dart';
import 'event_ledger.dart';
import 'group_event.dart';

/// Where an event stands, always computed (never stored):
///
/// - **open**: not closed (or reopened); sections can be added.
/// - **closed**: closed, with payments still pending (or rejected).
/// - **settled**: closed and every payment paid or offset (or none needed).
// DECISIÓN: a closed event with a rejected payment is not settled: the
// rejected part is not covered by anything, so it stays "closed" (with the
// row in red) until the author reopens it and closes it again.
enum EventPhase { open, closed, settled }

/// How the signed-in user stands in an event (the chip of the card).
enum EventStandingKind {
  /// Open: "Te deberán $ X".
  owedProjected,

  /// Open: "Deberás $ X".
  oweProjected,

  /// Closed: "Te deben $ X" (what is still pending).
  owed,

  /// Closed: "Debes $ X" (what is still pending).
  owe,

  /// Closed: nothing pending for the user, but others still owe.
  even,

  /// The user is not in the event.
  notParticipant,
}

final class EventStanding {
  const EventStanding(this.kind, [this.amount = 0]);

  final EventStandingKind kind;

  /// Whole pesos for the kinds that show an amount.
  final int amount;
}

/// How one payment of the settlement stands.
enum TransferState {
  /// Only in the preview: not written yet.
  preview,
  pending,

  /// Paid or offset (see `OutingDebtState.isSettled`).
  paid,

  /// Its debtor rejected it.
  rejected,
}

/// One payment of the settlement: [from] pays [to] [amount].
final class TransferRow {
  const TransferRow({
    required this.from,
    required this.to,
    required this.amount,
    required this.state,
    this.movementId,
    this.remaining = 0,
    this.paidAt,
  });

  final String from;
  final String to;

  /// Whole pesos, always positive.
  final int amount;
  final TransferState state;

  /// The debt in Saldos, once the event was closed.
  final String? movementId;

  /// Whole pesos still owed (0 when paid).
  final int remaining;

  /// When it was paid, for [TransferState.paid].
  final DateTime? paidAt;

  bool involves(String uid) => from == uid || to == uid;
}

/// Everything the list and the detail show about an event, computed from its
/// sections, its debts and the active movements of its group.
final class EventProgress {
  const EventProgress._({
    required this.event,
    required this.sections,
    required this.ledger,
    required this.phase,
    required this.rows,
    required this.plan,
    required this.states,
    required this.hasRejected,
    required this.standing,
    required this.canDelete,
    required this.me,
  });

  /// [eventDebts] are the debts of the event in any status (to tell the
  /// rejected ones); without them only the active debts in [movements]
  /// count. [sections] are the ones that are not deleted.
  factory EventProgress.of({
    required GroupEvent event,
    required Iterable<EventSection> sections,
    required Iterable<LedgerMovement> movements,
    required String me,
    Iterable<LedgerMovement>? eventDebts,
  }) {
    final live = [
      for (final s in sections)
        if (!s.deleted) s,
    ]..sort((a, b) => a.order.compareTo(b.order));
    final all = movements.toList();
    final ledger = EventLedger.of(live);

    bool ofEvent(LedgerMovement m) =>
        m.isDebt &&
        m.kind == DebtKind.event &&
        m.eventId == event.id &&
        m.createdBy == event.createdBy;
    final active = [
      for (final m in eventDebts ?? all)
        if (ofEvent(m) && m.isActive) m,
    ];
    final rejected = {
      for (final m in eventDebts ?? const <LedgerMovement>[])
        if (ofEvent(m) && m.isRejected) m.id: m,
    };
    final states = outingDebtStates(debts: active, movements: all);
    final plan = EventClosePlan.of(
      ledger.balance,
      previous: states,
      movements: all,
    );

    final rows = <TransferRow>[];
    var hasRejected = false;
    if (event.isOpen) {
      for (final debt in plan.kept) {
        rows.add(_rowOf(states[debt.id]!));
      }
      for (final t in plan.toCreate) {
        rows.add(
          TransferRow(
            from: t.fromUid,
            to: t.toUid,
            amount: t.amount,
            state: TransferState.preview,
            remaining: t.amount,
          ),
        );
      }
    } else {
      for (final t in event.settlement) {
        final state = states[t.movementId];
        if (state != null) {
          rows.add(_rowOf(state));
        } else if (rejected.containsKey(t.movementId)) {
          hasRejected = true;
          rows.add(
            TransferRow(
              from: t.from,
              to: t.to,
              amount: t.amount,
              state: TransferState.rejected,
              movementId: t.movementId,
              remaining: t.amount,
            ),
          );
        } else if (eventDebts == null) {
          // Only the active movements are known (the list): a payment that
          // is not among them still counts as pending.
          rows.add(
            TransferRow(
              from: t.from,
              to: t.to,
              amount: t.amount,
              state: TransferState.pending,
              movementId: t.movementId,
              remaining: t.amount,
            ),
          );
        }
      }
    }

    final EventPhase phase;
    if (event.isOpen) {
      phase = EventPhase.open;
    } else if (hasRejected || rows.any((r) => r.state != TransferState.paid)) {
      phase = EventPhase.closed;
    } else {
      phase = EventPhase.settled;
    }

    final int owedToMe = states.values
        .where((s) => s.debt.creditorUid == me)
        .fold(0, (sum, s) => sum + s.remaining);
    final int iOwe = states.values
        .where((s) => s.debt.debtorUid == me)
        .fold(0, (sum, s) => sum + s.remaining);
    final net = owedToMe - iOwe;
    final inEvent = event.isParticipant(me) || ledger.balance.containsKey(me);
    final EventStanding? standing;
    if (!inEvent) {
      standing = const EventStanding(EventStandingKind.notParticipant);
    } else if (phase == EventPhase.open) {
      final balance = ledger.balanceOf(me);
      standing = balance > 0
          ? EventStanding(EventStandingKind.owedProjected, balance)
          : balance < 0
          ? EventStanding(EventStandingKind.oweProjected, -balance)
          : null;
    } else if (net > 0) {
      standing = EventStanding(EventStandingKind.owed, net);
    } else if (net < 0) {
      standing = EventStanding(EventStandingKind.owe, -net);
    } else if (phase == EventPhase.closed) {
      standing = const EventStanding(EventStandingKind.even);
    } else {
      standing = null;
    }

    return EventProgress._(
      event: event,
      sections: live,
      ledger: ledger,
      phase: phase,
      rows: rows,
      plan: plan,
      states: states,
      hasRejected: hasRejected,
      standing: standing,
      canDelete:
          states.values.every((s) => s.paid == 0) &&
          !anyPaymentTargets(states.keys, all),
      me: me,
    );
  }

  static TransferRow _rowOf(OutingDebtState state) {
    final debt = state.debt;
    final settled = state.isSettled;
    return TransferRow(
      from: debt.debtorUid,
      to: debt.creditorUid,
      amount: debt.amount,
      state: settled ? TransferState.paid : TransferState.pending,
      movementId: debt.id,
      remaining: state.remaining,
      paidAt: settled ? (state.lastPayment?.date ?? debt.date) : null,
    );
  }

  final GroupEvent event;

  /// The sections that are not deleted, in order.
  final List<EventSection> sections;
  final EventLedger ledger;
  final EventPhase phase;

  /// The payments of the settlement: the preview while open, what was
  /// written when closed.
  final List<TransferRow> rows;

  /// What closing it now would do (also the preview of a reopened event).
  final EventClosePlan plan;

  /// The state of each active debt of the settlement, by id.
  final Map<String, OutingDebtState> states;

  /// Somebody rejected their payment.
  final bool hasRejected;

  /// `null` when there is nothing to say (the chip is hidden).
  final EventStanding? standing;

  /// Nobody paid anything of it yet, so it can be deleted.
  final bool canDelete;
  final String me;

  bool get isOpen => phase == EventPhase.open;
  bool get isSettled => phase == EventPhase.settled;

  /// Payments of the settlement and how many of them are done.
  int get transferCount => rows.length;
  int get paidCount => rows.where((r) => r.state == TransferState.paid).length;

  /// Whole pesos of the payments and how many of them are paid.
  int get transferTotal => rows.fold(0, (sum, r) => sum + r.amount);
  int get transferPaid =>
      rows.fold(0, (sum, r) => sum + (r.amount - r.remaining));

  /// From 0 to 1 (a full bar when there is nothing to pay).
  double get fraction => transferTotal == 0 ? 1 : transferPaid / transferTotal;

  /// "N pagos en lugar de M": how many debts there would be without
  /// crossing them.
  int get naivePairs => ledger.naivePairs;

  /// Whole pesos still pending to [uid] by payments of the settlement
  /// (positive: owed to them).
  int pendingFor(String uid) {
    var owed = 0;
    for (final r in rows) {
      if (r.state == TransferState.paid) continue;
      if (r.to == uid) owed += r.remaining;
      if (r.from == uid) owed -= r.remaining;
    }
    return owed;
  }

  bool get isAuthor => event.createdBy == me;

  /// The author edits the event (name, dates, people) while it is open.
  bool get canEdit => isAuthor && event.isOpen && !event.deleted;

  /// Only the author closes it, once it is open and has something to
  /// settle or not.
  bool get canClose => isAuthor && event.isOpen && !event.deleted;

  /// Only the author reopens it, when it is closed.
  bool get canReopen => isAuthor && event.isClosed && !event.deleted;

  /// Anyone in the event adds sections while it is open.
  bool canAddSection(String uid) =>
      event.isOpen && !event.deleted && event.isParticipant(uid);

  /// Who added a section or the author of the event edits or deletes it,
  /// while the event is open.
  bool canEditSection(String uid, EventSection section) =>
      event.isOpen &&
      !event.deleted &&
      (section.createdBy == uid || event.createdBy == uid);

  /// Preview or settlement as plain debts, for the header.
  List<Debt> get transfers => [
    for (final r in rows) Debt(fromUid: r.from, toUid: r.to, amount: r.amount),
  ];
}
