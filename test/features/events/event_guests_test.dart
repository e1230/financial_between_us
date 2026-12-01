import 'package:financial_between_us/features/balances/domain/ledger_movement.dart';
import 'package:financial_between_us/features/contacts/domain/contact_party.dart';
import 'package:financial_between_us/features/events/data/event_mapper.dart';
import 'package:financial_between_us/features/events/domain/event_debt_state.dart';
import 'package:financial_between_us/features/events/domain/event_edit_plan.dart';
import 'package:financial_between_us/features/events/domain/event_splitter.dart';
import 'package:financial_between_us/features/events/domain/group_event.dart';
import 'package:financial_between_us/features/events/presentation/form/event_draft.dart';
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
    final split = EventSplitter.split(
      total: 90000,
      payers: const [EventPayer(uid: 'me', amount: 90000)],
      participants: [
        const SplitParticipant(uid: 'me'),
        const SplitParticipant(uid: 'juli'),
        SplitParticipant(uid: carlos),
      ],
    );
    expect(split.isValid, isTrue);
    expect(split.shareOf(carlos), 30000);

    final debts = EventSplitter.debtsOf(
      total: 90000,
      payers: const [EventPayer(uid: 'me', amount: 90000)],
      participants: split.participants,
    );
    expect(debts, const [
      EventDebt(debtorUid: 'juli', creditorUid: 'me', amount: 30000),
    ]);
  });

  test('the payer and one guest are enough for an event', () {
    final split = EventSplitter.split(
      total: 40000,
      payers: const [EventPayer(uid: 'me', amount: 40000)],
      participants: [
        const SplitParticipant(uid: 'me'),
        SplitParticipant(uid: carlos),
      ],
    );
    expect(split.isValid, isTrue);
    expect(
      EventSplitter.debtsOf(
        total: 40000,
        payers: const [EventPayer(uid: 'me', amount: 40000)],
        participants: split.participants,
      ),
      isEmpty,
    );
  });

  group('EventDraft', () {
    final draft = EventDraft.newFor(
      'me',
      now: date,
    ).copyWith(name: 'Asado', total: () => 90000, checked: ['me', 'juli']);

    test('a guest added takes part and keeps their name in the event', () {
      final withGuest = draft.addGuest(guest);
      expect(withGuest.isChecked(carlos), isTrue);
      expect(withGuest.addGuest(guest).guests, hasLength(1));

      final event = withGuest.toEvent(
        id: '',
        groupId: 'g1',
        createdBy: 'me',
        members: const ['me', 'juli'],
      );
      final p = event.participants.last;
      expect(p.uid, carlos);
      expect(p.isGuest, isTrue);
      expect(p.name, 'Tío Carlos');
      expect(p.colorValue, 0xFFFF8A65);
      expect(event.memberUids, ['me', 'juli']);
      expect(event.peopleCount, 3);
      expect(event.guests, [p]);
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

    test('an edited event brings its guests back', () {
      final event = draft
          .addGuest(guest)
          .toEvent(
            id: 'e1',
            groupId: 'g1',
            createdBy: 'me',
            members: const ['me', 'juli'],
          );
      final again = EventDraft.of(event);
      expect(again.guests.single.name, 'Tío Carlos');
      expect(again.isChecked(carlos), isTrue);
      expect(again.guestProfiles[carlos]?.displayName, 'Tío Carlos');
    });
  });

  test('the mapper stores the name and color only for guests', () {
    final event = GroupEvent(
      id: 'e1',
      groupId: 'g1',
      name: 'Asado',
      total: 90000,
      date: date,
      createdBy: 'me',
      payers: const [EventPayer(uid: 'me', amount: 90000)],
      participants: [
        const EventParticipant(uid: 'me', share: 45000),
        EventParticipant(
          uid: carlos,
          share: 45000,
          name: 'Tío Carlos',
          colorValue: 0xFFFF8A65,
        ),
      ],
    );
    final content = EventMapper.content(event);
    final participants = content[EventFields.participants]! as List;
    expect(
      (participants.first as Map).containsKey(EventFields.guestName),
      false,
    );
    expect((participants.last as Map)[EventFields.guestName], 'Tío Carlos');
    expect((participants.last as Map)[EventFields.guestColor], '#FF8A65');
    expect(content[EventFields.memberUids], ['me']);

    final read = EventMapper.fromFirestore('g1', 'e1', {
      ...content,
      EventFields.createdBy: 'me',
    });
    expect(read?.participants, event.participants);
  });

  test('adding a guest to an event lowers the debts and adds none', () {
    final old = debtOf(
      'd1',
      'juli',
      'me',
      45000,
      day: 22,
      kind: DebtKind.event,
      eventId: 'e1',
      createdBy: 'me',
    );
    const payers = [EventPayer(uid: 'me', amount: 90000)];
    final split = EventSplitter.split(
      total: 90000,
      payers: payers,
      participants: [
        const SplitParticipant(uid: 'me'),
        const SplitParticipant(uid: 'juli'),
        SplitParticipant(uid: carlos),
      ],
    );
    final plan = EventEditPlan.of(
      states: eventDebtStates(debts: [old], movements: [old]),
      target: EventSplitter.debtsOf(
        total: 90000,
        payers: payers,
        participants: split.participants,
      ),
      author: 'me',
    );
    expect(plan.toDelete, [old]);
    expect(plan.toCreate, const [
      EventDebt(debtorUid: 'juli', creditorUid: 'me', amount: 30000),
    ]);
  });
}
