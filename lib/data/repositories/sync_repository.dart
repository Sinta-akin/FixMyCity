// FixMyStreet — Sync Engine (offline-first queue).
// Demo mode: local mark = synced (no network). Prod mode: upload via
// RemoteIssueRepository (Firestore + Storage), idempotency key ticketId.
// Retry: exponential backoff 1s→16s, max 5 attempts, persisted in Drift
// (sync_attempts + next_retry_at), never busy-loops while offline.

import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:fixmycity/core/config.dart';
import 'package:fixmycity/core/services/image_service.dart';
import 'package:fixmycity/data/repositories/issue_repository.dart';
import 'package:fixmycity/data/repositories/local_storage.dart';
import 'package:fixmycity/data/repositories/remote_issue_repository.dart';

typedef UploadFn = Future<void> Function(String ticketId);

class SyncRepository {
  SyncRepository(
    this._issues,
    this._storage, {
    UploadFn? upload,
    RemoteIssueRepository? remote,
    ImageService? images,
    Future<bool> Function()? isOnlineOverride,
    Duration Function(int attempt)? backoffOverride,
    Future<String?> Function()? uidProvider,
  }) : _upload = upload,
       _remote = remote,
       _images = images ?? const ImageService(),
       _isOnlineOverride = isOnlineOverride,
       _backoffOverride = backoffOverride,
       _uidProvider =
           uidProvider ??
           (() async {
             try {
               return FirebaseAuth.instance.currentUser?.uid;
             } on FirebaseException {
               return null;
             }
           });

  final IssueRepository _issues;
  final LocalStorage _storage;
  final UploadFn? _upload;
  final RemoteIssueRepository? _remote;
  final ImageService _images;
  final Future<bool> Function()? _isOnlineOverride;
  final Duration Function(int attempt)? _backoffOverride;
  // Prod create requires reporterUid == auth uid (firestore.rules) and the
  // photo path embeds the uid (storage.rules). Signed-out prod sync must
  // fail (retry → dead-letter), never forge a uid.
  final Future<String?> Function() _uidProvider;

  static const int maxRetries = 5;

  static Duration backoffFor(int attempt) {
    // 1s, 2s, 4s, 8s, 16s capped.
    final secs = (1 << attempt.clamp(0, 4));
    return Duration(seconds: secs > 16 ? 16 : secs);
  }

  Duration backoff(int attempt) =>
      _backoffOverride?.call(attempt) ?? backoffFor(attempt);

  Future<bool> isOnline() async {
    final override = _isOnlineOverride;
    if (override != null) return override();
    final results = await Connectivity().checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  }

  Future<void> _defaultUpload(String ticketId) async {
    if (!hasFirebaseConfig) return; // Demo: local mark = synced.
    final uid = await _uidProvider();
    if (uid == null || uid.isEmpty) {
      throw StateError('Cannot sync $ticketId: no signed-in user');
    }
    final remote = _remote ?? RemoteIssueRepository();
    final issue = _issues.getIssue(ticketId);
    if (issue == null) throw StateError('Issue $ticketId not found');
    String? photoUrl;
    final path = issue.photoPath;
    if (path != null && !path.startsWith('assets/')) {
      final cleaned = await _images.compressAndStripExif(path);
      if (cleaned != null) {
        photoUrl = await remote.uploadPhoto(uid, ticketId, File(cleaned.path));
      }
    }
    await remote.uploadIssue(issue, reporterUid: uid, photoUrl: photoUrl);
  }

  /// Process pending queue. Returns number successfully synced.
  /// Skips items whose nextRetryAt is in the future and items that
  /// exhausted retries (see `deadLettered`).
  Future<int> syncPending() async {
    if (hasFirebaseConfig && !await isOnline()) return 0;
    var synced = 0;
    final now = DateTime.now();
    final pending = _issues.getPendingSync();
    for (final issue in pending) {
      final attempts = await _storage.getSyncAttempts(issue.ticketId);
      if (attempts >= maxRetries) continue;
      final nextRetry = await _storage.getNextRetryAt(issue.ticketId);
      if (nextRetry != null && nextRetry.isAfter(now)) continue;
      try {
        final upload = _upload;
        if (upload != null) {
          await upload(issue.ticketId);
        } else {
          await _defaultUpload(issue.ticketId);
        }
        await _issues.markSynced(issue.ticketId);
        synced++;
      } catch (_) {
        final next = attempts + 1;
        await _storage.bumpSyncAttempts(issue.ticketId);
        await _storage.setNextRetryAt(
          issue.ticketId,
          DateTime.now().add(backoff(attempts)),
        );
        if (_backoffOverride == null && next < maxRetries) {
          await Future<void>.delayed(backoff(attempts));
        }
      }
    }
    if (synced > 0) await _storage.setLastSyncTime(DateTime.now());
    return synced;
  }

  /// Items that exhausted retries and need manual attention (My Reports
  /// "Pending sync" tab shows them with a retry action).
  Future<List<String>> deadLettered() async {
    final ids = <String>[];
    for (final issue in _issues.getPendingSync()) {
      if (await _storage.getSyncAttempts(issue.ticketId) >= maxRetries) {
        ids.add(issue.ticketId);
      }
    }
    return ids;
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
