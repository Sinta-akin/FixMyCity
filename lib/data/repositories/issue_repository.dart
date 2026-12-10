// FixMyStreet — Issue Repository
// ponytail: all issue persistence logic behind one interface

import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/data/models/ward_info.dart';
import 'package:fixmycity/data/repositories/local_storage.dart';

class IssueRepository {
  IssueRepository(this._storage);
  final LocalStorage _storage;

  List<IssueReport> getIssues({ReportStatus? status, IssueCategory? category}) {
    var issues = _storage.getIssues();
    if (status != null) {
      issues = issues.where((i) => i.status == status).toList();
    }
    if (category != null) {
      issues = issues.where((i) => i.category == category).toList();
    }
    issues.sort((a, b) {
      final sa = a.severityScore;
      final sb = b.severityScore;
      if (sb != sa) return sb.compareTo(sa);
      return b.createdAt.compareTo(a.createdAt);
    });
    return issues;
  }

  List<IssueReport> getPendingSync() => _storage.getPendingSync();

  Future<void> addIssue(IssueReport issue) async {
    issue.recomputeSeverity();
    await _storage.addIssue(issue);
  }

  Future<void> updateIssue(IssueReport issue) async {
    issue.recomputeSeverity();
    await _storage.updateIssue(issue);
  }

  Future<void> confirmIssue(String ticketId) async {
    final issues = _storage.getIssues();
    final idx = issues.indexWhere((i) => i.ticketId == ticketId);
    if (idx < 0) return;
    final issue = issues[idx];
    issues[idx] = issue.copyWith(
      confirmations: issue.confirmations + 1,
    );
    issues[idx].recomputeSeverity();
    await _storage.saveIssues(issues);
  }

  Future<void> transitionStatus(
    String ticketId,
    ReportStatus newStatus, {
    bool hasResolutionPhoto = false,
  }) async {
    final issue = _getIssue(ticketId);
    if (!IssueReport.canTransition(
      issue.status,
      newStatus,
      hasResolutionPhoto: hasResolutionPhoto,
    )) {
      return;
    }
    final issues = _storage.getIssues();
    final idx = issues.indexWhere((i) => i.ticketId == ticketId);
    if (idx < 0) return;
    issues[idx] = issues[idx].copyWith(status: newStatus);
    issues[idx].recomputeSeverity();
    await _storage.saveIssues(issues);
  }

  IssueReport _getIssue(String ticketId) {
    final issues = _storage.getIssues();
    final issue = issues.firstWhere((i) => i.ticketId == ticketId);
    return issue;
  }

  IssueReport? getIssue(String ticketId) {
    return _storage.getIssues().firstWhere(
      (i) => i.ticketId == ticketId,
      orElse: () => throw StateError('Issue $ticketId not found'),
    );
  }

  Future<void> markSynced(String ticketId) async {
    await _storage.markSynced(ticketId);
  }

  Future<void> seedIfEmpty() async {
    await _storage.seedIfEmpty();
  }

  Future<void> resetAll() async {
    await _storage.resetAll();
  }

  Ward? getWard() => _storage.getWard();

  int getResolvedCount() => _storage.getIssues()
      .where((i) => i.status == ReportStatus.resolved)
      .length;

  int getTotalCount() => _storage.getIssues().length;

  double getAvgResolutionHours() {
    final resolved = _storage.getIssues()
        .where((i) => i.status == ReportStatus.resolved && i.updatedAt != null);
    if (resolved.isEmpty) return 0;
    final totalHours = resolved.fold<double>(
      0,
      (sum, i) => sum + i.updatedAt!.difference(i.createdAt).inHours.toDouble(),
    );
    return totalHours / resolved.length;
  }

  int getSLABreaches() {
    final now = DateTime.now();
    return _storage.getIssues().where((i) {
      if (i.status == ReportStatus.resolved) return false;
      if (i.severityLevel != SeverityLevel.critical) return false;
      return now.difference(i.createdAt).inHours > 48;
    }).length;
  }
}
