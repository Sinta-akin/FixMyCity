// FixMyStreet — Map ViewModel
// ponytail: map pins, filters, cluster state

import 'package:fixmycity/viewmodels/base_viewmodel.dart';
import 'package:latlong2/latlong.dart';
import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/data/repositories/issue_repository.dart';

class MapViewModel extends BaseViewModel {
  MapViewModel(this._issueRepository);
  final IssueRepository _issueRepository;

  List<IssueReport> _issues = [];
  IssueCategory? _categoryFilter;
  bool _showResolved = true;
  bool _showCriticalOnly = false;
  LatLng? _center;
  final double _zoom = 15.0;

  List<IssueReport> get issues => _issues;
  IssueCategory? get categoryFilter => _categoryFilter;
  bool get showResolved => _showResolved;
  bool get showCriticalOnly => _showCriticalOnly;
  LatLng? get center => _center;
  double get zoom => _zoom;

  List<IssueReport> get visibleIssues {
    var list = _issues;
    if (_categoryFilter != null) {
      list = list.where((i) => i.category == _categoryFilter).toList();
    }
    if (_showCriticalOnly) {
      list = list
          .where((i) => i.severityLevel == SeverityLevel.critical)
          .toList();
    }
    if (!_showResolved) {
      list = list.where((i) => i.status != ReportStatus.resolved).toList();
    }
    return list;
  }

  Future<void> load() async {
    await runAsync(() async {
      _issues = _issueRepository.getIssues();
      if (_issues.isNotEmpty) {
        final first = _issues.first;
        _center = LatLng(first.location.latitude, first.location.longitude);
      }
      notifyListeners();
    });
  }

  void setCenter(LatLng position) {
    _center = position;
    notifyListeners();
  }

  void setCategoryFilter(IssueCategory? category) {
    _categoryFilter = category;
    notifyListeners();
  }

  void setShowResolved(bool value) {
    _showResolved = value;
    notifyListeners();
  }

  void setShowCriticalOnly(bool value) {
    _showCriticalOnly = value;
    notifyListeners();
  }

  Future<void> refresh() => load();
}
