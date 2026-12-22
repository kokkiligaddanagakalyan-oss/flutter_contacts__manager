
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/contact.dart';
import '../repositories/contact_repository.dart';
import '../services/contact_api.dart';
import '../services/contact_storage.dart';

final contactApiProvider = Provider<ContactApi>((ref) {
  return ContactApi();
});

final contactStorageProvider = Provider<ContactStorage>((ref) {
  return ContactStorage();
});

final contactRepositoryProvider = Provider<ContactRepository>((ref) {
  return ContactRepository(
    ref.read(contactApiProvider),
    ref.read(contactStorageProvider),
  );
});

// Sync callback will be connected from main.dart.
final syncCallbackProvider = Provider<Future<void> Function()?>(
  (ref) => null,
);

final searchQueryProvider = StateProvider<String>((ref) => '');

final paginationLoadingProvider = StateProvider<bool>((ref) => false);

final paginationErrorProvider = StateProvider<String?>((ref) => null);

final contactListProvider =
    AsyncNotifierProvider<ContactListNotifier, List<Contact>>(
  ContactListNotifier.new,
);

class ContactListNotifier extends AsyncNotifier<List<Contact>> {
  int skip = 0;
  final int limit = 20;

  bool hasMore = true;
  bool isLoadingMore = false;

  Future<void> _syncAndRefresh() async {
    final sync = ref.read(syncCallbackProvider);

    if (sync != null) {
      await sync();
    }
  }

  @override
  Future<List<Contact>> build() async {
    skip = 0;
    hasMore = true;
    isLoadingMore = false;

    ref.read(paginationLoadingProvider.notifier).state = false;
    ref.read(paginationErrorProvider.notifier).state = null;

    final repository = ref.read(contactRepositoryProvider);

    final contacts = await repository.fetchContacts(
      limit: limit,
      skip: 0,
    );

    skip = contacts.length;
    hasMore = contacts.length >= limit;

    return contacts;
  }

  Future<void> addContact({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String image,
  }) async {
    final repository = ref.read(contactRepositoryProvider);

    final newContact = await repository.createContact(
      firstName: firstName,
      lastName: lastName,
      email: email,
      phone: phone,
      image: image,
    );

    state = state.whenData((contacts) => [
          newContact,
          ...contacts.where((item) => item.id != newContact.id),
        ]);

    await _syncAndRefresh();
  }

  Future<void> updateContact(Contact contact) async {
    final repository = ref.read(contactRepositoryProvider);
    final storage = ref.read(contactStorageProvider);

    await repository.updateContact(contact);

    final savedContacts = await storage.getContacts();

    final matchingContacts = savedContacts
        .where((item) => item['id'].toString() == contact.id.toString())
        .toList();

    if (matchingContacts.isNotEmpty) {
      final savedContact = Contact.fromJson(matchingContacts.first);

      state = state.whenData((contacts) {
        return contacts.map((item) {
          return item.id == contact.id ? savedContact : item;
        }).toList();
      });
    }

    await _syncAndRefresh();
  }

  Future<void> deleteContact(int id) async {
    final repository = ref.read(contactRepositoryProvider);

    await repository.deleteContact(id);

    state = state.whenData(
      (contacts) => contacts.where((contact) => contact.id != id).toList(),
    );

    await _syncAndRefresh();
  }

  Future<void> loadMore() async {
    if (isLoadingMore || !hasMore || !state.hasValue) return;

    isLoadingMore = true;
    ref.read(paginationLoadingProvider.notifier).state = true;
    ref.read(paginationErrorProvider.notifier).state = null;

    try {
      final repository = ref.read(contactRepositoryProvider);

      final newContacts = await repository.fetchContacts(
        limit: limit,
        skip: skip,
      );

      final currentContacts = state.value ?? [];

      final existingIds = currentContacts.map((contact) => contact.id).toSet();

      final uniqueContacts = newContacts
          .where((contact) => !existingIds.contains(contact.id))
          .toList();

      state = AsyncData([
        ...currentContacts,
        ...uniqueContacts,
      ]);

      skip = skip + newContacts.length;
      hasMore = newContacts.length >= limit;
    } catch (e) {
      ref.read(paginationErrorProvider.notifier).state =
          'Could not load more contacts. Scroll to retry.';
    } finally {
      isLoadingMore = false;
      ref.read(paginationLoadingProvider.notifier).state = false;
    }
  }

  Future<void> refresh() async {
    if (isLoadingMore) return;

    skip = 0;
    hasMore = true;
    isLoadingMore = false;

    ref.read(paginationLoadingProvider.notifier).state = false;
    ref.read(paginationErrorProvider.notifier).state = null;

    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final repository = ref.read(contactRepositoryProvider);

      final contacts = await repository.fetchContacts(
        limit: limit,
        skip: 0,
      );

      skip = contacts.length;
      hasMore = contacts.length >= limit;

      return contacts;
    });
  }
}
