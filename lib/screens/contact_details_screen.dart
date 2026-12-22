
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/contact.dart';
import '../providers/contact_provider.dart';
import 'edit_contact_screen.dart';

class ContactDetailsScreen extends ConsumerWidget {
  final Contact contact;

  const ContactDetailsScreen({
    super.key,
    required this.contact,
  });

  Widget _detailCard(IconData icon, String title, String value) {
    return Card(
      elevation: 1,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE5EDFF),
          child: Icon(icon, color: const Color(0xFF246BFD)),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.blueGrey,
            fontSize: 13,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            value.isEmpty ? 'Not available' : value,
            style: const TextStyle(
              color: Color(0xFF172B4D),
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }

  Widget _contactPhoto(String image) {
    if (image.isEmpty) {
      return const CircleAvatar(
        radius: 58,
        backgroundColor: Color(0xFFE5EDFF),
        child: Icon(
          Icons.person,
          size: 65,
          color: Color(0xFF246BFD),
        ),
      );
    }

    final isLocalImage =
        !image.startsWith('http://') &&
        !image.startsWith('https://');

    return CircleAvatar(
      radius: 58,
      backgroundColor: const Color(0xFFE5EDFF),
      backgroundImage: isLocalImage
          ? FileImage(File(image))
          : NetworkImage(image) as ImageProvider,
      onBackgroundImageError: (exception, stackTrace) {},
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contacts = ref.watch(contactListProvider).valueOrNull ?? [];

    final displayedContact = contacts.firstWhere(
      (item) => item.id == contact.id,
      orElse: () => contact,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: const Color(0xFF172B4D),
        title: const Text(
          'Contact Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 20),

          Center(child: _contactPhoto(displayedContact.image)),

          const SizedBox(height: 18),

          Text(
            displayedContact.fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Color(0xFF172B4D),
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Contact Information',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.blueGrey),
          ),

          const SizedBox(height: 35),

          _detailCard(
            Icons.email_outlined,
            'Email Address',
            displayedContact.email,
          ),

          _detailCard(
            Icons.phone_outlined,
            'Phone Number',
            displayedContact.phone,
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 55,
            child: ElevatedButton.icon(
              onPressed: () async {
                final updatedContact = await Navigator.push<Contact>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EditContactScreen(
                      contact: displayedContact,
                    ),
                  ),
                );

                if (updatedContact == null || !context.mounted) return;

                try {
                  await ref
                      .read(contactListProvider.notifier)
                      .updateContact(updatedContact);

                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Contact updated successfully'),
                    ),
                  );
                } catch (e) {
                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Update failed: $e'),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.edit),
              label: const Text(
                'Edit Contact',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF246BFD),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),

          SizedBox(
            height: 55,
            child: OutlinedButton.icon(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('Delete Contact?'),
                    content: Text(
                      'Are you sure you want to delete '
                      '${displayedContact.fullName}?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () =>
                            Navigator.pop(dialogContext, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () =>
                            Navigator.pop(dialogContext, true),
                        child: const Text(
                          'Delete',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );

                if (confirm != true || !context.mounted) return;

                try {
                  await ref
                      .read(contactListProvider.notifier)
                      .deleteContact(displayedContact.id);

                  if (!context.mounted) return;

                  Navigator.pop(context);
                } catch (e) {
                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Delete failed: $e'),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.delete_outline),
              label: const Text(
                'Delete Contact',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
