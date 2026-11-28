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
