import 'package:financial_between_us/features/outings/domain/outing_splitter.dart';
import 'package:financial_between_us/features/outings/domain/group_outing.dart';
import 'package:flutter_test/flutter_test.dart';

List<SplitParticipant> _people(
  List<String> uids, {
  Map<String, int> fixed = const {},
  Map<String, int> units = const {},
}) => [
  for (final uid in uids)
    SplitParticipant(uid: uid, fixedShare: fixed[uid], units: units[uid] ?? 1),
];

Map<String, int> _shares(OutingSplit split) => {
  for (final p in split.participants) p.uid: p.share,
};

int _sum(Iterable<int> values) => values.fold(0, (a, b) => a + b);

void main() {
  const me = 'me';
  const meAll180 = [OutingPayer(uid: me, amount: 180000)];

  group('OutingSplitter.split', () {
    test('splits the total equally', () {
      final split = OutingSplitter.split(
        total: 128000,
        payers: const [OutingPayer(uid: me, amount: 128000)],
        participants: _people([me, 'juli', 'santi', 'nico']),
      );
      expect(split.isValid, isTrue);
      expect(split.equalShare, 32000);
      expect(_shares(split).values, everyElement(32000));
    });

    test('fixed shares stay and the rest is split among the others', () {
      // Capture 06: 180.000, 6 people, Juliana fixed at 20.000.
      final split = OutingSplitter.split(
        total: 180000,
        payers: meAll180,
        participants: _people(
          [me, 'santi', 'juli', 'nico', 'feli', 'dani'],
          fixed: {'juli': 20000},
        ),
      );
      expect(split.isValid, isTrue);
      expect(split.equalShare, 32000);
      expect(_shares(split), {
        me: 32000,
        'santi': 32000,
        'juli': 20000,
        'nico': 32000,
        'feli': 32000,
        'dani': 32000,
      });
      expect(split.participants[2].fixed, isTrue);

      final debts = OutingSplitter.debtsOf(
        total: 180000,
        payers: meAll180,
        participants: split.participants,
      );
      expect(debts.every((d) => d.creditorUid == me), isTrue);
      expect(_sum(debts.map((d) => d.amount)), 148000);
    });

    test('the rounding leftover goes to the payer, no peso is lost', () {
      final split = OutingSplitter.split(
        total: 100000,
        payers: const [OutingPayer(uid: 'carlos', amount: 100000)],
        participants: _people([me, 'carlos', 'vale']),
      );
      expect(_shares(split), {me: 33333, 'carlos': 33334, 'vale': 33333});
      expect(_sum(_shares(split).values), 100000);
    });

    test('without the payer taking part, the leftover goes to the first', () {
      final split = OutingSplitter.split(
        total: 100000,
        payers: const [OutingPayer(uid: me, amount: 100000)],
        participants: _people(['santi', 'juli', 'nico']),
      );
      expect(_shares(split), {'santi': 33334, 'juli': 33333, 'nico': 33333});
      expect(split.isValid, isTrue);
    });

    test('a fixed payer is skipped for the leftover', () {
      final split = OutingSplitter.split(
        total: 100001,
        payers: const [OutingPayer(uid: me, amount: 100001)],
        participants: _people([me, 'santi', 'juli'], fixed: {me: 1}),
      );
      expect(_shares(split), {me: 1, 'santi': 50000, 'juli': 50000});
    });

    test('fixed shares above the total are an issue', () {
      final split = OutingSplitter.split(
        total: 50000,
        payers: const [OutingPayer(uid: me, amount: 50000)],
        participants: _people([me, 'santi'], fixed: {'santi': 60000}),
      );
      expect(split.issues.single, isA<SplitFixedExceedTotal>());
    });

    test('all fixed must add up to the total', () {
      final missing = OutingSplitter.split(
        total: 50000,
        payers: const [OutingPayer(uid: me, amount: 50000)],
        participants: _people(
          [me, 'santi'],
          fixed: {me: 20000, 'santi': 20000},
        ),
      );
      expect(
        missing.issues.single,
        isA<SplitSharesMissing>().having((i) => i.amount, 'amount', 10000),
      );

      final surplus = OutingSplitter.split(
        total: 50000,
        payers: const [OutingPayer(uid: me, amount: 50000)],
        participants: _people(
          [me, 'santi'],
          fixed: {me: 30000, 'santi': 30000},
        ),
      );
      expect(
        surplus.issues.single,
        isA<SplitSharesSurplus>().having((i) => i.amount, 'amount', 10000),
      );
    });

    test('needs 2 participants, or 1 that is not the only payer', () {
      expect(
        OutingSplitter.split(
          total: 1000,
          payers: const [OutingPayer(uid: me, amount: 1000)],
          participants: _people([me]),
        ).issues,
        [isA<SplitTooFewParticipants>()],
      );
      // Paid for someone else without taking part.
      expect(
        OutingSplitter.split(
          total: 1000,
          payers: const [OutingPayer(uid: me, amount: 1000)],
          participants: _people(['santi']),
        ).isValid,
        isTrue,
      );
      expect(
        OutingSplitter.split(
          total: 1000,
          payers: const [OutingPayer(uid: me, amount: 1000)],
          participants: const [],
        ).issues,
        contains(isA<SplitTooFewParticipants>()),
      );
    });

    test('a missing total and payers that do not add up are issues', () {
      expect(
        OutingSplitter.split(
          total: 0,
          payers: const [OutingPayer(uid: me, amount: 0)],
          participants: _people([me, 'santi']),
        ).issues,
        [isA<SplitTotalRequired>()],
      );
      final split = OutingSplitter.split(
        total: 180000,
        payers: const [
          OutingPayer(uid: me, amount: 100000),
          OutingPayer(uid: 'feli', amount: 60000),
        ],
        participants: _people([me, 'feli', 'santi']),
      );
      expect(
        split.issues.single,
        isA<SplitPayersMismatch>().having((i) => i.difference, 'diff', -20000),
      );
    });
  });

  group('OutingSplitter.split with parts', () {
    test('one person with two parts takes double', () {
      final split = OutingSplitter.split(
        total: 60000,
        payers: const [OutingPayer(uid: me, amount: 60000)],
        participants: _people([me, 'a', 'b', 'c', 'd'], units: {'a': 2}),
      );
      expect(split.isValid, isTrue);
      expect(split.equalShare, 10000);
      expect(_shares(split), {
        me: 10000,
        'a': 20000,
        'b': 10000,
        'c': 10000,
        'd': 10000,
      });
      expect(split.participants[1].units, 2);
      expect(split.participants[0].units, 1);
    });

    test('the leftover of the division goes to the payer', () {
      final split = OutingSplitter.split(
        total: 100001,
        payers: const [OutingPayer(uid: me, amount: 100001)],
        participants: _people([me, 'a', 'b', 'c', 'd'], units: {'a': 2}),
      );
      // 100.001 / 6 parts = 16.666, leftover 5.
      expect(split.equalShare, 16666);
      expect(_shares(split), {
        me: 16671,
        'a': 33332,
        'b': 16666,
        'c': 16666,
        'd': 16666,
      });
      expect(_sum(_shares(split).values), 100001);
    });

    test('a fixed share wins over the parts and its units come out as 1', () {
      final split = OutingSplitter.split(
        total: 100000,
        payers: const [OutingPayer(uid: me, amount: 100000)],
        participants: _people(
          [me, 'a', 'b'],
          fixed: {'a': 20000},
          units: {'a': 3, 'b': 2},
        ),
      );
      // Rest 80.000 in 3 parts (me 1, b 2): 26.666 each, leftover 2 to me.
      expect(_shares(split), {me: 26668, 'a': 20000, 'b': 53332});
      expect(split.participants[1].units, 1);
      expect(split.participants[2].units, 2);
    });

    test('with marks: someone without boxes with two parts pays double', () {
      final split = OutingSplitter.split(
        total: 90000,
        payers: const [OutingPayer(uid: me, amount: 90000)],
        participants: _people([me, 'juli', 'nico'], units: {'nico': 2}),
        consumed: const {'juli': 30000},
      );
      // Rest 60.000 over 4 parts: 15.000 each; juli adds what she marked.
      expect(_shares(split), {me: 15000, 'juli': 45000, 'nico': 30000});
    });

    test('with marks: parts of the people with boxes share what is left', () {
      final split = OutingSplitter.split(
        total: 100000,
        payers: const [OutingPayer(uid: me, amount: 100000)],
        participants: _people([me, 'juli'], units: {'juli': 2}),
        consumed: const {'me': 20000, 'juli': 40000},
      );
      // Rest 40.000 in proportion to what each consumed.
      expect(_shares(split), {me: 33333, 'juli': 66667});
    });

    test('a person with two parts owes double', () {
      final split = OutingSplitter.split(
        total: 60000,
        payers: const [OutingPayer(uid: me, amount: 60000)],
        participants: _people([me, 'a', 'b', 'c', 'd'], units: {'a': 2}),
      );
      final debts = OutingSplitter.debtsOf(
        total: 60000,
        payers: const [OutingPayer(uid: me, amount: 60000)],
        participants: split.participants,
      );
      expect(debts.firstWhere((d) => d.debtorUid == 'a').amount, 20000);
      expect(debts.firstWhere((d) => d.debtorUid == 'b').amount, 10000);
    });
  });

  group('OutingSplitter.debtsOf', () {
    test('one payer: everybody else owes them their share', () {
      final debts = OutingSplitter.debtsOf(
        total: 90000,
        payers: const [OutingPayer(uid: me, amount: 90000)],
        participants: const [
          OutingParticipant(uid: me, share: 30000),
          OutingParticipant(uid: 'santi', share: 30000),
          OutingParticipant(uid: 'juli', share: 30000),
        ],
      );
      expect(debts, const [
        OutingDebt(debtorUid: 'santi', creditorUid: me, amount: 30000),
        OutingDebt(debtorUid: 'juli', creditorUid: me, amount: 30000),
      ]);
    });

    test('several payers: in proportion to what each one put', () {
      // Tú 100.000 and Feli 80.000 of 180.000.
      const payers = [
        OutingPayer(uid: me, amount: 100000),
        OutingPayer(uid: 'feli', amount: 80000),
      ];
      final debts = OutingSplitter.debtsOf(
        total: 180000,
        payers: payers,
        participants: const [
          OutingParticipant(uid: me, share: 60000),
          OutingParticipant(uid: 'feli', share: 60000),
          OutingParticipant(uid: 'santi', share: 60000),
        ],
      );
      // Santi: 60.000 × 100/180 = 33.333,3 → 33.333; × 80/180 = 26.666,6
      // → 26.667 (largest remainder), adding up to 60.000 exactly.
      expect(
        debts,
        containsAll(const [
          OutingDebt(debtorUid: 'santi', creditorUid: me, amount: 33333),
          OutingDebt(debtorUid: 'santi', creditorUid: 'feli', amount: 26667),
          OutingDebt(debtorUid: me, creditorUid: 'feli', amount: 26667),
          OutingDebt(debtorUid: 'feli', creditorUid: me, amount: 33333),
        ]),
      );
      expect(debts, hasLength(4));
    });

    test('what each participant owes adds up exactly with odd amounts', () {
      const payers = [
        OutingPayer(uid: 'a', amount: 33337),
        OutingPayer(uid: 'b', amount: 33331),
        OutingPayer(uid: 'c', amount: 33333),
      ];
      const total = 100001;
      final participants = [
        for (final (uid, share) in [('x', 33334), ('y', 33333), ('z', 33334)])
          OutingParticipant(uid: uid, share: share),
      ];
      final debts = OutingSplitter.debtsOf(
        total: total,
        payers: payers,
        participants: participants,
      );
      for (final p in participants) {
        expect(
          _sum(debts.where((d) => d.debtorUid == p.uid).map((d) => d.amount)),
          p.share,
        );
      }
    });

    test('a payer who did not take part is owed everything', () {
      final debts = OutingSplitter.debtsOf(
        total: 40000,
        payers: const [OutingPayer(uid: me, amount: 40000)],
        participants: const [
          OutingParticipant(uid: 'santi', share: 20000),
          OutingParticipant(uid: 'juli', share: 20000),
        ],
      );
      expect(_sum(debts.map((d) => d.amount)), 40000);
    });
  });
}
