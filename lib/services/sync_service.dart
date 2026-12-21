
import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

import '../repositories/contact_repository.dart';

class SyncService {
  final ContactRepository repository;
  final Connectivity connectivity;

  StreamSubscription<List<ConnectivityResult>>? _subscription;

  bool _isSyncing = false;

  SyncService({
    required this.repository,
    Connectivity? connectivity,
  }) : connectivity = connectivity ?? Connectivity();

  Future<void> start() async {
    await syncIfConnected();

    _subscription ??=
        connectivity.onConnectivityChanged.listen((results) {
      if (results.any((result) => result != ConnectivityResult.none)) {
        syncIfConnected();
      }
    });
  }

  Future<void> syncIfConnected() async {
    if (_isSyncing) return;

    final results = await connectivity.checkConnectivity();

    if (results.every((result) => result == ConnectivityResult.none)) {
      return;
    }

    _isSyncing = true;

    try {
      await repository.syncPendingOperations();
    } catch (e) {
      // Pending operations can be retried later.
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
