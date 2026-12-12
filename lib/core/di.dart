// FixMyStreet — Dependency Injection
// ponytail: manual DI, no get_it or injectable

import 'dart:async';

import 'package:fixmycity/core/security/token_store.dart';
import 'package:fixmycity/data/repositories/auth_repository.dart';
import 'package:fixmycity/data/repositories/issue_repository.dart';
import 'package:fixmycity/data/repositories/location_repository.dart';
import 'package:fixmycity/data/repositories/local_storage.dart';
import 'package:fixmycity/data/repositories/sync_repository.dart';
import 'package:fixmycity/viewmodels/splash_viewmodel.dart';

class AppDI {
  AppDI._();
  static AppDI? _instance;
  static AppDI get instance {
    if (_instance == null) {
      throw StateError(
        'AppDI.init() must be called before accessing FixMyCity.instance',
      );
    }
    return _instance!;
  }

  late final LocalStorage localStorage;
  late final IssueRepository issueRepository;
  late final LocationRepository locationRepository;
  late final AuthRepository authRepository;
  late final SyncRepository syncRepository;
  late final TokenStore tokenStore;
  late final SplashViewModel splashViewModel;

  static Future<void> init({TokenStore? tokenStore}) async {
    _instance = AppDI._();
    final storage = await LocalStorage.getInstance();
    _instance!.localStorage = storage;
    _instance!.issueRepository = IssueRepository(storage);
    _instance!.locationRepository = LocationRepository(storage);
    _instance!.authRepository = AuthRepository(storage);
    _instance!.tokenStore = tokenStore ?? SecureTokenStore();
    _instance!.syncRepository = SyncRepository(
      _instance!.issueRepository,
      storage,
    );
    _instance!.splashViewModel = SplashViewModel(_instance!.issueRepository);
    await _instance!.issueRepository.seedIfEmpty();
    await _instance!.splashViewModel.initialize();
    // Best-effort: flush offline queue on start when online.
    unawaited(_instance!.syncRepository.syncPending());
  }
}
