
import 'package:hive_flutter/hive_flutter.dart';

class ContactStorage {
  static const String boxName = 'contacts';

  Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isBoxOpen(boxName)) {
      await Hive.openBox(boxName);
    }
  }

  Future<void> saveContacts(List<Map<String, dynamic>> contacts) async {
    final box = Hive.box(boxName);

    for (final contact in contacts) {
      final id = contact['id'].toString();
      final existing = box.get(id);

      // Do not overwrite locally pending changes.
      if (existing is Map && existing['syncStatus'] == 'pending') {
        continue;
      }

      await box.put(id, contact);
    }
  }

  Future<void> addContact(Map<String, dynamic> contact) async {
    final box = Hive.box(boxName);
    await box.put(contact['id'].toString(), contact);
  }

  Future<void> updateContact(Map<String, dynamic> contact) async {
    final box = Hive.box(boxName);
    await box.put(contact['id'].toString(), contact);
  }

  Future<List<Map<String, dynamic>>> getContacts() async {
    final box = Hive.box(boxName);

    return box.values
        .map((item) => Map<String, dynamic>.from(item as Map))
        // Hide deleted contacts waiting for server sync.
        .where((contact) => contact['operation'] != 'delete')
        .toList();
  }

  Future<List<Map<String, dynamic>>> getPendingOperations() async {
    final box = Hive.box(boxName);

    return box.values
        .map((item) => Map<String, dynamic>.from(item as Map))
        .where((contact) => contact['syncStatus'] == 'pending')
        .toList();
  }

  Future<void> markAsSynced(String id) async {
    final box = Hive.box(boxName);
    final contact = box.get(id);

    if (contact == null) return;

    final updated = Map<String, dynamic>.from(contact as Map);
    updated.remove('syncStatus');
    updated.remove('operation');

    await box.put(id, updated);
  }

  Future<void> deleteContact(String id) async {
    final box = Hive.box(boxName);
    await box.delete(id);
  }

  Future<void> clearContacts() async {
    final box = Hive.box(boxName);
    await box.clear();
  }
}
