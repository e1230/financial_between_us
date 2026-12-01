import 'package:financial_between_us/features/events/data/event_mapper.dart';
import 'package:financial_between_us/features/events/domain/group_event.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final event = GroupEvent(
    id: 'e1',
    groupId: 'g1',
    name: 'Asado',
    total: 90000,
    date: DateTime(2026, 11, 28, 20),
    createdBy: 'me',
    payers: const [EventPayer(uid: 'me', amount: 90000)],
    participants: const [
      EventParticipant(uid: 'me', share: 45000),
      EventParticipant(
        uid: 'juli',
        share: 45000,
        fixed: true,
        note: 'sin carne',
      ),
    ],
    photos: const [
      EventPhoto(
        url: 'https://res.cloudinary.com/x/factura.jpg',
        width: 1000,
        height: 1500,
        bytes: 1234,
        marks: [
          PriceMark(
            uid: 'juli',
            left: 0.1,
            top: 0.25,
            width: 0.3,
            height: 0.05,
            amount: 32000,
          ),
          PriceMark(
            uid: 'me',
            left: 0.5,
            top: 0.5,
            width: 0.2,
            height: 0.04,
            amount: 15000,
            source: PriceSource.typed,
          ),
        ],
      ),
    ],
  );

  Map<String, dynamic> stored(GroupEvent e) => {
    ...EventMapper.content(e),
    EventFields.createdBy: e.createdBy,
    EventFields.deleted: false,
  };

  test('photos and their marks go and come back', () {
    final read = EventMapper.fromFirestore('g1', 'e1', stored(event))!;
    expect(read.photos, event.photos);
    expect(read.participants, event.participants);
  });

  test('parts go and come back, default 1 and only when above 1', () {
    final withUnits = event.copyWith(
      participants: const [
        EventParticipant(uid: 'me', share: 30000, units: 2),
        EventParticipant(uid: 'juli', share: 30000),
        EventParticipant(uid: 'santi', share: 30000, fixed: true, units: 3),
      ],
    );
    final data = stored(withUnits);
    final written = (data[EventFields.participants] as List).cast<Map>();
    expect(written[0][EventFields.units], 2);
    expect(written[1].containsKey(EventFields.units), isFalse);
    expect(written[2].containsKey(EventFields.units), isFalse);

    final read = EventMapper.fromFirestore('g1', 'e1', data)!;
    expect(read.participants[0].units, 2);
    expect(read.participants[1].units, 1);
    expect(read.participants[2].units, 1);
  });

  test('a document without parts, or with invalid ones, reads as 1', () {
    final data = stored(event);
    final participants = (data[EventFields.participants] as List).cast<Map>();
    participants[0][EventFields.units] = 0;
    participants[1][EventFields.units] = 'two';
    final read = EventMapper.fromFirestore('g1', 'e1', data)!;
    expect(read.participants.map((p) => p.units), [1, 1]);
  });

  test('invalid marks are dropped', () {
    final data = stored(event);
    final photo = (data[EventFields.photos] as List).single as Map;
    photo[EventFields.photoMarks] = [
      {
        'uid': 'juli',
        'left': 1.5,
        'top': 0,
        'width': 0.1,
        'height': 0.1,
        'amount': 1,
      },
      {
        'uid': '',
        'left': 0,
        'top': 0,
        'width': 0.1,
        'height': 0.1,
        'amount': 1,
      },
      {
        'uid': 'me',
        'left': 0,
        'top': 0,
        'width': 0.1,
        'height': 0.1,
        'amount': 0,
      },
      {
        'uid': 'me',
        'left': 0,
        'top': 0,
        'width': 0.1,
        'height': 0.1,
        'amount': 100,
      },
    ];
    final read = EventMapper.fromFirestore('g1', 'e1', data)!;
    expect(read.photos.single.marks.single.amount, 100);
  });
}
