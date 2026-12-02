import 'package:financial_between_us/features/balances/domain/ledger_movement.dart';
import 'package:financial_between_us/features/contacts/domain/contact_party.dart';
import 'package:financial_between_us/features/outings/data/outing_mapper.dart';
import 'package:financial_between_us/features/outings/domain/outing_debt_state.dart';
import 'package:financial_between_us/features/outings/domain/outing_edit_plan.dart';
import 'package:financial_between_us/features/outings/domain/outing_splitter.dart';
import 'package:financial_between_us/features/outings/domain/group_outing.dart';
import 'package:financial_between_us/features/outings/domain/bill_draft.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/ledger_builders.dart';

/// Guests: people without an account (contacts of the author) who take
/// part in the split but owe nothing in the group.
void main() {
  final carlos = ContactParty.idOf('carlos');
  final guest = DraftGuest(
    uid: carlos,
    name: 'Tío Carlos',
    colorValue: 0xFFFF8A65,
  );
  final date = DateTime(2026, 11, 28, 20);

  test('a guest takes an equal part but owes nothing', () {
    final split = OutingSplitter.split(
      total: 90000,
      payers: const [OutingPayer(uid: 'me', amount: 90000)],
      participants: [
        const SplitParticipant(uid: 'me'),
        const SplitParticipant(uid: 'juli'),
        SplitParticipant(uid: carlos),
      ],
    );
    expect(split.isValid, isTrue);
    expect(split.shareOf(carlos), 30000);

    final debts = OutingSplitter.debtsOf(
      total: 90000,
      payers: const [OutingPayer(uid: 'me', amount: 90000)],
      participants: split.participants,
    );
    expect(debts, const [
      OutingDebt(debtorUid: 'juli', creditorUid: 'me', amount: 30000),
    ]);
  });

  test('the payer and one guest are enough for an outing', () {
    final split = OutingSplitter.split(
      total: 40000,
      payers: const [OutingPayer(uid: 'me', amount: 40000)],
      participants: [
        const SplitParticipant(uid: 'me'),
        SplitParticipant(uid: carlos),
      ],
    );
    expect(split.isValid, isTrue);
    expect(
      OutingSplitter.debtsOf(
        total: 40000,
        payers: const [OutingPayer(uid: 'me', amount: 40000)],
        participants: split.participants,
      ),
      isEmpty,
    );
  });

  group('BillDraft', () {
    final draft = BillDraft.newFor(
      payer: 'me',
      checked: ['me'],
      date: date,
    ).copyWith(name: 'Asado', total: () => 90000, checked: ['me', 'juli']);

    test('a guest added takes part and keeps their name in the outing', () {
      final withGuest = draft.addGuest(guest);
      expect(withGuest.isChecked(carlos), isTrue);
      expect(withGuest.addGuest(guest).guests, hasLength(1));

      final outing = withGuest.toOuting(
        id: '',
        groupId: 'g1',
        createdBy: 'me',
        members: const ['me', 'juli'],
      );
      final p = outing.participants.last;
      expect(p.uid, carlos);
      expect(p.isGuest, isTrue);
      expect(p.name, 'Tío Carlos');
      expect(p.colorValue, 0xFFFF8A65);
      expect(outing.memberUids, ['me', 'juli']);
      expect(outing.peopleCount, 3);
      expect(outing.guests, [p]);
    });

    test('removing a guest drops their share set by hand', () {
      final withShare = draft
          .addGuest(guest)
          .withShare(carlos, 10000, 'solo postre');
      final removed = withShare.toggle(carlos);
      expect(removed.guests, isEmpty);
      expect(removed.isChecked(carlos), isFalse);
      expect(removed.fixed.containsKey(carlos), isFalse);
      expect(removed.notes.containsKey(carlos), isFalse);
    });

    test('an edited outing brings its guests back', () {
      final outing = draft
          .addGuest(guest)
          .toOuting(
            id: 'e1',
            groupId: 'g1',
            createdBy: 'me',
            members: const ['me', 'juli'],
          );
      final again = BillDraft.of(outing);
      expect(again.guests.single.name, 'Tío Carlos');
      expect(again.isChecked(carlos), isTrue);
      expect(again.guestProfiles[carlos]?.displayName, 'Tío Carlos');
    });
  });

  test('the mapper stores the name and color only for guests', () {
    final outing = GroupOuting(
      id: 'e1',
      groupId: 'g1',
      name: 'Asado',
      total: 90000,
      date: date,
      createdBy: 'me',
      payers: const [OutingPayer(uid: 'me', amount: 90000)],
      participants: [
        const OutingParticipant(uid: 'me', share: 45000),
        OutingParticipant(
          uid: carlos,
          share: 45000,
          name: 'Tío Carlos',
          colorValue: 0xFFFF8A65,
        ),
      ],
    );
    final content = OutingMapper.content(outing);
    final participants = content[OutingFields.participants]! as List;
    expect(
      (participants.first as Map).containsKey(OutingFields.guestName),
      false,
    );
    expect((participants.last as Map)[OutingFields.guestName], 'Tío Carlos');
    expect((participants.last as Map)[OutingFields.guestColor], '#FF8A65');
    expect(content[OutingFields.memberUids], ['me']);

    final read = OutingMapper.fromFirestore('g1', 'e1', {
      ...content,
      OutingFields.createdBy: 'me',
    });
    expect(read?.participants, outing.participants);
  });

  test('adding a guest to an outing lowers the debts and adds none', () {
    final old = debtOf(
      'd1',
      'juli',
      'me',
      45000,
      day: 22,
      kind: DebtKind.outing,
      outingId: 'e1',
      createdBy: 'me',
    );
    const payers = [OutingPayer(uid: 'me', amount: 90000)];
    final split = OutingSplitter.split(
      total: 90000,
      payers: payers,
      participants: [
        const SplitParticipant(uid: 'me'),
        const SplitParticipant(uid: 'juli'),
        SplitParticipant(uid: carlos),
      ],
    );
    final plan = OutingEditPlan.of(
      states: outingDebtStates(debts: [old], movements: [old]),
      target: OutingSplitter.debtsOf(
        total: 90000,
        payers: payers,
        participants: split.participants,
      ),
      author: 'me',
    );
    expect(plan.toDelete, [old]);
    expect(plan.toCreate, const [
      OutingDebt(debtorUid: 'juli', creditorUid: 'me', amount: 30000),
    ]);
  });
}
