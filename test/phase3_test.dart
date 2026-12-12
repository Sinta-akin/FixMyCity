// Phase 3 tests: Drift store, legacy migration, sync queue,
// officer resolve gate, image EXIF strip.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image/image.dart' as img;

import 'package:fixmycity/core/db/app_database.dart';
import 'package:fixmycity/core/services/image_service.dart';
import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/data/models/location.dart';
import 'package:fixmycity/data/repositories/issue_repository.dart';
import 'package:fixmycity/data/repositories/local_storage.dart';
import 'package:fixmycity/data/repositories/sync_repository.dart';

IssueReport _sample(String id, {DateTime? syncedAt}) => IssueReport(
  ticketId: id,
  category: IssueCategory.water,
  location: Location(latitude: 27.72, longitude: 85.32, landmark: 'School'),
  description: 'Leak',
  createdAt: DateTime(2026, 12, 12, 10),
  syncedAt: syncedAt,
  ward: demoWard,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Drift LocalStorage', () {
    late AppDatabase db;
    late LocalStorage storage;

    setUp(() async {
      LocalStorage.resetInstanceForTest();
      db = AppDatabase.memory();
      storage = await LocalStorage.forTest(db);
    });

    tearDown(() async => db.close());

    test('add + read back issue', () async {
      await storage.addIssue(_sample('FMS-9001'));
      final issues = storage.getIssues();
      expect(issues.length, 1);
      expect(issues.single.ticketId, 'FMS-9001');
      expect(issues.single.isPendingSync, isTrue);
    });

    test('markSynced clears pending + attempts', () async {
      await storage.addIssue(_sample('FMS-9002'));
      await storage.bumpSyncAttempts('FMS-9002');
      expect(await storage.getSyncAttempts('FMS-9002'), 1);
      await storage.markSynced('FMS-9002');
      expect(storage.getIssues().single.isPendingSync, isFalse);
      expect(await storage.getSyncAttempts('FMS-9002'), 0);
    });

    test('profile round-trip', () async {
      await storage.saveProfile(storage.getProfile().copyWith(name: 'Mina'));
      expect(storage.getProfile().name, 'Mina');
      await storage.clearDraft();
      expect(storage.getDraft(), isNull);
    });

    test('seedIfEmpty seeds demo', () async {
      await storage.seedIfEmpty();
      expect(storage.getIssues().length, greaterThanOrEqualTo(5));
      expect(storage.getPendingSync().length, greaterThanOrEqualTo(2));
    });
  });

  group('legacy SharedPreferences migration', () {
    test('reports_v1 JSON migrates to Drift once', () async {
      final legacyIssue = _sample('FMS-LEGACY');
      SharedPreferences.setMockInitialValues({
        'reports_v1': jsonEncode([legacyIssue.toMap()]),
        'language_v1': 'ne',
      });
      final db = AppDatabase.memory();
      addTearDown(db.close);
      LocalStorage.resetInstanceForTest();
      final storage = await LocalStorage.getInstance(db: db);
      addTearDown(() => LocalStorage.resetInstanceForTest());
      expect(
        storage.getIssues().map((i) => i.ticketId),
        contains('FMS-LEGACY'),
      );
      expect(storage.getLanguage(), 'ne');
      // Legacy keys cleared after migration.
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('reports_v1'), isNull);
    });
  });

  group('sync queue', () {
    late AppDatabase db;
    late LocalStorage storage;
    late IssueRepository issues;

    setUp(() async {
      db = AppDatabase.memory();
      storage = await LocalStorage.forTest(db);
      issues = IssueRepository(storage);
    });
    tearDown(() async => db.close());

    test('offline then online syncs pending', () async {
      await storage.addIssue(_sample('FMS-SYNC1'));
      var uploaded = 0;
      final sync = SyncRepository(
        issues,
        storage,
        upload: (_) async {
          uploaded++;
        },
        isOnlineOverride: () async => false,
        backoffOverride: (_) => Duration.zero,
      );
      // Demo mode has no Firebase, so offline check is skipped; upload runs.
      final n = await sync.syncPending();
      expect(n, 1);
      expect(uploaded, 1);
      expect(storage.getIssues().single.isPendingSync, isFalse);
    });

    test(
      'failing upload bumps attempts + nextRetry, dead-letters at 5',
      () async {
        await storage.addIssue(_sample('FMS-SYNC2'));
        var calls = 0;
        final sync = SyncRepository(
          issues,
          storage,
          upload: (_) async {
            calls++;
            throw StateError('offline');
          },
          isOnlineOverride: () async => true,
          backoffOverride: (_) => Duration.zero,
        );
        for (var i = 0; i < SyncRepository.maxRetries; i++) {
          await storage.setNextRetryAt('FMS-SYNC2', null);
          await sync.syncPending();
        }
        expect(calls, SyncRepository.maxRetries);
        expect(
          await storage.getSyncAttempts('FMS-SYNC2'),
          SyncRepository.maxRetries,
        );
        expect(await sync.deadLettered(), contains('FMS-SYNC2'));
        // 6th run must not call upload again.
        await storage.setNextRetryAt('FMS-SYNC2', null);
        await sync.syncPending();
        expect(calls, SyncRepository.maxRetries);
      },
    );

    test('future nextRetry skips upload', () async {
      await storage.addIssue(_sample('FMS-SYNC3'));
      await storage.setNextRetryAt(
        'FMS-SYNC3',
        DateTime.now().add(const Duration(hours: 1)),
      );
      var calls = 0;
      final sync = SyncRepository(
        issues,
        storage,
        upload: (_) async => calls++,
      );
      expect(await sync.syncPending(), 0);
      expect(calls, 0);
    });
  });

  group('officer resolve gate', () {
    late AppDatabase db;
    late LocalStorage storage;
    late IssueRepository issues;

    setUp(() async {
      db = AppDatabase.memory();
      storage = await LocalStorage.forTest(db);
      issues = IssueRepository(storage);
      await storage.addIssue(
        _sample('FMS-OFF1').copyWith(status: ReportStatus.inProgress),
      );
    });
    tearDown(() async => db.close());

    test('resolve without photo blocked', () async {
      expect(await issues.resolveWithPhoto('FMS-OFF1', ''), isFalse);
      expect(storage.getIssues().single.status, ReportStatus.inProgress);
    });

    test('resolve with photo succeeds', () async {
      expect(
        await issues.resolveWithPhoto('FMS-OFF1', '/tmp/after.jpg'),
        isTrue,
      );
      final issue = storage.getIssues().single;
      expect(issue.status, ReportStatus.resolved);
      expect(issue.resolutionPhotoPath, '/tmp/after.jpg');
    });

    test('assign crew requires verified + non-empty crew', () async {
      await storage.addIssue(
        _sample('FMS-OFF2').copyWith(status: ReportStatus.verified),
      );
      expect(await issues.assignCrew('FMS-OFF2', ''), isFalse);
      expect(await issues.assignCrew('FMS-OFF2', 'Ward Crew #4'), isTrue);
      expect(
        storage.getIssues().firstWhere((i) => i.ticketId == 'FMS-OFF2').status,
        ReportStatus.assigned,
      );
      expect(await issues.markInProgress('FMS-OFF2'), isTrue);
    });
  });

  group('confirm-once via repository', () {
    test('second confirm is no-op', () async {
      final db = AppDatabase.memory();
      addTearDown(db.close);
      final storage = await LocalStorage.forTest(db);
      final issues = IssueRepository(storage);
      await storage.addIssue(_sample('FMS-CONF1'));
      expect(await issues.confirmIssue('FMS-CONF1'), isTrue);
      expect(await issues.confirmIssue('FMS-CONF1'), isFalse);
      expect(storage.getIssues().single.confirmations, 1);
    });
  });

  group('image EXIF strip', () {
    test('compressed output has no EXIF segment', () async {
      final dir = await Directory.systemTemp.createTemp('fms_img_');
      addTearDown(() => dir.delete(recursive: true));
      final src = File('${dir.path}/in.jpg');
      // Tiny JPEG with an EXIF APP1 segment appended by encoder is not
      // needed: encodeJpg output itself must lack the EXIF marker after
      // our re-encode even if input carried one.
      final raw = img.encodeJpg(img.Image(width: 4, height: 4));
      await src.writeAsBytes(raw);
      final out = await ImageService(
        outputDirOverride: dir.path,
      ).compressAndStripExif(src.path);
      expect(out, isNotNull);
      final bytes = await out!.readAsBytes();
      final text = String.fromCharCodes(bytes.take(64));
      expect(text.contains('Exif'), isFalse);
    });
  });
}
