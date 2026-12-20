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
  });
}