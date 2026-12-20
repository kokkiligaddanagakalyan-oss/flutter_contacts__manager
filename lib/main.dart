import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'screens/contact_screen.dart';
import 'services/contact_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ContactStorage().init();

  runApp(
    const ProviderScope(
      child: ContactManagerApp(),
    ),
  );
}

class ContactManagerApp extends StatelessWidget {
  const ContactManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Contact Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const ContactScreen(),
    );
  }
}