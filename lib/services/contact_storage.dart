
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
    ref.watch(contactApiProvider),
    ref.watch(contactStorageProvider),
  );
});

final searchQueryProvider = StateProvider<String>((ref) => '');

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

    final repository = ref.read(contactRepositoryProvider);
    return repository.fetchContacts(limit: limit, skip: 0);
  }

  Future<void> addContact({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
  }) async {
    final repository = ref.read(contactRepositoryProvider);

    final contact = await repository.createContact(
      firstName: firstName,
      lastName: lastName,
      email: email,
      phone: phone,
    );

    final current = state.value ?? <Contact>[];
    state = AsyncData([contact, ...current]);
  }

  Future<void> updateContact(Contact updatedContact) async {
    final repository = ref.read(contactRepositoryProvider);

    await repository.updateContact(updatedContact);

    final current = state.value ?? <Contact>[];

    state = AsyncData([
      for (final contact in current)
        if (contact.id == updatedContact.id)
          updatedContact
        else
          contact,
    ]);
  }

  Future<void> deleteContact(int id) async {
    final repository = ref.read(contactRepositoryProvider);

    await repository.deleteContact(id);

    final current = state.value ?? <Contact>[];

    state = AsyncData(
      current.where((contact) => contact.id != id).toList(),
    );
  }

  Future<void> loadMore() async {
    if (!hasMore || isLoadingMore || state.isLoading) return;

    isLoadingMore = true;

    try {
      final repository = ref.read(contactRepositoryProvider);

      final next = await repository.fetchContacts(
        limit: limit,
        skip: skip + limit,
      );

      final current = state.value ?? <Contact>[];
      final ids = current.map((contact) => contact.id).toSet();
      final unique =
          next.where((contact) => !ids.contains(contact.id)).toList();

      skip += limit;
      hasMore = next.length == limit;

      state = AsyncData([...current, ...unique]);
    } catch (e, st) {
      state = AsyncError(e, st);
    } finally {
      isLoadingMore = false;
    }
  }

  Future<void> refresh() async {
    skip = 0;
    hasMore = true;

    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final repository = ref.read(contactRepositoryProvider);
      return repository.fetchContacts(limit: limit, skip: 0);
    });
  }
}
