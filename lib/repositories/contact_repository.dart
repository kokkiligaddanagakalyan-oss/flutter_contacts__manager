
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

      final cached = await storage.getContacts();

      return cached
          .map(Contact.fromJson)
          .skip(skip)
          .take(limit)
          .toList();
    } catch (e) {
      final cached = await storage.getContacts();

      if (cached.isNotEmpty) {
        return cached
            .map(Contact.fromJson)
            .skip(skip)
            .take(limit)
            .toList();
      }

      rethrow;
    }
  }

  Future<List<Contact>> searchContacts(String query) async {
    final search = query.toLowerCase().trim();

    final cached = await storage.getContacts();

    if (search.isEmpty) {
      return cached.map(Contact.fromJson).toList();
    }

    try {
      final data = await api.searchContacts(search);

      await storage.saveContacts(
        data.map((item) => Map<String, dynamic>.from(item)).toList(),
      );
    } catch (_) {
      // Use locally cached contacts when offline.
    }

    final updatedCache = await storage.getContacts();

    return updatedCache
        .map(Contact.fromJson)
        .where((contact) =>
            contact.fullName.toLowerCase().contains(search) ||
            contact.email.toLowerCase().contains(search))
        .toList();
  }

  Future<Contact> createContact({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String image,
  }) async {
    final contact = Contact(
      id: -DateTime.now().microsecondsSinceEpoch,
      firstName: firstName,
      lastName: lastName,
      email: email,
      phone: phone,
      image: image,
      syncStatus: 'pending',
      operation: 'create',
    );

    await storage.addContact(contact.toJson());

    return contact;
  }

  Future<void> updateContact(Contact contact) async {
    final existing = (await storage.getContacts()).firstWhere(
      (item) => item['id'].toString() == contact.id.toString(),
      orElse: () => <String, dynamic>{},
    );

    final operation =
        existing['operation'] == 'create' ? 'create' : 'update';

    final updatedContact = Contact(
      id: contact.id,
      firstName: contact.firstName,
      lastName: contact.lastName,
      email: contact.email,
      phone: contact.phone,
      image: contact.image,
      syncStatus: 'pending',
      operation: operation,
    );

    await storage.updateContact(updatedContact.toJson());
  }

  Future<void> deleteContact(int id) async {
    final existing = (await storage.getContacts()).firstWhere(
      (item) => item['id'].toString() == id.toString(),
      orElse: () => <String, dynamic>{},
    );

    if (existing.isEmpty || existing['operation'] == 'create') {
      await storage.deleteContact(id.toString());
      return;
    }

    await storage.updateContact({
      ...existing,
      'id': id,
      'syncStatus': 'pending',
      'operation': 'delete',
    });
  }

  Future<void> syncPendingOperations() async {
    final pending = await storage.getPendingOperations();

    for (final item in pending) {
      final localId = item['id'].toString();
      final id = int.parse(localId);
      final operation = item['operation'];

      if (operation == 'create') {
        final response = await api.createContact({
          'firstName': item['firstName'],
          'lastName': item['lastName'],
          'email': item['email'],
          'phone': item['phone'],
        });

        final serverId = response['id'];

        if (serverId == null) {
          throw Exception('Server did not return contact ID');
        }

        final syncedContact = Map<String, dynamic>.from(item)
          ..['id'] = serverId
          ..remove('syncStatus')
          ..remove('operation');

        await storage.deleteContact(localId);
        await storage.addContact(syncedContact);
      } else if (operation == 'update') {
        if (id > 0) {
          await api.updateContact(id, {
            'firstName': item['firstName'],
            'lastName': item['lastName'],
            'email': item['email'],
            'phone': item['phone'],
          });
        }

        await storage.markAsSynced(localId);
      } else if (operation == 'delete') {
        if (id > 0) {
          await api.deleteContact(id);
        }

        await storage.deleteContact(localId);
      }
    }
  }
}
