
import 'dart:async';

import 'package:flutter/foundation.dart';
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
        debugPrint('SYNC: Device is offline.');
        return;
      }

      for (int attempt = 0; attempt < 3; attempt++) {
        if (_isDisposed) return;

        try {
          debugPrint('SYNC: Attempt ${attempt + 1}');

          await repository.syncPendingOperations();

          debugPrint('SYNC: Pending operations processed successfully.');

          if (!_isDisposed && onSyncComplete != null) {
            await onSyncComplete!();
          }

          return;
        } catch (e, stackTrace) {
          debugPrint('SYNC ERROR: $e');
          debugPrint('SYNC STACK TRACE: $stackTrace');

          if (attempt == 2) {
            debugPrint('SYNC FAILED: All 3 attempts completed.');
            rethrow;
          }

          await Future.delayed(
            Duration(seconds: 2 * (attempt + 1)),
          );
        }
      }
    } catch (e, stackTrace) {
      debugPrint('SYNC SERVICE ERROR: $e');
      debugPrint('SYNC SERVICE STACK TRACE: $stackTrace');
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
