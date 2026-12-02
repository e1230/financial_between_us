import 'group_outing.dart';

/// A participant as the form has them: with a share set by hand
/// ([fixedShare]) or splitting the rest by parts ([units]).
final class SplitParticipant {
  const SplitParticipant({
    required this.uid,
    this.fixedShare,
    this.note,
    this.units = 1,
  });

  final String uid;

  /// How many parts of the bill are theirs (at least 1); only counts
  /// without a [fixedShare].
  final int units;

  /// Whole pesos, or `null` to take an equal part of the rest.
  final int? fixedShare;
  final String? note;

  bool get isFixed => fixedShare != null;

  /// [units] normalized to at least 1.
  int get safeUnits => units < 1 ? 1 : units;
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

/// The prices marked on the photos add up to more than what is left of
/// the total ("Lo marcado en las fotos supera el total por $ X").
final class SplitMarksExceedTotal extends SplitIssue {
  const SplitMarksExceedTotal(this.amount);

  final int amount;
}

/// What the payers put does not add up to the total: [difference] is what
/// they put minus the total (negative when something is missing).
final class SplitPayersMismatch extends SplitIssue {
  const SplitPayersMismatch(this.difference);

  final int difference;
}

/// The result of [OutingSplitter.split].
final class OutingSplit {
  const OutingSplit({
    required this.participants,
    required this.issues,
    required this.equalShare,
  });

  /// One per participant, in the order given (shares in whole pesos).
  final List<OutingParticipant> participants;

  /// Empty when the outing can be saved.
  final List<SplitIssue> issues;

  /// The value of one part (a person with `units: 2` takes two), before the
  /// rounding leftover ("partes de $ 32.000"); 0 when there are none.
  final int equalShare;

  bool get isValid => issues.isEmpty;

  /// The share of [uid], or `null` when they do not take part.
  int? shareOf(String uid) =>
      participants.where((p) => p.uid == uid).firstOrNull?.share;
}

/// A debt an outing creates: [debtorUid] owes [creditorUid] [amount].
final class OutingDebt {
  const OutingDebt({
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
      other is OutingDebt &&
      other.debtorUid == debtorUid &&
      other.creditorUid == creditorUid &&
      other.amount == amount;

  @override
  int get hashCode => Object.hash(debtorUid, creditorUid, amount);

  @override
  String toString() => 'OutingDebt($debtorUid → $creditorUid: $amount)';
}

/// How the bill of an outing is split, in whole pesos. Pure: no Flutter, no
/// Firebase.
abstract final class OutingSplitter {
  /// Shares of [participants] for a bill of [total] paid by [payers]:
  /// fixed shares stay as they are and the rest is split in equal parts
  /// among the others: each takes [SplitParticipant.units] parts of
  /// `floor(rest / parts)` pesos (one part each by default).
  ///
  /// The leftover of that division (less than one peso per part) goes to
  /// the first payer who takes part without a fixed share; when there is
  /// none, to the first participant without a fixed share.
  // DECISIÓN: with several payers the leftover goes to the first one that
  // takes part (the order of "¿Quién pagó?"); a fixed share never changes,
  // so the leftover skips payers whose share is fixed.
  ///
  /// With prices marked on the photos ([consumed], whole pesos per uid), a
  /// participant without a fixed share pays what they consumed plus part of
  /// the rest (tip, shared dishes, taxes): in proportion to what they
  /// consumed when everybody has marks; otherwise the rest is first split in
  /// equal parts, people without marks pay their parts and the parts of the
  /// people with marks are split among them in proportion to what they
  /// consumed.
  // DECISIÓN: "proporcional a lo marcado" with people who have no boxes
  // (someone who only shared the bread) needs an equal part for them; the
  // rest of the leftover follows consumption, like a tip.
  static OutingSplit split({
    required int total,
    required List<OutingPayer> payers,
    required List<SplitParticipant> participants,
    Map<String, int> consumed = const {},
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
    int consumedOf(String uid) {
      final value = consumed[uid] ?? 0;
      return value < 0 ? 0 : value;
    }

    final unitsOf = {
      for (final p in participants)
        if (!p.isFixed) p.uid: p.safeUnits,
    };
    final freeUnits = unitsOf.values.fold(0, (sum, u) => sum + u);

    final consumedSum = free.fold(0, (sum, uid) => sum + consumedOf(uid));
    final rest = safeTotal - fixedSum - consumedSum;
    final leftoverTo = free.isEmpty
        ? null
        : payers.map((p) => p.uid).where(free.contains).followedBy(free).first;

    var equal = 0;
    final parts = <String, int>{};
    if (total > 0) {
      if (rest < 0) {
        issues.add(
          consumedSum > 0
              ? SplitMarksExceedTotal(-rest)
              : free.isEmpty
              ? SplitSharesSurplus(-rest)
              : const SplitFixedExceedTotal(),
        );
      } else if (free.isEmpty) {
        if (participants.isNotEmpty && rest > 0) {
          issues.add(SplitSharesMissing(rest));
        }
      } else if (consumedSum == 0) {
        equal = rest ~/ freeUnits;
        for (final uid in free) {
          parts[uid] = equal * unitsOf[uid]!;
        }
        parts[leftoverTo!] = parts[leftoverTo]! + rest - equal * freeUnits;
      } else {
        // Weights over a common denominator (parts × consumed): someone
        // without marks weighs `units × consumedSum`, someone with marks
        // `markedUnits × consumed`; they add up to `parts × consumedSum`.
        final markedUnits = free
            .where((uid) => consumedOf(uid) > 0)
            .fold(0, (sum, uid) => sum + unitsOf[uid]!);
        final weights = [
          for (final uid in free)
            consumedOf(uid) == 0
                ? unitsOf[uid]! * consumedSum
                : markedUnits * consumedOf(uid),
        ];
        final split = _largestRemainder(
          rest,
          weights,
          preferred: free.indexOf(leftoverTo!),
        );
        for (var i = 0; i < free.length; i++) {
          parts[free[i]] = consumedOf(free[i]) + split[i];
        }
      }
    }
    final shares = [
      for (final p in participants)
        OutingParticipant(
          uid: p.uid,
          share: p.fixedShare ?? parts[p.uid] ?? 0,
          fixed: p.isFixed,
          units: p.isFixed ? 1 : p.safeUnits,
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

    return OutingSplit(participants: shares, issues: issues, equalShare: equal);
  }

  /// [amount] split by [weights] in whole pesos that add up to [amount]:
  /// floors first, then one more peso to the largest remainders (ties go to
  /// [preferred], then to the earlier ones).
  static List<int> _largestRemainder(
    int amount,
    List<int> weights, {
    int preferred = -1,
  }) {
    final total = weights.fold(0, (sum, w) => sum + w);
    if (total <= 0) return [for (final _ in weights) 0];
    final floors = <int>[];
    final remainders = <int>[];
    for (final w in weights) {
      floors.add(amount * w ~/ total);
      remainders.add(amount * w % total);
    }
    var missing = amount - floors.fold(0, (sum, v) => sum + v);
    final order = [for (var i = 0; i < weights.length; i++) i]
      ..sort((a, b) {
        final byRemainder = remainders[b].compareTo(remainders[a]);
        if (byRemainder != 0) return byRemainder;
        if (a == preferred) return -1;
        if (b == preferred) return 1;
        return a.compareTo(b);
      });
    for (final i in order) {
      if (missing <= 0) break;
      floors[i]++;
      missing--;
    }
    return floors;
  }

  /// The debts of an outing: each participant `p` with share `s` owes each
  /// payer `q` that is not themselves `s × a_q / total`, where `a_q` is
  /// what `q` paid.
  ///
  /// Rounded to whole pesos with the largest remainder method (ties go to
  /// the earlier payer), so what `p` owes everybody adds up to exactly
  /// `s − (p's own proportion)`. Payers must add up to [total].
  ///
  /// Guests ([OutingParticipant.isGuest]) owe nothing: their share stays
  /// with the payers, and the author may record it in their private ledger.
  static List<OutingDebt> debtsOf({
    required int total,
    required List<OutingPayer> payers,
    required List<OutingParticipant> participants,
  }) {
    if (total <= 0 || payers.isEmpty) return const [];
    final debts = <OutingDebt>[];
    for (final p in participants) {
      // A guest owes nothing in the group: the payers cover their share.
      if (p.share <= 0 || p.isGuest) continue;
      final parts = proportional(p.share, payers, total);
      for (var i = 0; i < payers.length; i++) {
        final creditor = payers[i].uid;
        if (creditor == p.uid || parts[i] <= 0) continue;
        debts.add(
          OutingDebt(debtorUid: p.uid, creditorUid: creditor, amount: parts[i]),
        );
      }
    }
    return _merged(debts);
  }

  /// [share] split in proportion to what each payer put, adding up to
  /// exactly [share]: the largest remainder method (ties go to the earlier
  /// payer). Also used to spread the share of a guest among the payers.
  static List<int> proportional(
    int share,
    List<OutingPayer> payers,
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
  static List<OutingDebt> _merged(List<OutingDebt> debts) {
    final byPair = <(String, String), int>{};
    for (final d in debts) {
      final key = (d.debtorUid, d.creditorUid);
      byPair[key] = (byPair[key] ?? 0) + d.amount;
    }
    return [
      for (final MapEntry(key: (debtor, creditor), value: amount)
          in byPair.entries)
        OutingDebt(debtorUid: debtor, creditorUid: creditor, amount: amount),
    ];
  }

  static String? _clean(String? note) {
    final trimmed = note?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
