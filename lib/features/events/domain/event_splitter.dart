import 'group_event.dart';

/// A participant as the form has them: with a share set by hand
/// ([fixedShare]) or splitting the rest equally.
final class SplitParticipant {
  const SplitParticipant({required this.uid, this.fixedShare, this.note});

  final String uid;

  /// Whole pesos, or `null` to take an equal part of the rest.
  final int? fixedShare;
  final String? note;

  bool get isFixed => fixedShare != null;
}

/// Why a split cannot be saved yet.
sealed class SplitIssue {
  const SplitIssue();
}

/// The total is missing or not positive.
final class SplitTotalRequired extends SplitIssue {
  const SplitTotalRequired();
}

/// Nobody would owe anything: fewer than 2 participants, or only the one
/// who paid everything.
final class SplitTooFewParticipants extends SplitIssue {
  const SplitTooFewParticipants();
}

/// "Las partes editadas superan el total."
final class SplitFixedExceedTotal extends SplitIssue {
  const SplitFixedExceedTotal();
}

/// Every participant has a fixed share and they add up to less than the
/// total ("Faltan $ X por repartir").
final class SplitSharesMissing extends SplitIssue {
  const SplitSharesMissing(this.amount);

  final int amount;
}

/// Every participant has a fixed share and they add up to more than the
/// total ("Sobran $ X").
final class SplitSharesSurplus extends SplitIssue {
  const SplitSharesSurplus(this.amount);

  final int amount;
}

/// What the payers put does not add up to the total: [difference] is what
/// they put minus the total (negative when something is missing).
final class SplitPayersMismatch extends SplitIssue {
  const SplitPayersMismatch(this.difference);

  final int difference;
}

/// The result of [EventSplitter.split].
final class EventSplit {
  const EventSplit({
    required this.participants,
    required this.issues,
    required this.equalShare,
  });

  /// One per participant, in the order given (shares in whole pesos).
  final List<EventParticipant> participants;

  /// Empty when the event can be saved.
  final List<SplitIssue> issues;

  /// The equal part of each participant without a fixed share, before the
  /// rounding leftover ("partes de $ 32.000"); 0 when there are none.
  final int equalShare;

  bool get isValid => issues.isEmpty;

  /// The share of [uid], or `null` when they do not take part.
  int? shareOf(String uid) =>
      participants.where((p) => p.uid == uid).firstOrNull?.share;
}

/// A debt an event creates: [debtorUid] owes [creditorUid] [amount].
final class EventDebt {
  const EventDebt({
    required this.debtorUid,
    required this.creditorUid,
    required this.amount,
  });

  final String debtorUid;
  final String creditorUid;

  /// Whole pesos, always positive.
  final int amount;

  @override
  bool operator ==(Object other) =>
      other is EventDebt &&
      other.debtorUid == debtorUid &&
      other.creditorUid == creditorUid &&
      other.amount == amount;

  @override
  int get hashCode => Object.hash(debtorUid, creditorUid, amount);

  @override
  String toString() => 'EventDebt($debtorUid → $creditorUid: $amount)';
}

/// How the bill of an event is split, in whole pesos. Pure: no Flutter, no
/// Firebase.
abstract final class EventSplitter {
  /// Shares of [participants] for a bill of [total] paid by [payers]:
  /// fixed shares stay as they are and the rest is split equally among the
  /// others (`floor(rest / n)` each).
  ///
  /// The leftover of that division (less than n pesos) goes to the first
  /// payer who takes part without a fixed share; when there is none, to the
  /// first participant without a fixed share.
  // DECISIÓN: with several payers the leftover goes to the first one that
  // takes part (the order of "¿Quién pagó?"); a fixed share never changes,
  // so the leftover skips payers whose share is fixed.
  static EventSplit split({
    required int total,
    required List<EventPayer> payers,
    required List<SplitParticipant> participants,
  }) {
    final issues = <SplitIssue>[];
    final safeTotal = total < 0 ? 0 : total;
    if (total <= 0) issues.add(const SplitTotalRequired());

    final fixedSum = participants.fold(
      0,
      (sum, p) => sum + (p.fixedShare ?? 0),
    );
    final free = [
      for (final p in participants)
        if (!p.isFixed) p.uid,
    ];
    final rest = safeTotal - fixedSum;

    var equal = 0;
    String? leftoverTo;
    var leftover = 0;
    if (total > 0) {
      if (rest < 0) {
        issues.add(
          free.isEmpty
              ? SplitSharesSurplus(-rest)
              : const SplitFixedExceedTotal(),
        );
      } else if (free.isEmpty) {
        if (participants.isNotEmpty && rest > 0) {
          issues.add(SplitSharesMissing(rest));
        }
      } else {
        equal = rest ~/ free.length;
        leftover = rest - equal * free.length;
        leftoverTo = payers
            .map((p) => p.uid)
            .where(free.contains)
            .followedBy(free)
            .first;
      }
    }
    final shares = [
      for (final p in participants)
        EventParticipant(
          uid: p.uid,
          share:
              p.fixedShare ?? (p.uid == leftoverTo ? equal + leftover : equal),
          fixed: p.isFixed,
          note: p.isFixed ? _clean(p.note) : null,
        ),
    ];

    final paid = payers.fold(0, (sum, p) => sum + p.amount);
    if (total > 0 && (payers.isEmpty || paid != total)) {
      issues.add(SplitPayersMismatch(paid - total));
    }

    final payerUids = {for (final p in payers) p.uid};
    final someoneOwes =
        participants.length >= 2 ||
        (participants.length == 1 &&
            payerUids.any((uid) => uid != participants.single.uid));
    if (!someoneOwes) issues.add(const SplitTooFewParticipants());

    return EventSplit(participants: shares, issues: issues, equalShare: equal);
  }

  /// The debts of an event: each participant `p` with share `s` owes each
  /// payer `q` that is not themselves `s × a_q / total`, where `a_q` is
  /// what `q` paid.
  ///
  /// Rounded to whole pesos with the largest remainder method (ties go to
  /// the earlier payer), so what `p` owes everybody adds up to exactly
  /// `s − (p's own proportion)`. Payers must add up to [total].
  static List<EventDebt> debtsOf({
    required int total,
    required List<EventPayer> payers,
    required List<EventParticipant> participants,
  }) {
    if (total <= 0 || payers.isEmpty) return const [];
    final debts = <EventDebt>[];
    for (final p in participants) {
      if (p.share <= 0) continue;
      final parts = _proportional(p.share, payers, total);
      for (var i = 0; i < payers.length; i++) {
        final creditor = payers[i].uid;
        if (creditor == p.uid || parts[i] <= 0) continue;
        debts.add(
          EventDebt(debtorUid: p.uid, creditorUid: creditor, amount: parts[i]),
        );
      }
    }
    return _merged(debts);
  }

  /// [share] split in proportion to what each payer put, adding up to
  /// exactly [share].
  static List<int> _proportional(
    int share,
    List<EventPayer> payers,
    int total,
  ) {
    final floors = <int>[];
    final remainders = <int>[];
    for (final payer in payers) {
      final exact = share * payer.amount;
      floors.add(exact ~/ total);
      remainders.add(exact % total);
    }
    var missing = share - floors.fold(0, (sum, v) => sum + v);
    final order = [for (var i = 0; i < payers.length; i++) i]
      ..sort((a, b) {
        final byRemainder = remainders[b].compareTo(remainders[a]);
        return byRemainder != 0 ? byRemainder : a.compareTo(b);
      });
    for (final i in order) {
      if (missing <= 0) break;
      floors[i]++;
      missing--;
    }
    return floors;
  }

  /// One debt per direction: the same person listed twice as a payer adds
  /// up.
  static List<EventDebt> _merged(List<EventDebt> debts) {
    final byPair = <(String, String), int>{};
    for (final d in debts) {
      final key = (d.debtorUid, d.creditorUid);
      byPair[key] = (byPair[key] ?? 0) + d.amount;
    }
    return [
      for (final MapEntry(key: (debtor, creditor), value: amount)
          in byPair.entries)
        EventDebt(debtorUid: debtor, creditorUid: creditor, amount: amount),
    ];
  }

  static String? _clean(String? note) {
    final trimmed = note?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
