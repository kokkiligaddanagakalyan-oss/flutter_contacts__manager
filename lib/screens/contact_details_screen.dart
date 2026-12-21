
import 'package:flutter/material.dart';
import '../models/contact.dart';

class ContactDetailsScreen extends StatelessWidget {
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

  @override
  Widget build(BuildContext context) {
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
          Center(
            child: CircleAvatar(
              radius: 58,
              backgroundColor: const Color(0xFFE5EDFF),
              backgroundImage: contact.image.isNotEmpty
                  ? NetworkImage(contact.image)
                  : null,
              child: contact.image.isEmpty
                  ? const Icon(
                      Icons.person,
                      size: 65,
                      color: Color(0xFF246BFD),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            contact.fullName,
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
            contact.email,
          ),
          _detailCard(
            Icons.phone_outlined,
            'Phone Number',
            contact.phone,
          ),

          const SizedBox(height: 20),
          SizedBox(
            height: 55,
            child: ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Edit feature coming next'),
                  ),
                );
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
        ],
      ),
    );
  }
}
