import '../models/contact.dart';
import '../services/contact_api.dart';
import '../services/contact_storage.dart';

class ContactRepository {
  final ContactApi api;
  final ContactStorage storage;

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

      return contacts.map((json) => Contact.fromJson(json)).toList();
    } catch (e) {
      final cached = storage.getContacts();
      final page = cached.skip(skip).take(limit).toList();

      if (page.isNotEmpty) {
        return page.map((json) => Contact.fromJson(json)).toList();
      }

      rethrow;
    }
  }

  Future<List<Contact>> searchContacts(String query) async {
    final search = query.toLowerCase().trim();

    if (search.isEmpty) {
      return fetchContacts();
    }

    try {
      final data = await api.searchContacts(search);

      final contacts = data
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      await storage.saveContacts(contacts);

      return contacts.map((json) => Contact.fromJson(json)).toList();
    } catch (e) {
      final cached = storage.getContacts();

      return cached
          .map((json) => Contact.fromJson(json))
          .where((contact) =>
              contact.fullName.toLowerCase().contains(search) ||
              contact.email.toLowerCase().contains(search))
          .toList();
    }
  }
}