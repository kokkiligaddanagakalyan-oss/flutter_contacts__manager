
import 'package:flutter_test/flutter_test.dart';
import 'package:contacts_manager/models/contact.dart';

void main() {
  group('Contact Model Tests', () {
    test('Contact should create correct full name', () {
      const contact = Contact(
        id: 1,
        firstName: 'John',
        lastName: 'Doe',
        email: 'john@example.com',
        phone: '1234567890',
        image: '',
      );

      expect(contact.fullName, 'John Doe');
    });

    test('Contact should convert from JSON', () {
      final contact = Contact.fromJson({
        'id': 2,
        'firstName': 'Alex',
        'lastName': 'Smith',
        'email': 'alex@example.com',
        'phone': '9876543210',
        'image': '',
      });

      expect(contact.id, 2);
      expect(contact.fullName, 'Alex Smith');
    });

    test('Contact should convert to JSON', () {
      const contact = Contact(
        id: 3,
        firstName: 'Sam',
        lastName: 'Lee',
        email: 'sam@example.com',
        phone: '1234567890',
        image: '',
      );

      final json = contact.toJson();

      expect(json['id'], 3);
      expect(json['firstName'], 'Sam');
      expect(json['lastName'], 'Lee');
    });

    test('Contact should store pending sync status', () {
      const contact = Contact(
        id: 4,
        firstName: 'Mike',
        lastName: 'Brown',
        email: 'mike@example.com',
        phone: '1234567890',
        image: '',
        syncStatus: 'pending',
        operation: 'create',
      );

      expect(contact.syncStatus, 'pending');
      expect(contact.operation, 'create');
    });

    test('Contact JSON should include pending sync information', () {
      const contact = Contact(
        id: 5,
        firstName: 'Anna',
        lastName: 'Taylor',
        email: 'anna@example.com',
        phone: '1234567890',
        image: '',
        syncStatus: 'pending',
        operation: 'update',
      );

      final json = contact.toJson();

      expect(json['syncStatus'], 'pending');
      expect(json['operation'], 'update');
    });
  });
}
