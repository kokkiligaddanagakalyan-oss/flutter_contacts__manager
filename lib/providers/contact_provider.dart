import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/contact.dart';
import '../repositories/contact_repository.dart';
import '../services/contact_api.dart';

final contactApiProvider = Provider<ContactApi>((ref) {
  return ContactApi();
});

final contactRepositoryProvider = Provider<ContactRepository>((ref) {
  final api = ref.watch(contactApiProvider);
  return ContactRepository(api);
});

final contactListProvider =
    FutureProvider<List<Contact>>((ref) async {
  final repository = ref.watch(contactRepositoryProvider);
  return repository.fetchContacts();
});