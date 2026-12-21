
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/contact_provider.dart';
import 'repositories/contact_repository.dart';
import 'screens/contact_screen.dart';
import 'services/contact_api.dart';
import 'services/contact_storage.dart';
import 'services/sync_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final api = ContactApi();
  final storage = ContactStorage();

  await storage.init();

  final repository = ContactRepository(api, storage);
  final syncService = SyncService(repository: repository);

  try {
    await syncService.start();
  } catch (e) {
    // App should still open if sync cannot start.
  }

  runApp(
    ProviderScope(
      overrides: [
        contactApiProvider.overrideWithValue(api),
        contactStorageProvider.overrideWithValue(storage),
        contactRepositoryProvider.overrideWithValue(repository),
      ],
      child: ContactManagerApp(syncService: syncService),
    ),
  );
}

class ContactManagerApp extends StatefulWidget {
  final SyncService syncService;

  const ContactManagerApp({
    super.key,
    required this.syncService,
  });

  @override
  State<ContactManagerApp> createState() => _ContactManagerAppState();
}

class _ContactManagerAppState extends State<ContactManagerApp> {
  @override
  void dispose() {
    unawaited(widget.syncService.dispose());
    super.dispose();
  }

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
