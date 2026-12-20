import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/contact.dart';
import '../repositories/contact_repository.dart';
import '../services/contact_api.dart';

final contactApiProvider = Provider<ContactApi>((ref) {
  return ContactApi();
});

final contactRepositoryProvider = Provider<ContactRepository>((ref) {
  return ContactRepository(ref.watch(contactApiProvider));
});

final searchQueryProvider = StateProvider<String>((ref) => '');

final contactListProvider =
    FutureProvider<List<Contact>>((ref) async {
  final repository = ref.watch(contactRepositoryProvider);
  final query = ref.watch(searchQueryProvider);

  if (query.trim().isEmpty) {
    return repository.fetchContacts();
  }

  await Future.delayed(const Duration(milliseconds: 350));
  return repository.searchContacts(query.trim());
});