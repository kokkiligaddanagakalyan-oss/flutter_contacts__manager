
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/contact.dart';
import '../providers/contact_provider.dart';
import 'add_contact_screen.dart';
import 'contact_details_screen.dart';

class ContactScreen extends ConsumerStatefulWidget {
  const ContactScreen({super.key});

  @override
  ConsumerState<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends ConsumerState<ContactScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  Timer? _debounce;
  String _searchText = '';

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(() {
      if (_searchText.isEmpty &&
          _scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200) {
        ref.read(contactListProvider.notifier).loadMore();
      }
    });
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() {
        _searchText = value.trim();
      });
    });
  }

  List<Contact> _filterContacts(List<Contact> contacts) {
    if (_searchText.isEmpty) return contacts;

    final query = _searchText.toLowerCase();

    return contacts.where((contact) {
      return contact.fullName.toLowerCase().contains(query) ||
          contact.email.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _openAddContact() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddContactScreen(),
      ),
    );

    if (result == null || !mounted) return;

    try {
      await ref.read(contactListProvider.notifier).addContact(
            firstName: result['firstName'] as String,
            lastName: result['lastName'] as String,
            email: result['email'] as String,
            phone: result['phone'] as String,
          );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contact added successfully')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not add contact: $e')),
      );
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final contactsAsync = ref.watch(contactListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Contacts'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddContact,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search by name or email...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _onSearchChanged('');
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: contactsAsync.when(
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
                final filteredContacts = _filterContacts(contacts);

                if (filteredContacts.isEmpty) {
                  return const Center(
                    child: Text('No contacts found'),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(contactListProvider.notifier).refresh(),
                  child: ListView.builder(
                    controller: _scrollController,
                    itemCount: filteredContacts.length +
                        (_searchText.isEmpty ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == filteredContacts.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      final contact = filteredContacts[index];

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
          ),
        ],
      ),
    );
  }
}
