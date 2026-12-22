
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

  final syncService = SyncService(
    repository: repository,
  );

  final container = ProviderContainer(
    overrides: [
      contactApiProvider.overrideWithValue(api),
      contactStorageProvider.overrideWithValue(storage),
      contactRepositoryProvider.overrideWithValue(repository),
      syncCallbackProvider.overrideWithValue(
        syncService.syncIfConnected,
      ),
    ],
  );

  syncService.onSyncComplete = () {
    container.invalidate(contactListProvider);
  };

  try {
    await syncService.start();
  } catch (_) {
    // App should open even if sync is unavailable.
  }

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: ContactManagerApp(
        syncService: syncService,
        container: container,
      ),
    ),
  );
}

class ContactManagerApp extends StatefulWidget {
  final SyncService syncService;
  final ProviderContainer container;

  const ContactManagerApp({
    super.key,
    required this.syncService,
    required this.container,
  });

  @override
  State<ContactManagerApp> createState() => _ContactManagerAppState();
}

class _ContactManagerAppState extends State<ContactManagerApp> {
  @override
  void dispose() {
    unawaited(_disposeServices());
    super.dispose();
  }

  Future<void> _disposeServices() async {
    await widget.syncService.dispose();
    widget.container.dispose();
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
