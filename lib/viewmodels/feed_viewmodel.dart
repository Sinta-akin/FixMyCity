// FixMyStreet — Feed ViewModel
// ponytail: home screen state + issue filtering

import 'package:fixmycity/viewmodels/base_viewmodel.dart';
import 'package:fixmycity/core/utils/locale_format.dart';
import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/data/repositories/issue_repository.dart';
import 'package:fixmycity/data/repositories/auth_repository.dart';

enum FeedSort { newest, oldest, severity }

class FeedViewModel extends BaseViewModel {
  FeedViewModel(this._issueRepository, this._authRepository);
  final IssueRepository _issueRepository;
  final AuthRepository _authRepository;

  List<IssueReport> _issues = [];
  ReportStatus? _statusFilter;
  IssueCategory? _categoryFilter;
  FeedSort _sort = FeedSort.newest;
  bool _showResolved = true;

  List<IssueReport> get issues => _issues;
  ReportStatus? get statusFilter => _statusFilter;
  IssueCategory? get categoryFilter => _categoryFilter;
  FeedSort get sort => _sort;
  bool get showResolved => _showResolved;

  int get totalCount => _issueRepository.getTotalCount();
  int get resolvedCount => _issueRepository.getResolvedCount();
  int get pendingSyncCount => _issueRepository.getPendingSync().length;
  List<IssueReport> get pendingSyncIssues => _issueRepository.getPendingSync();
  int get slaBreachCount => _issueRepository.getSLABreaches();

  String get language => _authRepository.getLanguage();

  LocaleFormat get localeFormat {
    final p = _authRepository.getProfile();
    return LocaleFormat(
      useNepaliNumerals: p.useNepaliNumerals,
      useBsDates: p.useBsDates,
    );
  }

  void toggleLanguage() {
    final currentLang = _authRepository.getLanguage();
    final newLang = currentLang == 'en' ? 'ne' : 'en';
    _authRepository.setLanguage(newLang);
    notifyListeners();
  }

  List<IssueReport> get filteredIssues {
    var list = _issues;
    if (_statusFilter != null) {
      list = list.where((i) => i.status == _statusFilter).toList();
    }
    if (_categoryFilter != null) {
      list = list.where((i) => i.category == _categoryFilter).toList();
    }
    if (!_showResolved) {
      list = list.where((i) => i.status != ReportStatus.resolved).toList();
    }
    switch (_sort) {
      case FeedSort.newest:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case FeedSort.oldest:
        list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      case FeedSort.severity:
        list.sort((a, b) => b.severityScore.compareTo(a.severityScore));
    }
    return list;
  }

  List<IssueReport> get criticalNearby {
    return _issues
        .where(
          (i) =>
              i.severityLevel == SeverityLevel.critical &&
              i.status != ReportStatus.resolved,
        )
        .take(3)
        .toList();
  }

  Future<void> load() async {
    await runAsync(() async {
      _issues = _issueRepository.getIssues();
      notifyListeners();
    });
  }

  void setStatusFilter(ReportStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setCategoryFilter(IssueCategory? category) {
    _categoryFilter = category;
    notifyListeners();
  }

  void setSort(FeedSort sort) {
    _sort = sort;
    notifyListeners();
  }

  void toggleResolved(bool show) {
    _showResolved = show;
    notifyListeners();
  }

  Future<void> refresh() => load();

  Future<void> resetAll() async {
    await runAsync(() async {
      await _issueRepository.resetAll();
      _issues = _issueRepository.getIssues();
      notifyListeners();
    });
  }
}
