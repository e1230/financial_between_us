import 'package:financial_between_us/features/outings/data/outing_mapper.dart';
import 'package:financial_between_us/features/outings/domain/group_outing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final outing = GroupOuting(
    id: 'e1',
    groupId: 'g1',
    name: 'Asado',
    total: 90000,
    date: DateTime(2026, 11, 28, 20),
    createdBy: 'me',
    payers: const [OutingPayer(uid: 'me', amount: 90000)],
    participants: const [
      OutingParticipant(uid: 'me', share: 45000),
      OutingParticipant(
        uid: 'juli',
        share: 45000,
        fixed: true,
        note: 'sin carne',
      ),
    ],
    photos: const [
      OutingPhoto(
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

  Map<String, dynamic> stored(GroupOuting e) => {
    ...OutingMapper.content(e),
    OutingFields.createdBy: e.createdBy,
    OutingFields.deleted: false,
  };

  test('photos and their marks go and come back', () {
    final read = OutingMapper.fromFirestore('g1', 'e1', stored(outing))!;
    expect(read.photos, outing.photos);
    expect(read.participants, outing.participants);
  });

  test('parts go and come back, default 1 and only when above 1', () {
    final withUnits = outing.copyWith(
      participants: const [
        OutingParticipant(uid: 'me', share: 30000, units: 2),
        OutingParticipant(uid: 'juli', share: 30000),
        OutingParticipant(uid: 'santi', share: 30000, fixed: true, units: 3),
      ],
    );
    final data = stored(withUnits);
    final written = (data[OutingFields.participants] as List).cast<Map>();
    expect(written[0][OutingFields.units], 2);
    expect(written[1].containsKey(OutingFields.units), isFalse);
    expect(written[2].containsKey(OutingFields.units), isFalse);

    final read = OutingMapper.fromFirestore('g1', 'e1', data)!;
    expect(read.participants[0].units, 2);
    expect(read.participants[1].units, 1);
    expect(read.participants[2].units, 1);
  });

  test('a document without parts, or with invalid ones, reads as 1', () {
    final data = stored(outing);
    final participants = (data[OutingFields.participants] as List).cast<Map>();
    participants[0][OutingFields.units] = 0;
    participants[1][OutingFields.units] = 'two';
    final read = OutingMapper.fromFirestore('g1', 'e1', data)!;
    expect(read.participants.map((p) => p.units), [1, 1]);
  });

  test('invalid marks are dropped', () {
    final data = stored(outing);
    final photo = (data[OutingFields.photos] as List).single as Map;
    photo[OutingFields.photoMarks] = [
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
    final read = OutingMapper.fromFirestore('g1', 'e1', data)!;
    expect(read.photos.single.marks.single.amount, 100);
  });
}
