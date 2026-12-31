// FixMyCity — tests
// ponytail: unit tests for models and viewmodels

import 'package:flutter_test/flutter_test.dart';
import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/data/models/ward_info.dart';

void main() {
  test('Severity scoring works', () {
    final report = IssueReport(
      ticketId: 'FMS-TEST',
      category: IssueCategory.roadFootpath,
      location: Location(
        latitude: 27.7145,
        longitude: 85.3205,
        address: 'Durbar Marg',
        landmark: 'Near Bhatbhateni',
      ),
      createdAt: DateTime.now(),
    );
    report.recomputeSeverity();
    // roadFootpath(80) + landmark(15) = 95 -> critical
    expect(report.severityScore, 95);
    expect(report.severityLevel, SeverityLevel.critical);
  });

  test('Status transitions guarded', () {
    expect(
        IssueReport.canTransition(ReportStatus.submitted, ReportStatus.verified),
        true);
    expect(
        IssueReport.canTransition(ReportStatus.verified, ReportStatus.assigned),
        true);
    expect(
        IssueReport.canTransition(ReportStatus.assigned, ReportStatus.inProgress),
        true);
    expect(
        IssueReport.canTransition(ReportStatus.inProgress, ReportStatus.resolved,
            hasResolutionPhoto: true),
        true);
    expect(
        IssueReport.canTransition(ReportStatus.inProgress, ReportStatus.resolved,
            hasResolutionPhoto: false),
        false);
    expect(
        IssueReport.canTransition(ReportStatus.resolved, ReportStatus.submitted),
        false);
  });

  test('Ward full path', () {
    final w = demoWard;
    expect(w.wardNumber, 12);
    expect(w.fullPathEn.contains('Ward No. 12'), isTrue);
    expect(w.fullPathNe.contains('वडा नं. 12'), isTrue);
  });

  test('Ticket ID short form', () {
    final report = IssueReport(
      ticketId: 'FMS-2841',
      category: IssueCategory.waste,
      location: Location(latitude: 27.7, longitude: 85.3),
      createdAt: DateTime.now(),
    );
    expect(report.shortTicketId, '2841');
  });

  test('Pending sync detection', () {
    final report = IssueReport(
      ticketId: 'FMS-TEST',
      category: IssueCategory.other,
      location: Location(latitude: 27.7, longitude: 85.3),
      createdAt: DateTime.now(),
      syncedAt: null,
    );
    expect(report.isPendingSync, isTrue);

    final synced = report.copyWith(syncedAt: DateTime.now());
    expect(synced.isPendingSync, isFalse);
  });
}
