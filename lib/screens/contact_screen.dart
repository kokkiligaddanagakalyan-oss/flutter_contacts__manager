import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/contact_provider.dart';
import 'contact_details_screen.dart';

class ContactScreen extends ConsumerWidget {
  const ContactScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(contactListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Contacts'),
        centerTitle: true,
      ),
      body: contactsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stackTrace) => Center(
          child: ElevatedButton(
            onPressed: () => ref.invalidate(contactListProvider),
            child: const Text('Retry'),
          ),
        ),
        data: (contacts) {
          if (contacts.isEmpty) {
            return const Center(
              child: Text('No contacts found'),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(contactListProvider);
              await ref.read(contactListProvider.future);
            },
            child: ListView.builder(
              itemCount: contacts.length,
              itemBuilder: (context, index) {
                final contact = contacts[index];

                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: contact.image.isNotEmpty
                        ? NetworkImage(contact.image)
                        : null,
                    child: contact.image.isEmpty
                        ? const Icon(Icons.person)
                        : null,
                  ),
                  title: Text(contact.fullName),
                  subtitle: Text(contact.email),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ContactDetailsScreen(contact: contact),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}