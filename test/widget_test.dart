// FixMyStreet — widget + unit tests
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixmystreet/main.dart';
import 'package:fixmystreet/models.dart';
import 'package:fixmystreet/storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App builds and shows home screen', (tester) async {
    final storage = await Storage.getInstance();
    await storage.resetAll();

    await tester.pumpWidget(FixMyStreetApp(storage: storage));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('FixMyStreet'), findsOneWidget);
    expect(find.text('Report Issue'), findsWidgets);
  });

  test('Severity scoring works', () {
    final report = CivicReport(
      ticketId: 'FMS-TEST',
      category: Category.pothole,
      lat: 28.6,
      lng: 77.2,
      address: 'Test',
      photoPath: 'test.jpg',
      nearLandmark: true,
      createdAt: DateTime.now(),
    );
    report.recomputeSeverity(demoLandmarks);
    expect(report.severityScore, 95);
    expect(report.severityLevel, SeverityLevel.critical);
  });

  test('Status transitions guarded', () {
    expect(CivicReport.canTransition(Status.submitted, Status.verified), true);
    expect(CivicReport.canTransition(Status.verified, Status.assigned), true);
    expect(CivicReport.canTransition(Status.assigned, Status.inProgress), true);
    expect(
      CivicReport.canTransition(
        Status.inProgress,
        Status.resolved,
        hasResolutionPhoto: true,
      ),
      true,
    );
    expect(
      CivicReport.canTransition(
        Status.inProgress,
        Status.resolved,
        hasResolutionPhoto: false,
      ),
      false,
    );
    expect(CivicReport.canTransition(Status.resolved, Status.submitted), false);
  });
}
