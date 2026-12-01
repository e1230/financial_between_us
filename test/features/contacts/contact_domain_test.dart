import 'package:financial_between_us/features/contacts/domain/contact.dart';
import 'package:financial_between_us/features/contacts/domain/contact_party.dart';
import 'package:financial_between_us/features/contacts/domain/contact_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ContactParty', () {
    test('a contact id round-trips and is never a user', () {
      final id = ContactParty.idOf('abc');
      expect(id, 'contact:abc');
      expect(ContactParty.isContact(id), isTrue);
      expect(ContactParty.contactIdOf(id), 'abc');
      expect(ContactParty.isContact('Xy9uidFirebase'), isFalse);
      expect(ContactParty.contactIdOf('Xy9uidFirebase'), isNull);
    });

    test('a contact is drawn like a user without a nickname', () {
      const contact = ExternalContact(
        id: 'c1',
        name: 'Tío Carlos',
        colorValue: 0xFFFF8A65,
      );
      final profile = contact.asProfile;
      expect(profile.uid, 'contact:c1');
      expect(profile.displayName, 'Tío Carlos');
      expect(profile.nickname, isEmpty);
      expect(profile.colorValue, 0xFFFF8A65);
      expect(profile.initial, 'T');
    });

    test('the contacts ledger is never a real group', () {
      expect(ContactLedger.isContacts(ContactLedger.id), isTrue);
      expect(ContactLedger.isContacts('low-iq'), isFalse);
    });
  });

  group('ContactValidators', () {
    const carlos = ExternalContact(id: 'c1', name: 'Tío  Carlos');

    test('names need 2 to 40 characters', () {
      expect(ContactValidators.name('  '), ContactNameIssue.required);
      expect(ContactValidators.name('A'), ContactNameIssue.tooShort);
      expect(ContactValidators.name('A' * 41), ContactNameIssue.tooLong);
      expect(ContactValidators.name(' Ana '), isNull);
    });

    test('a repeated name is caught, case and spaces aside', () {
      expect(
        ContactValidators.name('tío carlos', others: [carlos]),
        ContactNameIssue.duplicate,
      );
      expect(ContactValidators.name('Carlos', others: [carlos]), isNull);
    });

    test('the catalog has a soft limit', () {
      expect(ContactValidators.canAdd(ContactValidators.maxContacts - 1), true);
      expect(ContactValidators.canAdd(ContactValidators.maxContacts), false);
    });

    test('only a contact with nothing pending is deleted', () {
      expect(ContactValidators.canDelete(0), isTrue);
      expect(ContactValidators.canDelete(5000), isFalse);
      expect(ContactValidators.canDelete(-5000), isFalse);
    });
  });
}
