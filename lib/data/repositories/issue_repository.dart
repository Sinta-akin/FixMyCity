// FixMyStreet — Issue Repository
// ponytail: all issue persistence logic behind one interface

import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/data/models/ward.dart';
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
    // Points + badges: Cloud Function writes them in prod (see
    // functions/src/index.ts onIssueCreated). Local mirror is demo-only;
    // in prod builds it is overwritten by the server profile on sync.
    final profile = _storage.getProfile();
    profile.addPoints(10);
    if (!profile.badges.contains('first_report')) {
      profile.badges.add('first_report');
    }
    _awardBadges(profile);
    await _storage.saveProfile(profile);
  }

  /// Officer: assign crew + move to assigned. Server-validated in prod.
  Future<bool> assignCrew(String ticketId, String crew) async {
    if (crew.trim().isEmpty) return false;
    final issues = _storage.getIssues();
    final idx = issues.indexWhere((i) => i.ticketId == ticketId);
    if (idx < 0) return false;
    if (!IssueReport.canTransition(issues[idx].status, ReportStatus.assigned)) {
      return false;
    }
    issues[idx] = issues[idx].copyWith(status: ReportStatus.assigned);
    issues[idx].recomputeSeverity();
    await _storage.saveIssues(issues);
    return true;
  }

  /// Officer: mark in-progress (after assignment).
  Future<bool> markInProgress(String ticketId) async {
    final issues = _storage.getIssues();
    final idx = issues.indexWhere((i) => i.ticketId == ticketId);
    if (idx < 0) return false;
    if (!IssueReport.canTransition(
      issues[idx].status,
      ReportStatus.inProgress,
    )) {
      return false;
    }
    issues[idx] = issues[idx].copyWith(status: ReportStatus.inProgress);
    issues[idx].recomputeSeverity();
    await _storage.saveIssues(issues);
    return true;
  }

  /// Officer: upload resolution proof then resolve. Blocked until a
  /// resolution photo exists (client guard; Firestore rules + function
  /// enforce server-side too).
  Future<bool> resolveWithPhoto(String ticketId, String photoPath) async {
    if (photoPath.isEmpty) return false;
    final issues = _storage.getIssues();
    final idx = issues.indexWhere((i) => i.ticketId == ticketId);
    if (idx < 0) return false;
    final withPhoto = issues[idx].copyWith(resolutionPhotoPath: photoPath);
    if (!IssueReport.canTransition(
      withPhoto.status,
      ReportStatus.resolved,
      hasResolutionPhoto: true,
    )) {
      return false;
    }
    issues[idx] = withPhoto.copyWith(status: ReportStatus.resolved);
    issues[idx].recomputeSeverity();
    await _storage.saveIssues(issues);
    return true;
  }

  void _awardBadges(dynamic profile) {
    final issues = _storage.getIssues();
    final roadCount = issues
        .where((i) => i.category == IssueCategory.roadFootpath)
        .length;
    final wasteCount = issues
        .where((i) => i.category == IssueCategory.waste)
        .length;
    final waterCount = issues
        .where((i) => i.category == IssueCategory.water)
        .length;
    void tryAdd(String id, bool cond) {
      if (cond && !profile.badges.contains(id)) profile.badges.add(id);
    }

    tryAdd('first_report', issues.isNotEmpty);
    tryAdd('road_watcher', roadCount >= 5);
    tryAdd('water_saver', waterCount >= 3);
    tryAdd('garbage_warrior', wasteCount >= 5);
    tryAdd('five_hundred_club', (profile.points as int) >= 500);
    tryAdd('ward_champion', (profile.points as int) >= 1000);
  }

  Future<void> updateIssue(IssueReport issue) async {
    issue.recomputeSeverity();
    await _storage.updateIssue(issue);
  }

  /// Confirm once per user. Returns true if newly confirmed.
  /// In prod, Cloud Function enforces server-side; local set is UX guard.
  Future<bool> confirmIssue(String ticketId) async {
    final profile = _storage.getProfile();
    if (profile.hasConfirmed(ticketId)) return false;
    final issues = _storage.getIssues();
    final idx = issues.indexWhere((i) => i.ticketId == ticketId);
    if (idx < 0) return false;
    profile.markConfirmed(ticketId);
    profile.addPoints(5);
    await _storage.saveProfile(profile);
    final issue = issues[idx];
    issues[idx] = issue.copyWith(confirmations: issue.confirmations + 1);
    issues[idx].recomputeSeverity();
    await _storage.saveIssues(issues);
    return true;
  }

  bool hasUserConfirmed(String ticketId) =>
      _storage.getProfile().hasConfirmed(ticketId);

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

  int getResolvedCount() => _storage
      .getIssues()
      .where((i) => i.status == ReportStatus.resolved)
      .length;

  int getTotalCount() => _storage.getIssues().length;

  double getAvgResolutionHours() {
    final resolved = _storage.getIssues().where(
      (i) => i.status == ReportStatus.resolved && i.updatedAt != null,
    );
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
