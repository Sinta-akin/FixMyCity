// FixMyStreet — Splash ViewModel
// ponytail: startup orchestration without blocking UI; no force-unwraps

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:fixmycity/core/di.dart';
import 'package:fixmycity/data/repositories/issue_repository.dart';

class SplashViewModel extends ChangeNotifier {
  SplashViewModel(this._issueRepository);
  final IssueRepository _issueRepository;

  bool _initialized = false;
  String? _error;
  bool get initialized => _initialized;
  bool get hasError => _error != null;

  Future<void> initialize() async {
    _error = null;
    try {
      await _issueRepository.seedIfEmpty();
      _initialized = true;
    } catch (e) {
      _error = e.toString();
      _initialized = true;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
