// FixMyStreet — Profile ViewModel
// ponytail: profile, points, badges, language, role toggle

import 'package:fixmycity/viewmodels/base_viewmodel.dart';
import 'package:fixmycity/data/models/user_profile.dart';
import 'package:fixmycity/data/repositories/auth_repository.dart';
import 'package:fixmycity/data/repositories/issue_repository.dart';

class ProfileViewModel extends BaseViewModel {
  ProfileViewModel(this._authRepository, this._issueRepository);
  final AuthRepository _authRepository;
  final IssueRepository _issueRepository;

  UserProfile _profile = UserProfile();
  bool _isOfficerMode = false;
  bool _isDarkMode = false;

  UserProfile get profile => _profile;
  bool get isOfficerMode => _isOfficerMode;
  bool get isDarkMode => _isDarkMode;
  String get language => _profile.language;
  String get displayName => _profile.name;
  int get points => _profile.points;
  List<String> get badges => _profile.badges;

  Future<void> load() async {
    await runAsync(() async {
      _profile = _authRepository.getProfile();
      _isDarkMode = _profile.isDarkMode;
      notifyListeners();
    });
  }

  void toggleLanguage() {
    final newLang = _profile.language == 'en' ? 'ne' : 'en';
    _profile = _profile.copyWith(language: newLang);
    _authRepository.setLanguage(newLang);
    notifyListeners();
  }

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    _profile = _profile.copyWith(isDarkMode: _isDarkMode);
    _authRepository.setLanguage(_profile.language); // save profile
    notifyListeners();
  }

  void toggleOfficerMode() {
    _isOfficerMode = !_isOfficerMode;
    notifyListeners();
  }

  Future<void> resetDemoData() async {
    await runAsync(() async {
      await _authRepository.resetAll();
      _profile = _authRepository.getProfile();
      notifyListeners();
      setSuccess('Demo data reset');
    });
  }

  int get pendingSyncCount => _issueRepository.getPendingSync().length;
}
