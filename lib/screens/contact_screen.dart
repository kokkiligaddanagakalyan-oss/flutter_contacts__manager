
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/contact.dart';
import '../providers/contact_provider.dart';
import 'add_contact_screen.dart';
import 'contact_details_screen.dart';

class ContactScreen extends ConsumerStatefulWidget {
  const ContactScreen({super.key});

  @override
  ConsumerState<ContactScreen> createState() => ContactScreenState();
}

class ContactScreenState extends ConsumerState<ContactScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  Timer? _debounce;
  String _searchText = '';
  List<Contact>? _searchResults;
  bool _isSearching = false;
  int _searchRequestId = 0;

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(() {
      if (!_scrollController.hasClients) return;

      if (_searchText.isEmpty &&
          _scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200) {
        ref.read(contactListProvider.notifier).loadMore();
      }
    });
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    final requestId = ++_searchRequestId;

    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      _performSearch(value.trim(), requestId);
    });
  }

  Future<void> _performSearch(String query, int requestId) async {
    if (query.isEmpty) {
      setState(() {
        _searchText = '';
        _searchResults = null;
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _searchText = query;
      _searchResults = null;
      _isSearching = true;
    });

    try {
      final results = await ref
          .read(contactRepositoryProvider)
          .searchContacts(query);

      if (!mounted || requestId != _searchRequestId) return;

      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    } catch (e) {
      if (!mounted || requestId != _searchRequestId) return;

      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
    }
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
        image: result['image'] as String? ?? '',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Contact added successfully'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not add contact: $e')),
      );
    }
  }

  Widget _syncIndicator(Contact contact) {
    final isPending = contact.syncStatus == 'pending';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isPending ? Icons.sync : Icons.cloud_done_outlined,
          size: 14,
          color: isPending ? Colors.orange : Colors.green,
        ),
        const SizedBox(width: 4),
        Text(
          isPending ? 'Pending Sync' : 'Synced',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isPending
                ? Colors.orange.shade800
                : Colors.green.shade700,
          ),
        ),
      ],
    );
  }

  Widget _contactTile(Contact contact) {
    final image = contact.image;
    final isLocalImage = image.isNotEmpty &&
        !image.startsWith('http://') &&
        !image.startsWith('https://');

    ImageProvider<Object>? photo;

    if (image.isNotEmpty) {
      if (isLocalImage) {
        photo = FileImage(File(image));
      } else {
        photo = NetworkImage(image);
      }
    }

    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 6,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          radius: 26,
          backgroundColor: const Color(0xFFE5EDFF),
          backgroundImage: photo,
          child: photo == null
              ? const Icon(
                  Icons.person,
                  color: Color(0xFF246BFD),
                )
              : null,
        ),
        title: Text(
          contact.fullName,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF172B4D),
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 5),
            Text(contact.email),
            const SizedBox(height: 5),
            Text(contact.phone),
            const SizedBox(height: 6),
            _syncIndicator(contact),
          ],
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: Colors.blueGrey,
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  ContactDetailsScreen(contact: contact),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchRequestId++;
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final contactsAsync = ref.watch(contactListProvider);
    final isLoadingMore = ref.watch(paginationLoadingProvider);
    final paginationError = ref.watch(paginationErrorProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'My Contacts',
          style: TextStyle(
            color: Color(0xFF172B4D),
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddContact,
        backgroundColor: const Color(0xFF246BFD),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add Contact'),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search name or email...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchText.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: const Color(0xFFF4F7FC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: _isSearching
                ? const Center(child: CircularProgressIndicator())
                : _searchResults != null
                    ? _searchResults!.isEmpty
                        ? const Center(
                            child: Text('No contacts found'),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.only(
                              top: 12,
                              bottom: 90,
                            ),
                            itemCount: _searchResults!.length,
                            itemBuilder: (context, index) =>
                                _contactTile(_searchResults![index]),
                          )
                    : contactsAsync.when(
                        loading: () => const Center(
                          child: CircularProgressIndicator(),
                        ),
                        error: (error, stack) => Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.cloud_off,
                                  size: 45,
                                  color: Colors.red,
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Could not load contacts',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                SelectableText(
                                  error.toString(),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.red,
                                  ),
                                ),
                                const SizedBox(height: 15),
                                ElevatedButton.icon(
                                  onPressed: () => ref
                                      .read(contactListProvider.notifier)
                                      .refresh(),
                                  icon: const Icon(Icons.refresh),
                                  label: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        ),
                        data: (data) {
                          if (data.isEmpty) {
                            return const Center(
                              child: Text('No contacts available'),
                            );
                          }

                          return RefreshIndicator(
                            onRefresh: () => ref
                                .read(contactListProvider.notifier)
                                .refresh(),
                            child: ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.only(
                                top: 12,
                                bottom: 90,
                              ),
                              itemCount: data.length +
                                  (isLoadingMore || paginationError != null
                                      ? 1
                                      : 0),
                              itemBuilder: (context, index) {
                                if (index >= data.length) {
                                  if (paginationError != null) {
                                    return TextButton(
                                      onPressed: () => ref
                                          .read(contactListProvider.notifier)
                                          .loadMore(),
                                      child: Text(paginationError),
                                    );
                                  }

                                  return const Padding(
                                    padding: EdgeInsets.all(16),
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                }

                                return _contactTile(data[index]);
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
