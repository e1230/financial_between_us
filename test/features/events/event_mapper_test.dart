import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:financial_between_us/features/balances/domain/debt.dart';
import 'package:financial_between_us/features/balances/domain/ledger_movement.dart';
import 'package:financial_between_us/features/events/data/event_mapper.dart';
import 'package:financial_between_us/features/events/domain/group_event.dart';
import 'package:financial_between_us/features/outings/domain/group_outing.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/events_fakes.dart';

void main() {
  final event = leyvaEvent().copyWith(
    photos: const [
      OutingPhoto(url: 'https://res.cloudinary.com/x/portada.jpg', width: 800),
    ],
  );

  Map<String, dynamic> stored(GroupEvent e) => {
    ...EventMapper.content(e),
    EventFields.status: e.status.wire,
    EventFields.settlementVersion: e.settlementVersion,
    EventFields.settlement: EventMapper.settlementToWire(e.settlement),
    EventFields.createdBy: e.createdBy,
    EventFields.deleted: false,
  };

  test('an event goes and comes back', () {
    final read = EventMapper.fromFirestore('low-iq', 'leyva', stored(event))!;
    expect(read.name, event.name);
    expect(read.dateFrom, event.dateFrom);
    expect(read.dateTo, event.dateTo);
    expect(read.participantUids, event.participantUids);
    expect(read.photos, event.photos);
    expect(read.status, EventStatus.open);
    expect(read.settlementVersion, 0);
    expect(read.createdBy, event.createdBy);
  });

  test('a document without dateFrom is an old outing: ignored', () {
    final data = stored(event)..remove(EventFields.dateFrom);
    expect(EventMapper.fromFirestore('low-iq', 'old', data), isNull);
    // Neither is a document without name or author.
    expect(
      EventMapper.fromFirestore('low-iq', 'x', {
        ...stored(event),
        EventFields.name: 3,
      }),
      isNull,
    );
  });

  test('a new event is open, never closed and not deleted', () {
    final data = EventMapper.create(event);
    expect(data[EventFields.status], 'open');
    expect(data[EventFields.settlementVersion], 0);
    expect(data[EventFields.deleted], false);
    expect(data[EventFields.createdBy], 'me');
    expect(data.containsKey(EventFields.closedAt), isFalse);
    expect(data.containsKey(EventFields.settlement), isFalse);
  });

  test('closing writes the status, the version and the settlement', () {
    final settlement = [
      const SettlementTransfer(
        from: 'santi',
        to: 'me',
        amount: 220000,
        movementId: 'm1',
      ),
    ];
    final data = EventMapper.close(
      uid: 'me',
      version: 2,
      settlement: settlement,
    );
    expect(data[EventFields.status], 'closed');
    expect(data[EventFields.closedBy], 'me');
    expect(data[EventFields.settlementVersion], 2);
    expect(data[EventFields.settlement], [
      {'from': 'santi', 'to': 'me', 'amount': 220000, 'movementId': 'm1'},
    ]);
    final read = EventMapper.fromFirestore('low-iq', 'leyva', {
      ...stored(event),
      ...data,
      EventFields.closedAt: Timestamp.fromDate(DateTime(2026, 12, 1)),
    })!;
    expect(read.isClosed, isTrue);
    expect(read.settlement, settlement);
    expect(read.settlementVersion, 2);
    expect(read.closedBy, 'me');
  });

  test('reopening only changes the status', () {
    expect(EventMapper.reopen().keys, {
      EventFields.status,
      EventFields.updatedAt,
    });
  });

  test('a section goes and comes back with its guests and photos', () {
    final section = leyvaSections().last.copyWith(
      participants: [
        ...leyvaSections().last.participants,
        const OutingParticipant(
          uid: 'contact:c1',
          share: 0,
          name: 'Tía Marta',
          colorValue: 0xFFFF7A7A,
        ),
      ],
      photos: const [
        OutingPhoto(
          url: 'https://res.cloudinary.com/x/factura.jpg',
          marks: [
            PriceMark(
              uid: 'santi',
              left: 0.1,
              top: 0.1,
              width: 0.2,
              height: 0.05,
              amount: 55000,
            ),
          ],
        ),
      ],
    );
    final data = {
      ...EventMapper.sectionContent(section),
      SectionFields.createdBy: section.createdBy,
      SectionFields.deleted: false,
    };
    final read = EventMapper.sectionFromFirestore(
      'low-iq',
      'leyva',
      's-cena',
      data,
    )!;
    expect(read.name, 'Cena del sábado');
    expect(read.total, 330000);
    expect(read.order, 3);
    expect(read.payers, section.payers);
    expect(read.participants, section.participants);
    expect(read.photos, section.photos);
    expect(read.guests.single.name, 'Tía Marta');
  });

  test('a debt of the settlement links back to its event', () {
    final debt = EventMapper.debtOf(
      event,
      const Debt(fromUid: 'santi', toUid: 'me', amount: 220000),
      'me',
    );
    expect(debt.type, LedgerMovementType.debt);
    expect(debt.kind, DebtKind.event);
    expect(debt.eventId, 'leyva');
    expect(debt.eventName, 'Viaje a Villa de Leyva');
    expect(debt.concept, 'Evento · Viaje a Villa de Leyva');
    expect(debt.createdBy, 'me');
    expect(debt.debtorUid, 'santi');
    expect(debt.creditorUid, 'me');
  });
}
