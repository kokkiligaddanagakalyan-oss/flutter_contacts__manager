import '../models/contact.dart';
import '../services/contact_api.dart';

class ContactRepository {
  final ContactApi api;

  ContactRepository(this.api);

  Future<List<Contact>> fetchContacts({
    int limit = 20,
    int skip = 0,
  }) async {
    final data = await api.fetchContacts(
      limit: limit,
      skip: skip,
    );

    return data
        .map((json) => Contact.fromJson(json))
        .toList();
  }

  Future<List<Contact>> searchContacts(String query) async {
    final data = await api.searchContacts(query);

    return data
        .map((json) => Contact.fromJson(json))
        .toList();
  }
}