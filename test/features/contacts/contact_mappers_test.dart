import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:financial_between_us/features/balances/data/movement_mapper.dart';
import 'package:financial_between_us/features/balances/domain/ledger_movement.dart';
import 'package:financial_between_us/features/contacts/data/contact_mapper.dart';
import 'package:financial_between_us/features/contacts/data/contact_movement_mapper.dart';
import 'package:financial_between_us/features/contacts/domain/contact.dart';
import 'package:financial_between_us/features/contacts/domain/contact_party.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final date = DateTime(2026, 11, 28, 20);

  group('ContactMapper', () {
    test('a contact reads back the same, with its color as #RRGGBB', () {
      const contact = ExternalContact(
        id: 'c1',
        name: ' Tío Carlos ',
        colorValue: 0xFFFF8A65,
      );
      final data = ContactMapper.create(contact)
        ..[ContactFields.createdAt] = Timestamp.fromDate(date)
        ..[ContactFields.updatedAt] = Timestamp.fromDate(date);
      expect(data[ContactFields.color], '#FF8A65');
      expect(data[ContactFields.deletedAt], isNull);
      expect(
        ContactMapper.fromFirestore('c1', data),
        contact.copyWith(name: 'Tío Carlos', createdAt: date, updatedAt: date),
      );
    });

    test('a broken document falls back to safe values', () {
      final read = ContactMapper.fromFirestore('c1', {'color': 'red'});
      expect(read.name, isEmpty);
      expect(read.colorValue, 0xFF28DE4B);
      expect(read.isDeleted, isFalse);
    });

    test('the catalog is sorted by name, case aside', () {
      final sorted = sortContacts(const [
        ExternalContact(id: '1', name: 'laura'),
        ExternalContact(id: '2', name: 'Ana'),
        ExternalContact(id: '3', name: 'Carlos'),
      ]);
      expect([for (final c in sorted) c.name], ['Ana', 'Carlos', 'laura']);
    });
  });

  group('ContactMovementMapper', () {
    final contact = ContactParty.idOf('c1');

    test('a debt reads back as a movement of the contacts ledger', () {
      final debt = LedgerMovement(
        id: 'd1',
        groupId: ContactLedger.id,
        type: LedgerMovementType.debt,
        debtorUid: contact,
        creditorUid: 'me',
        amount: 32000,
        outingId: 'e1',
        outingName: 'Asado',
        concept: 'Asado',
        date: date,
        createdBy: 'me',
      );
      final data = ContactMovementMapper.create(debt)
        ..[MovementFields.createdAt] = Timestamp.fromDate(date);
      expect(data[ContactMovementFields.contactId], 'c1');
      expect(data[MovementFields.kind], 'direct');
      expect(data[MovementFields.status], 'active');
      // Only the owner reads them: no query fields, nobody to mark as seen.
      expect(data.containsKey(MovementFields.participants), isFalse);
      expect(data.containsKey(MovementFields.pairKey), isFalse);
      expect(data.containsKey(MovementFields.seenBy), isFalse);

      final read = ContactMovementMapper.fromFirestore('d1', data);
      expect(read, debt.copyWith(createdAt: date));
      expect(read!.canReject('me'), isFalse);
      expect(read.canDelete('me'), isTrue);
      expect(read.isNewFor('me'), isFalse);
    });

    test('a payment keeps what it settles', () {
      final payment = LedgerMovement(
        id: 'p1',
        groupId: ContactLedger.id,
        type: LedgerMovementType.payment,
        debtorUid: 'me',
        creditorUid: contact,
        amount: 10000,
        appliedTo: const [PaymentApplication(targetId: 'd2', amount: 10000)],
        date: date,
        createdBy: 'me',
      );
      final data = ContactMovementMapper.create(payment);
      expect(data.containsKey(MovementFields.kind), isFalse);
      final read = ContactMovementMapper.fromFirestore('p1', data);
      expect(read?.appliedTo, payment.appliedTo);
    });

    test('a document whose parties do not match its contact is ignored', () {
      final data = {
        MovementFields.type: 'debt',
        MovementFields.debtorUid: ContactParty.idOf('other'),
        MovementFields.creditorUid: 'me',
        MovementFields.amount: 1000,
        MovementFields.date: Timestamp.fromDate(date),
        ContactMovementFields.contactId: 'c1',
      };
      expect(ContactMovementMapper.fromFirestore('x', data), isNull);
    });
  });
}
