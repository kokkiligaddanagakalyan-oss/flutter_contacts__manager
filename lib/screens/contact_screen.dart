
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
  ConsumerState<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends ConsumerState<ContactScreen> {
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
      unawaited(_performSearch(value.trim(), requestId));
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
    _searchRequestId++;
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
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
            color: isPending ? Colors.orange.shade800 : Colors.green.shade700,
          ),
        ),
      ],
    );
  }

  Widget _contactAvatar(Contact contact) {
    final image = contact.image;

    if (image.isEmpty) {
      return const CircleAvatar(
        radius: 26,
        backgroundColor: Color(0xFFE5EDFF),
        child: Icon(Icons.person, color: Color(0xFF246BFD)),
      );
    }

    final isLocalImage = !image.startsWith('http://') &&
        !image.startsWith('https://');

    return CircleAvatar(
      radius: 26,
      backgroundColor: const Color(0xFFE5EDFF),
      backgroundImage: isLocalImage
          ? FileImage(File(image))
          : NetworkImage(image) as ImageProvider,
      onBackgroundImageError: (exception, stackTrace) {},
      child: null,
    );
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
                hintText: 'Search name or email',
                prefixIcon: const Icon(
                  Icons.search,
                  color: Color(0xFF246BFD),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _onSearchChanged('');
                  },
                ),
                filled: true,
                fillColor: const Color(0xFFF3F6FB),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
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
                if (_isSearching) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final displayedContacts = _searchText.isEmpty
                    ? contacts
                    : (_searchResults ?? <Contact>[]);

                if (displayedContacts.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.contacts_outlined,
                          size: 65,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _searchText.isEmpty
                              ? 'No contacts found'
                              : 'No matching contacts found',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final showPaginationFooter = _searchText.isEmpty &&
                    (isLoadingMore || paginationError != null);

                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(contactListProvider.notifier).refresh(),
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                    itemCount: displayedContacts.length +
                        (showPaginationFooter ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == displayedContacts.length) {
                        if (isLoadingMore) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(
                            child: TextButton.icon(
                              onPressed: () {
                                ref
                                    .read(contactListProvider.notifier)
                                    .loadMore();
                              },
                              icon: const Icon(Icons.refresh),
                              label: const Text('Retry loading contacts'),
                            ),
                          ),
                        );
                      }

                      final contact = displayedContacts[index];

                      return Card(
                        elevation: 1,
                        color: Colors.white,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: _contactAvatar(contact),
                          title: Text(
                            contact.fullName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF172B4D),
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  contact.email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.blueGrey,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                _syncIndicator(contact),
                              ],
                            ),
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: Color(0xFF246BFD),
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
