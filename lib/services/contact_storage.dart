import 'package:hive_flutter/hive_flutter.dart';

class ContactStorage {
  static const String boxName = 'contacts';

  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(boxName);
  }

  Future<void> saveContacts(
    List<Map<String, dynamic>> contacts,
  ) async {
    final box = Hive.box(boxName);

    for (final contact in contacts) {
      await box.put(contact['id'].toString(), contact);
    }
  }

  Future<void> addContact(Map<String, dynamic> contact) async {
    final box = Hive.box(boxName);
    await box.put(contact['id'].toString(), contact);
  }

  Future<void> updateContact(
    String id,
    Map<String, dynamic> contact,
  ) async {
    final box = Hive.box(boxName);
    await box.put(id, contact);
  }

  List<Map<String, dynamic>> getContacts() {
    final box = Hive.box(boxName);

    return box.values
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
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