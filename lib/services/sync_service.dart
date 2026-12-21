
import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

import '../repositories/contact_repository.dart';

class SyncService {
  final ContactRepository repository;
  final Connectivity connectivity;

  FutureOr<void> Function()? onSyncComplete;

  StreamSubscription<List<ConnectivityResult>>? _subscription;

  bool _isSyncing = false;
  bool _isDisposed = false;

  SyncService({
    required this.repository,
    Connectivity? connectivity,
    this.onSyncComplete,
  }) : connectivity = connectivity ?? Connectivity();

  Future<void> start() async {
    if (_isDisposed) return;

    _subscription ??= connectivity.onConnectivityChanged.listen((results) {
      if (results.any((result) => result != ConnectivityResult.none)) {
        syncIfConnected();
      }
    });

    await syncIfConnected();
  }

  Future<void> syncIfConnected() async {
    if (_isSyncing || _isDisposed) return;

    _isSyncing = true;

    try {
      final results = await connectivity.checkConnectivity();

      if (results.every((result) => result == ConnectivityResult.none)) {
        return;
      }

      for (int attempt = 0; attempt < 3; attempt++) {
        if (_isDisposed) return;

        try {
          await repository.syncPendingOperations();

          if (!_isDisposed && onSyncComplete != null) {
            await onSyncComplete!();
          }

          return;
        } catch (e) {
          if (attempt == 2) rethrow;

          await Future.delayed(
            Duration(seconds: 2 * (attempt + 1)),
          );
        }
      }
    } catch (e) {
      // Pending operations remain stored for a future retry.
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> dispose() async {
    _isDisposed = true;
    await _subscription?.cancel();
    _subscription = null;
  }
}
