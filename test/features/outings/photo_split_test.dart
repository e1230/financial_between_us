import 'package:financial_between_us/features/outings/domain/outing_splitter.dart';
import 'package:financial_between_us/features/outings/domain/group_outing.dart';
import 'package:financial_between_us/features/outings/domain/photo_marks.dart';
import 'package:flutter_test/flutter_test.dart';

PriceMark _mark(String uid, int amount) => PriceMark(
  uid: uid,
  left: 0.1,
  top: 0.1,
  width: 0.2,
  height: 0.05,
  amount: amount,
);

Map<String, int> _shares(OutingSplit split) => {
  for (final p in split.participants) p.uid: p.share,
};

int _sum(Map<String, int> m) => m.values.fold(0, (a, b) => a + b);

OutingSplit _split(
  int total,
  List<String> people,
  Map<String, int> consumed, {
  Map<String, int> fixed = const {},
}) => OutingSplitter.split(
  total: total,
  payers: [OutingPayer(uid: 'me', amount: total)],
  participants: [
    for (final uid in people)
      SplitParticipant(uid: uid, fixedShare: fixed[uid]),
  ],
  consumed: consumed,
);

void main() {
  group('marks on the photos', () {
    test('consumed per person across photos', () {
      final photos = [
        OutingPhoto(
          url: 'a',
          marks: [_mark('juli', 20000), _mark('me', 30000)],
        ),
        OutingPhoto(url: 'b', marks: [_mark('juli', 12000)]),
      ];
      expect(consumedByPerson(photos), {'juli': 32000, 'me': 30000});
      expect(marksCountByPerson(photos), {'juli': 2, 'me': 1});
      expect(markedTotal(photos), 62000);
    });

    test('everybody marked: the rest (tip) in proportion', () {
      // 100.000 consumed + 10 % tip.
      final split = _split(
        110000,
        ['me', 'juli', 'santi'],
        {'me': 50000, 'juli': 30000, 'santi': 20000},
      );
      expect(split.isValid, isTrue);
      expect(_shares(split), {'me': 55000, 'juli': 33000, 'santi': 22000});
    });

    test('someone without marks pays an equal part of the rest', () {
      // Rest 30.000 among 3 people: 10.000 each; Nico has no boxes and pays
      // 10.000; the other 20.000 follow what me (40k) and juli (20k) ate.
      final split = _split(
        90000,
        ['me', 'juli', 'nico'],
        {'me': 40000, 'juli': 20000},
      );
      expect(_shares(split), {'me': 53333, 'juli': 26667, 'nico': 10000});
      expect(_sum(_shares(split)), 90000);
    });

    test('a share fixed by hand wins over the marks', () {
      final split = _split(
        100000,
        ['me', 'juli', 'santi'],
        {'me': 40000, 'juli': 40000},
        fixed: {'santi': 10000},
      );
      // Rest 100.000 − 10.000 − 80.000 = 10.000, half each.
      expect(_shares(split), {'me': 45000, 'juli': 45000, 'santi': 10000});
    });

    test('marks above the total are an issue', () {
      final split = _split(50000, ['me', 'juli'], {'me': 40000, 'juli': 20000});
      expect(
        split.issues.single,
        isA<SplitMarksExceedTotal>().having((i) => i.amount, 'amount', 10000),
      );
    });

    test('no peso is lost with odd amounts', () {
      final split = _split(
        100001,
        ['me', 'juli', 'santi', 'nico'],
        {'me': 33333, 'juli': 11111, 'santi': 7},
      );
      expect(_sum(_shares(split)), 100001);
    });

    test('without marks it is still equal parts', () {
      final split = _split(90000, ['me', 'juli', 'nico'], const {});
      expect(_shares(split), {'me': 30000, 'juli': 30000, 'nico': 30000});
      expect(split.equalShare, 30000);
    });
  });
}
