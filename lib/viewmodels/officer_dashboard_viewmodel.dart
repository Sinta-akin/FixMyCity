// FixMyStreet — Officer Dashboard ViewModel
// ponytail: officer dashboard state + severity-based prioritization

import 'package:fixmycity/viewmodels/base_viewmodel.dart';
import 'package:fixmycity/core/utils/locale_format.dart';
import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/data/repositories/auth_repository.dart';
import 'package:fixmycity/data/repositories/issue_repository.dart';

class OfficerDashboardViewModel extends BaseViewModel {
  OfficerDashboardViewModel(this._issueRepository, [this._authRepository]);
  final IssueRepository _issueRepository;
  final AuthRepository? _authRepository;

  LocaleFormat get localeFormat {
    final p = _authRepository?.getProfile();
    return LocaleFormat(
      useNepaliNumerals: p?.useNepaliNumerals ?? false,
      useBsDates: p?.useBsDates ?? false,
    );
  }

  List<IssueReport> _issues = [];

  List<IssueReport> get issues => _issues;
  int get totalCount => _issueRepository.getTotalCount();
  int get resolvedCount => _issueRepository.getResolvedCount();
  int get slaBreachCount => _issueRepository.getSLABreaches();

  int get prioritizedIssueCount => _issues.length;

  double get avgResolutionHours => _issueRepository.getAvgResolutionHours();
  int get resolvedPercent =>
      totalCount > 0 ? (resolvedCount / totalCount * 100).round() : 0;

  List<IssueReport> get prioritizedIssues {
    return _issueRepository
        .getIssues()
        .where((i) => i.status != ReportStatus.resolved)
        .toList();
  }

  Future<void> load() async {
    await runAsync(() async {
      _issues = _issueRepository.getIssues();
      notifyListeners();
    });
  }

  Future<void> refresh() => load();

  /// Assign a crew to a verified issue and move it to Assigned.
  Future<bool> assignCrew(String ticketId, String crew) async {
    final ok = await _issueRepository.assignCrew(ticketId, crew);
    if (ok) await load();
    return ok;
  }

  /// Mark an assigned issue In Progress.
  Future<bool> markInProgress(String ticketId) async {
    final ok = await _issueRepository.markInProgress(ticketId);
    if (ok) await load();
    return ok;
  }

  /// Resolve with photo proof. Blocked until a photo path is given
  /// (client guard; Firestore rules enforce server-side too).
  Future<bool> resolve(String ticketId, String photoPath) async {
    final ok = await _issueRepository.resolveWithPhoto(ticketId, photoPath);
    if (ok) await load();
    return ok;
  }

  bool hasResolutionPhoto(String ticketId) {
    for (final issue in _issues) {
      if (issue.ticketId == ticketId) {
        return issue.resolutionPhotoPath?.isNotEmpty ?? false;
      }
    }
    return false;
  }
}
