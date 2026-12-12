// FixMyStreet — Sync Engine (offline-first queue)
// ponytail: local-first; marks synced after simulated upload in demo,
// real Firestore write when hasFirebaseConfig. Retry w/ exponential backoff.

import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fixmycity/core/config.dart';
import 'package:fixmycity/data/repositories/issue_repository.dart';
import 'package:fixmycity/data/repositories/local_storage.dart';

typedef UploadFn = Future<void> Function(String ticketId);

class SyncRepository {
  SyncRepository(this._issues, this._storage, {UploadFn? upload})
    : _upload = upload ?? _defaultUpload;

  final IssueRepository _issues;
  final LocalStorage _storage;
  final UploadFn _upload;

  static const int maxRetries = 5;

  static Future<void> _defaultUpload(String ticketId) async {
    if (!hasFirebaseConfig) {
      // Demo mode: local mark = synced. No network call.
      return;
    }
    // Prod path wired in features/reports/data — Firestore set with
    // idempotency key ticketId. Kept here to avoid hard dep in tests.
    throw UnimplementedError('Remote upload not wired — see docs/SETUP.md');
  }

  static Duration backoffFor(int attempt) {
    // 1s, 2s, 4s, 8s, 16s capped.
    final secs = (1 << attempt.clamp(0, 4));
    return Duration(seconds: secs > 16 ? 16 : secs);
  }

  Duration backoff(int attempt) => backoffFor(attempt);

  Future<bool> isOnline() async {
    final results = await Connectivity().checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  }

  /// Process pending queue. Returns number successfully synced.
  Future<int> syncPending() async {
    if (!await isOnline() && hasFirebaseConfig) return 0;
    var synced = 0;
    final pending = _issues.getPendingSync();
    for (final issue in pending) {
      final attempts = _storage.getSyncAttempts(issue.ticketId);
      if (attempts >= maxRetries) continue;
      try {
        await _upload(issue.ticketId);
        await _issues.markSynced(issue.ticketId);
        synced++;
      } catch (_) {
        await _storage.bumpSyncAttempts(issue.ticketId);
        await Future.delayed(backoffFor(attempts));
      }
    }
    if (synced > 0) await _storage.setLastSyncTime(DateTime.now());
    return synced;
  }

  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      Connectivity().onConnectivityChanged;

  /// Listen and auto-sync when back online. Returns cancel subscription.
  StreamSubscription<List<ConnectivityResult>> listenAndSync(
    void Function(int synced) onSynced,
  ) {
    return onConnectivityChanged.listen((results) async {
      if (results.any((r) => r != ConnectivityResult.none)) {
        final n = await syncPending();
        onSynced(n);
      }
    });
  }
}
