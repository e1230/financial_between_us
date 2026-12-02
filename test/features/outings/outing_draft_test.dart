import 'package:financial_between_us/features/outings/domain/group_outing.dart';
import 'package:financial_between_us/features/outings/presentation/outings_metrics.dart';
import 'package:financial_between_us/features/outings/presentation/form/outing_draft.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final base = OutingDraft.newFor(
    'me',
    now: DateTime(2026, 11, 28),
  ).copyWith(checked: ['me', 'a', 'b'], total: () => 90000);

  group('parts of a participant', () {
    test('withUnits clamps to 1..max and 1 drops the entry', () {
      expect(base.unitsOf('a'), 1);
      expect(base.withUnits('a', 2).unitsOf('a'), 2);
      expect(base.withUnits('a', 99).unitsOf('a'), OutingsMetrics.unitsMax);
      expect(base.withUnits('a', 0).units, isEmpty);
      expect(base.withUnits('a', 3).withUnits('a', 1).units, isEmpty);
    });

    test('they change the split', () {
      final split = base.withUnits('a', 2).split(['me', 'a', 'b']);
      // 90.000 in 4 parts.
      expect(split.shareOf('a'), 45000);
      expect(split.shareOf('me'), 22500);
      expect(split.equalShare, 22500);
    });

    test('unchecking drops them', () {
      final next = base.withUnits('a', 2).toggle('a');
      expect(next.units, isEmpty);
      expect(next.toggle('a').unitsOf('a'), 1);
    });

    test('a share set by hand wins over them', () {
      final next = base.withUnits('a', 2).withShare('a', 10000, null);
      expect(next.units, isEmpty);
      expect(next.fixed, {'a': 10000});
    });

    test('"Partes iguales" clears them with the fixed shares', () {
      final custom = base.withUnits('a', 2).withShare('b', 5000, 'nota');
      expect(custom.hasCustomShares, isTrue);
      final equal = custom.equalShares();
      expect(equal.units, isEmpty);
      expect(equal.fixed, isEmpty);
      expect(equal.notes, isEmpty);
      expect(equal.hasCustomShares, isFalse);
    });

    test('parts alone count as custom shares', () {
      expect(base.hasCustomShares, isFalse);
      expect(base.withUnits('a', 2).hasCustomShares, isTrue);
    });

    test('an existing outing gives back its parts', () {
      final outing = GroupOuting(
        id: 'e',
        groupId: 'g',
        name: 'Asado',
        total: 60000,
        date: DateTime(2026, 11, 28),
        createdBy: 'me',
        payers: const [OutingPayer(uid: 'me', amount: 60000)],
        participants: const [
          OutingParticipant(uid: 'me', share: 15000),
          OutingParticipant(uid: 'a', share: 30000, units: 2),
          OutingParticipant(uid: 'b', share: 15000),
        ],
      );
      final draft = OutingDraft.of(outing);
      expect(draft.units, {'a': 2});
      final saved = draft.toOuting(
        id: 'e',
        groupId: 'g',
        createdBy: 'me',
        members: ['me', 'a', 'b'],
      );
      expect(saved.participants.map((p) => p.units), [1, 2, 1]);
    });
  });
}
