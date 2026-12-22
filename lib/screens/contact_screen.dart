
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

  static const Color primary = Color(0xFF246BFD);
  static const Color background = Color(0xFFF4F7FC);
  static const Color darkText = Color(0xFF172B4D);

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
    } catch (_) {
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
        builder: (_) => const AddContactScreen(),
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

  Widget _buildHeader(int count) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Welcome back!',
            style: TextStyle(
              fontSize: 14,
              color: Colors.blueGrey,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'My Contacts',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: darkText,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: primary,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 23,
                  backgroundColor: Colors.white24,
                  child: Icon(
                    Icons.people_alt_outlined,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Contacts',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Your saved connections',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '$count',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search name or email...',
              prefixIcon: const Icon(Icons.search, color: primary),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _searchController.clear();
                        _onSearchChanged('');
                        setState(() {});
                      },
                    ),
              filled: true,
              fillColor: background,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _contactAvatar(Contact contact) {
    final image = contact.image;

    if (image.isEmpty) {
      return const CircleAvatar(
        radius: 27,
        backgroundColor: Color(0xFFE5EDFF),
        child: Icon(Icons.person, color: primary, size: 30),
      );
    }

    final isLocalImage =
        !image.startsWith('http://') && !image.startsWith('https://');

    return CircleAvatar(
      radius: 27,
      backgroundColor: const Color(0xFFE5EDFF),
      backgroundImage: isLocalImage
          ? FileImage(File(image))
          : NetworkImage(image) as ImageProvider,
      onBackgroundImageError: (exception, stackTrace) {},
    );
  }

  Widget _syncIndicator(Contact contact) {
    final pending = contact.syncStatus == 'pending';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          pending ? Icons.sync : Icons.cloud_done_outlined,
          size: 14,
          color: pending ? Colors.orange : Colors.green,
        ),
        const SizedBox(width: 5),
        Text(
          pending ? 'Pending Sync' : 'Synced',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: pending ? Colors.orange.shade800 : Colors.green.shade700,
          ),
        ),
      ],
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: const BoxDecoration(
              color: Color(0xFFE5EDFF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.contacts_outlined,
              size: 55,
              color: primary,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            _searchText.isEmpty
                ? 'No contacts yet'
                : 'No matching contacts',
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: darkText,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            _searchText.isEmpty
                ? 'Tap Add Contact to get started.'
                : 'Try searching with another name.',
            style: const TextStyle(color: Colors.blueGrey),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final contactsAsync = ref.watch(contactListProvider);
    final isLoadingMore = ref.watch(paginationLoadingProvider);
    final paginationError = ref.watch(paginationErrorProvider);

    return Scaffold(
      backgroundColor: background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddContact,
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text(
          'Add Contact',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: contactsAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: primary),
          ),
          error: (error, stackTrace) => Center(
            child: ElevatedButton(
              onPressed: () => ref.invalidate(contactListProvider),
              child: const Text('Retry'),
            ),
          ),
          data: (contacts) {
            final displayedContacts = _searchText.isEmpty
                ? contacts
                : (_searchResults ?? <Contact>[]);

            return Column(
              children: [
                _buildHeader(contacts.length),
                Expanded(
                  child: _isSearching
                      ? const Center(
                          child: CircularProgressIndicator(color: primary),
                        )
                      : displayedContacts.isEmpty
                          ? _emptyState()
                          : RefreshIndicator(
                              onRefresh: () => ref
                                  .read(contactListProvider.notifier)
                                  .refresh(),
                              child: ListView.builder(
                                controller: _scrollController,
                                padding: const EdgeInsets.fromLTRB(
                                  16, 18, 16, 100,
                                ),
                                itemCount: displayedContacts.length +
                                    (_searchText.isEmpty &&
                                            (isLoadingMore ||
                                                paginationError != null)
                                        ? 1
                                        : 0),
                                itemBuilder: (context, index) {
                                  if (index == displayedContacts.length) {
                                    if (isLoadingMore) {
                                      return const Padding(
                                        padding: EdgeInsets.all(18),
                                        child: Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                      );
                                    }

                                    return Center(
                                      child: TextButton.icon(
                                        onPressed: () => ref
                                            .read(contactListProvider.notifier)
                                            .loadMore(),
                                        icon: const Icon(Icons.refresh),
                                        label: const Text('Retry loading'),
                                      ),
                                    );
                                  }

                                  final contact = displayedContacts[index];

                                  return Card(
                                    color: Colors.white,
                                    elevation: 1,
                                    margin: const EdgeInsets.only(bottom: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: ListTile(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 9,
                                      ),
                                      leading: _contactAvatar(contact),
                                      title: Text(
                                        contact.fullName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: darkText,
                                        ),
                                      ),
                                      subtitle: Padding(
                                        padding:
                                            const EdgeInsets.only(top: 6),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              contact.email,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: Colors.blueGrey,
                                                fontSize: 12,
                                              ),
                                            ),
                                            const SizedBox(height: 7),
                                            _syncIndicator(contact),
                                          ],
                                        ),
                                      ),
                                      trailing: const Icon(
                                        Icons.arrow_forward_ios,
                                        size: 15,
                                        color: primary,
                                      ),
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                ContactDetailsScreen(
                                              contact: contact,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),
                            ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
