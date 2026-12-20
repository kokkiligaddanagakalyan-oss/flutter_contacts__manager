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

      final maps = data
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      await storage.saveContacts(maps);

      return maps.map((json) => Contact.fromJson(json)).toList();
    } catch (e) {
      final cached = storage.getContacts();

      if (cached.isNotEmpty) {
        return cached.map((json) => Contact.fromJson(json)).toList();
      }

      rethrow;
    }
  }

  Future<List<Contact>> searchContacts(String query) async {
    final cached = storage.getContacts();

    return cached
        .map((json) => Contact.fromJson(json))
        .where((contact) =>
            contact.fullName.toLowerCase().contains(query.toLowerCase()) ||
            contact.email.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}