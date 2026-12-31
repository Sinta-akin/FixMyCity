// FixMyStreet — Officer Dashboard ViewModel
// ponytail: officer dashboard state + severity-based prioritization

import 'package:fixmycity/viewmodels/base_viewmodel.dart';
import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/data/repositories/issue_repository.dart';

class OfficerDashboardViewModel extends BaseViewModel {
  OfficerDashboardViewModel(this._issueRepository);
  final IssueRepository _issueRepository;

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
}
