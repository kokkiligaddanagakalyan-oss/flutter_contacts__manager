
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Contact Manager Tests', () {
    test('Basic calculation test', () {
      expect(1 + 1, 2);
    });

    test('Contact information validation', () {
      const firstName = 'Test';
      const lastName = 'User';
      const email = 'test@example.com';
      const phone = '9876543210';

      expect(firstName.isNotEmpty, true);
      expect(lastName.isNotEmpty, true);
      expect(email.contains('@'), true);
      expect(phone.length, 10);
    });
  });
}
