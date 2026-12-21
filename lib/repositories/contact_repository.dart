
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:contacts_manager/models/contact.dart';
import 'package:contacts_manager/repositories/contact_repository.dart';
import 'package:contacts_manager/services/contact_api.dart';
import 'package:contacts_manager/services/contact_storage.dart';

class MockContactApi extends Mock implements ContactApi {}

class MockContactStorage extends Mock implements ContactStorage {}

class FakeContactMap extends Fake
    implements Map<String, dynamic> {}

void main() {
  late MockContactApi api;
  late MockContactStorage storage;
  late ContactRepository repository;

  setUpAll(() {
    registerFallbackValue(FakeContactMap());
  });

  setUp(() {
    api = MockContactApi();
    storage = MockContactStorage();
    repository = ContactRepository(api, storage);
  });

  group('Contact Repository Tests', () {
    test('Create contact should save it as pending', () async {
      when(() => storage.addContact(any()))
          .thenAnswer((_) async {});

      final contact = await repository.createContact(
        firstName: 'John',
        lastName: 'Doe',
        email: 'john@example.com',
        phone: '1234567890',
      );

      expect(contact.fullName, 'John Doe');
      expect(contact.syncStatus, 'pending');
      expect(contact.operation, 'create');

      verify(() => storage.addContact(any())).called(1);
    });

    test('Update contact should mark it as pending', () async {
      const contact = Contact(
        id: 10,
        firstName: 'Alex',
        lastName: 'Smith',
        email: 'alex@example.com',
        phone: '9876543210',
        image: '',
      );

      when(() => storage.getContacts())
          .thenAnswer((_) async => []);

      when(() => storage.updateContact(any()))
          .thenAnswer((_) async {});

      await repository.updateContact(contact);

      verify(() => storage.updateContact(any())).called(1);
    });

    test('Delete a locally created contact should remove it', () async {
      when(() => storage.getContacts()).thenAnswer(
        (_) async => [
          {
            'id': -123,
            'firstName': 'John',
            'operation': 'create',
          }
        ],
      );

      when(() => storage.deleteContact('-123'))
          .thenAnswer((_) async {});

      await repository.deleteContact(-123);

      verify(() => storage.deleteContact('-123')).called(1);
    });
  });
}
