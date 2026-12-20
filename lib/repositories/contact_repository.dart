import 'package:uuid/uuid.dart';

import '../models/contact.dart';
import '../services/contact_api.dart';
import '../services/contact_storage.dart';

class ContactRepository {
  final ContactApi api;
  final ContactStorage storage;

  final Uuid _uuid = const Uuid();

  ContactRepository(this.api, this.storage);

  Future<List<Contact>> fetchContacts({
    int limit = 20,
    int skip = 0,
  }) async {
    try {
      final data = await api.fetchContacts(
        limit: limit,
        skip: skip,
      );

      final contacts = data
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      await storage.saveContacts(contacts);

      return contacts.map(Contact.fromJson).toList();
    } catch (e) {
      final cached = storage.getContacts();
      final page = cached.skip(skip).take(limit).toList();

      if (page.isNotEmpty) {
        return page.map(Contact.fromJson).toList();
      }

      rethrow;
    }
  }

  Future<List<Contact>> searchContacts(String query) async {
    final search = query.toLowerCase().trim();

    if (search.isEmpty) return fetchContacts();

    try {
      final data = await api.searchContacts(search);

      final contacts = data
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      await storage.saveContacts(contacts);

      return contacts.map(Contact.fromJson).toList();
    } catch (e) {
      return storage
          .getContacts()
          .map(Contact.fromJson)
          .where((contact) =>
              contact.fullName.toLowerCase().contains(search) ||
              contact.email.toLowerCase().contains(search))
          .toList();
    }
  }

  Future<Contact> createContact({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
  }) async {
    final contact = Contact(
      id: -DateTime.now().microsecondsSinceEpoch,
      firstName: firstName,
      lastName: lastName,
      email: email,
      phone: phone,
      image: '',
    );

    await storage.addContact({
      ...contact.toJson(),
      'syncStatus': 'pending',
      'operation': 'create',
    });

    return contact;
  }

  Future<void> updateContact(Contact contact) async {
    await storage.updateContact(
      contact.id.toString(),
      {
        ...contact.toJson(),
        'syncStatus': 'pending',
        'operation': 'update',
      },
    );
  }

  Future<void> deleteContact(int id) async {
    await storage.deleteContact(id.toString());
  }
}