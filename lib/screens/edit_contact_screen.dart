
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../models/contact.dart';

class EditContactScreen extends StatefulWidget {
  final Contact contact;

  const EditContactScreen({
    super.key,
    required this.contact,
  });

  @override
  State<EditContactScreen> createState() => _EditContactScreenState();
}

class _EditContactScreenState extends State<EditContactScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  String? _imagePath;
  bool _isPickingImage = false;

  @override
  void initState() {
    super.initState();

    _firstNameController =
        TextEditingController(text: widget.contact.firstName);
    _lastNameController =
        TextEditingController(text: widget.contact.lastName);
    _emailController =
        TextEditingController(text: widget.contact.email);
    _phoneController =
        TextEditingController(text: widget.contact.phone);

    _imagePath = widget.contact.image;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      setState(() {
        _isPickingImage = true;
      });

      final picker = ImagePicker();

      final selectedImage = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
      );

      if (selectedImage == null) return;

      final directory = await getApplicationDocumentsDirectory();

      final extension = selectedImage.path.contains('.')
          ? selectedImage.path.substring(
              selectedImage.path.lastIndexOf('.'),
            )
          : '.jpg';

      final savedImage = await File(selectedImage.path).copy(
        '${directory.path}/contact_${DateTime.now().microsecondsSinceEpoch}$extension',
      );

      if (!mounted) return;

      setState(() {
        _imagePath = savedImage.path;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not select photo: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPickingImage = false;
        });
      }
    }
  }

  void _saveContact() {
    if (!_formKey.currentState!.validate()) return;

    final updatedContact = Contact(
      id: widget.contact.id,
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      image: _imagePath ?? widget.contact.image,
      syncStatus: widget.contact.syncStatus,
      operation: widget.contact.operation,
    );

    Navigator.pop(context, updatedContact);
  }

  Widget _buildPhoto() {
    final image = _imagePath ?? '';

    Widget placeholder() {
      return const CircleAvatar(
        radius: 48,
        backgroundColor: Color(0xFFE5EDFF),
        child: Icon(
          Icons.person,
          size: 48,
          color: Color(0xFF246BFD),
        ),
      );
    }

    if (image.isEmpty) return placeholder();

    final isLocalImage =
        !image.startsWith('http://') &&
        !image.startsWith('https://');

    return ClipOval(
      child: SizedBox(
        width: 96,
        height: 96,
        child: isLocalImage
            ? Image.file(
                File(image),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return placeholder();
                },
              )
            : Image.network(
                image,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return placeholder();
                },
              ),
      ),
    );
  }

  Widget _buildField(
    String label,
    String hint,
    IconData icon,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: const Color(0xFF246BFD)),
          filled: true,
          fillColor: const Color(0xFFF4F7FC),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Color(0xFFE1E8F0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(
              color: Color(0xFF246BFD),
              width: 1.5,
            ),
          ),
        ),
        validator: validator ??
            (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter $label';
              }
              return null;
            },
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
          'Edit Contact',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 15),

            Center(
              child: _buildPhoto(),
            ),

            const SizedBox(height: 12),

            Center(
              child: OutlinedButton.icon(
                onPressed: _isPickingImage ? null : _pickImage,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(
                  _isPickingImage ? 'Selecting...' : 'Change Photo',
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Update Contact Information',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172B4D),
              ),
            ),

            const SizedBox(height: 30),

            _buildField(
              'First Name',
              'Enter first name',
              Icons.person_outline,
              _firstNameController,
            ),

            _buildField(
              'Last Name',
              'Enter last name',
              Icons.person_outline,
              _lastNameController,
            ),

            _buildField(
              'Email Address',
              'example@email.com',
              Icons.email_outlined,
              _emailController,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter email';
                }
                if (!RegExp(r'^[^@]+@[^@]+\.[^@]+')
                    .hasMatch(value.trim())) {
                  return 'Enter a valid email';
                }
                return null;
              },
            ),

            _buildField(
              'Phone Number',
              'Enter phone number',
              Icons.phone_outlined,
              _phoneController,
              keyboardType: TextInputType.phone,
            ),

            const SizedBox(height: 12),

            SizedBox(
              height: 55,
              child: ElevatedButton.icon(
                onPressed: _saveContact,
                icon: const Icon(Icons.save_outlined),
                label: const Text(
                  'Update Contact',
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
      ),
    );
  }
}
