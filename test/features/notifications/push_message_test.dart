import 'package:financial_between_us/features/balances/domain/ledger_movement.dart';
import 'package:financial_between_us/features/notifications/domain/push_message.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/notification_fakes.dart';

void main() {
  test('parses a movement and keeps its data', () {
    final message = PushMessage.parse(movementData());
    expect(message, isA<MovementPush>());
    final m = message! as MovementPush;
    expect(m.kind, MovementPushKind.created);
    expect(m.movementType, LedgerMovementType.payment);
    expect(m.amount, 48500);
    expect(m.actorIsDebtor, isTrue);
    expect(m.canAnswer, isTrue);
    expect(m.key, 'movement_m1');
    expect(PushMessage.parse(m.toData())?.toData(), m.toData());
  });

  test('parses the reason of a rejection', () {
    final m =
        PushMessage.parse(
              movementData({
                'type': 'movement.rejected',
                'rejectReason': 'wrong_amount',
              }),
            )!
            as MovementPush;
    expect(m.rejectReason, RejectReason.wrongAmount);
    expect(m.canAnswer, isFalse);
  });

  test('parses a closed event with what the recipient owes and is owed', () {
    final data = {
      'type': 'event.closed',
      'groupId': 'g1',
      'groupName': 'Viernes',
      'actorUid': 'ana',
      'actorName': 'Ana',
      'recipientUid': 'beto',
      'eventId': 'ev1',
      'eventName': 'Viaje',
      'owe': '220000',
      'owed': '15000',
      'version': '2',
    };
    final m = PushMessage.parse(data)! as EventClosedPush;
    expect(m.eventId, 'ev1');
    expect(m.owe, 220000);
    expect(m.owed, 15000);
    expect(m.version, 2);
    expect(m.key, 'event_ev1_v2');
    expect(PushMessage.parse(m.toData())?.toData(), m.toData());
    // Without numbers it is still a notification, with zeroes.
    final bare = {...data}
      ..remove('owe')
      ..remove('owed')
      ..remove('version');
    final b = PushMessage.parse(bare)! as EventClosedPush;
    expect([b.owe, b.owed, b.version], [0, 0, 1]);
  });

  test('parses a created event and a section added to one', () {
    final base = {
      'groupId': 'g1',
      'groupName': 'Viernes',
      'actorUid': 'ana',
      'actorName': 'Ana',
      'recipientUid': 'beto',
      'eventId': 'ev1',
      'eventName': 'Viaje',
    };
    final created =
        PushMessage.parse({...base, 'type': 'event.created'})!
            as EventCreatedPush;
    expect(created.eventId, 'ev1');
    expect(created.eventName, 'Viaje');
    expect(created.key, 'event_created_ev1');
    expect(PushMessage.parse(created.toData())?.toData(), created.toData());
    expect(
      PushMessage.parse({...base, 'type': 'event.created', 'eventId': ''}),
      isNull,
    );

    final section = {
      ...base,
      'type': 'event.section_added',
      'sectionId': 's1',
      'sectionName': 'Hospedaje',
      'share': '100000',
      'paid': '300000',
    };
    final added = PushMessage.parse(section)! as EventSectionAddedPush;
    expect(added.sectionId, 's1');
    expect(added.sectionName, 'Hospedaje');
    expect(added.share, 100000);
    expect(added.paid, 300000);
    expect(added.key, 'event_section_s1');
    expect(PushMessage.parse(added.toData())?.toData(), added.toData());
    // Without numbers it is still a notification, with zeroes.
    final bare = {...section}
      ..remove('share')
      ..remove('paid');
    final b = PushMessage.parse(bare)! as EventSectionAddedPush;
    expect([b.share, b.paid], [0, 0]);
    expect(PushMessage.parse({...section, 'sectionId': ''}), isNull);
  });

  test('parses a member event', () {
    final m =
        PushMessage.parse({
              'type': 'member.removed',
              'groupId': 'g1',
              'groupName': 'Viernes',
              'actorUid': 'ana',
              'actorName': 'Ana',
              'recipientUid': 'caro',
              'memberUid': 'caro',
              'memberName': 'Carolina',
            })!
            as MemberPush;
    expect(m.kind, MemberPushKind.removed);
    expect(m.isAboutRecipient, isTrue);
    expect(m.key, 'member_g1_caro');
  });

  test('ignores data that is not a valid notification', () {
    expect(PushMessage.parse(const {}), isNull);
    expect(PushMessage.parse(movementData({'type': 'outing.created'})), isNull);
    expect(PushMessage.parse(movementData({'recipientUid': ''})), isNull);
    expect(PushMessage.parse(movementData({'amount': '12.5'})), isNull);
    expect(PushMessage.parse(movementData({'movementType': 'gift'})), isNull);
    expect(
      PushMessage.parse({
        ...movementData(),
        'type': 'member.joined',
        'memberUid': null,
      }),
      isNull,
    );
  });
}
