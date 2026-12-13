// FixMyStreet — Profile ViewModel
// ponytail: profile, points, badges, language, role toggle

import 'package:fixmycity/viewmodels/base_viewmodel.dart';
import 'package:fixmycity/core/utils/locale_format.dart';
import 'package:fixmycity/data/models/user_profile.dart';
import 'package:fixmycity/data/repositories/auth_repository.dart';
import 'package:fixmycity/data/repositories/issue_repository.dart';

class ProfileViewModel extends BaseViewModel {
  ProfileViewModel(this._authRepository, this._issueRepository);
  final AuthRepository _authRepository;
  final IssueRepository _issueRepository;

  UserProfile _profile = UserProfile();
  bool get isOfficerMode => _profile.isOfficer;
  bool _isDarkMode = false;

  UserProfile get profile => _profile;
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
    _authRepository.saveProfile(_profile);
    notifyListeners();
  }

  // Role comes from server claim only (Cloud Function / custom claim).
  // Client toggle removed per honesty rules; no-op kept for call-site compat.
  void toggleOfficerMode() {}

  Future<void> resetDemoData() async {
    // Demo-only (dev builds). Hidden in release via profile view guard.
    await runAsync(() async {
      await _authRepository.resetAll();
      _profile = _authRepository.getProfile();
      notifyListeners();
      setSuccess('Demo data reset');
    });
  }

  Future<void> setNepaliNumerals(bool v) async {
    _profile = _profile.copyWith(useNepaliNumerals: v);
    await _authRepository.saveProfile(_profile);
    notifyListeners();
  }

  Future<void> setBsDates(bool v) async {
    _profile = _profile.copyWith(useBsDates: v);
    await _authRepository.saveProfile(_profile);
    notifyListeners();
  }

  Future<void> setFlagSecure(bool v) async {
    _profile = _profile.copyWith(flagSecure: v);
    await _authRepository.saveProfile(_profile);
    notifyListeners();
  }

  bool get useNepaliNumerals => _profile.useNepaliNumerals;
  bool get useBsDates => _profile.useBsDates;
  bool get flagSecure => _profile.flagSecure;

  LocaleFormat get localeFormat => LocaleFormat(
    useNepaliNumerals: _profile.useNepaliNumerals,
    useBsDates: _profile.useBsDates,
  );

  int get pendingSyncCount => _issueRepository.getPendingSync().length;
}
