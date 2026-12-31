// Integration flows (run with `flutter test integration_test/` or on device):
// 1. Report offline → sync queue drains
// 2. Confirm once
// 3. Officer resolve requires photo
// These exercise Drift + repositories directly (no Firebase needed).
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:fixmycity/core/db/app_database.dart';
import 'package:fixmycity/data/repositories/issue_repository.dart';
import 'package:fixmycity/data/repositories/local_storage.dart';
import 'package:fixmycity/data/repositories/sync_repository.dart';
import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/data/models/location.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('offline report syncs when back online', (tester) async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    final storage = await LocalStorage.forTest(db);
    final issues = IssueRepository(storage);
    final sync = SyncRepository(
      issues,
      storage,
      upload: (_) async {},
      isOnlineOverride: () async => true,
      backoffOverride: (_) => Duration.zero,
    );

    await issues.addIssue(
      IssueReport(
        ticketId: 'FMS-IT1',
        category: IssueCategory.waste,
        location: Location(latitude: 27.71, longitude: 85.31),
        description: 'Garbage pile',
        createdAt: DateTime.now(),
        ward: demoWard,
      ),
    );
    expect(storage.getPendingSync(), isNotEmpty);
    expect(await sync.syncPending(), 1);
    expect(storage.getPendingSync(), isEmpty);
  });

  testWidgets('confirm once only', (tester) async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    final storage = await LocalStorage.forTest(db);
    final issues = IssueRepository(storage);
    await storage.addIssue(
      IssueReport(
        ticketId: 'FMS-IT2',
        category: IssueCategory.water,
        location: Location(latitude: 27.71, longitude: 85.31),
        createdAt: DateTime.now(),
        ward: demoWard,
      ),
    );
    expect(await issues.confirmIssue('FMS-IT2'), isTrue);
    expect(await issues.confirmIssue('FMS-IT2'), isFalse);
  });

  testWidgets('officer resolve blocked without photo', (tester) async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    final storage = await LocalStorage.forTest(db);
    final issues = IssueRepository(storage);
    await storage.addIssue(
      IssueReport(
        ticketId: 'FMS-IT3',
        category: IssueCategory.roadFootpath,
        location: Location(latitude: 27.71, longitude: 85.31),
        status: ReportStatus.inProgress,
        createdAt: DateTime.now(),
        ward: demoWard,
      ),
    );
    expect(await issues.resolveWithPhoto('FMS-IT3', ''), isFalse);
    expect(await issues.resolveWithPhoto('FMS-IT3', '/tmp/a.jpg'), isTrue);
  });
}
