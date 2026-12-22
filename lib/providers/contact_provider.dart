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

  @override
  Future<List<Contact>> build() async {
    skip = 0;
    hasMore = true;
    isLoadingMore = false;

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
  }

  Future<void> updateContact(Contact contact) async {
    final repository = ref.read(contactRepositoryProvider);

    await repository.updateContact(contact);

    final currentContacts = state.value ?? [];

    state = AsyncData(
      currentContacts.map((item) {
        return item.id == contact.id ? contact : item;
      }).toList(),
    );
  }

  Future<void> deleteContact(int id) async {
    final repository = ref.read(contactRepositoryProvider);

    await repository.deleteContact(id);

    state = state.whenData(
      (contacts) => contacts.where((contact) => contact.id != id).toList(),
    );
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
      final existingIds = currentContacts.map((c) => c.id).toSet();

      final uniqueContacts = newContacts
          .where((c) => !existingIds.contains(c.id))
          .toList();

      state = AsyncData([...currentContacts, ...uniqueContacts]);

      skip += newContacts.length;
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