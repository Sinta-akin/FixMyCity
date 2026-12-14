// FixMyStreet — Dependency Injection
// ponytail: manual DI, no get_it or injectable

import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:fixmycity/core/config.dart';
import 'package:fixmycity/core/security/token_store.dart';
import 'package:fixmycity/data/models/user_profile.dart';
import 'package:fixmycity/data/repositories/auth_repository.dart';
import 'package:fixmycity/data/repositories/firebase_auth_repository.dart';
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
        'AppDI.init() must be called before accessing AppDI.instance',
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

  /// Firebase auth (Google + email link). Null in demo mode.
  FirebaseAuthRepository? firebaseAuthOrNull;

  FirebaseAuthRepository get firebaseAuth {
    final a = firebaseAuthOrNull;
    if (a == null) {
      throw StateError('FirebaseAuthRepository unavailable (demo mode?)');
    }
    return a;
  }

  bool get isFirebaseAuthReady => firebaseAuthOrNull != null;

  /// Session-scoped "continue without account" (sign-in screen skip).
  /// Router guard treats skip as signed-out browsing: local features work,
  /// remote sync stays queued until real sign-in.
  bool skipSignInThisSession = false;
  void markSkippedSignIn() => skipSignInThisSession = true;

  /// Pending email-link URI awaiting email entry (cross-device flow).
  String? pendingEmailLink;

  StreamSubscription<Uri>? _linkSub;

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

    if (hasFirebaseConfig) {
      _instance!.firebaseAuthOrNull = FirebaseAuthRepository(
        tokenStore: _instance!.tokenStore,
      );
      await _instance!._wireEmailLinks();
      // Signed-in user returning: pick up server role claim (officer gate).
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        unawaited(_instance!._syncRoleFromClaims(user));
      }
    }

    await _instance!.issueRepository.seedIfEmpty();
    await _instance!.splashViewModel.initialize();
    // Best-effort: flush offline queue on start when online.
    unawaited(_instance!.syncRepository.syncPending());
  }

  /// Listen for incoming email-sign-in links (cold start + warm).
  /// Same-device links complete immediately; cross-device links stash the
  /// URI for the sign-in screen to ask for the email.
  Future<void> _wireEmailLinks() async {
    final links = AppLinks();
    try {
      final initial = await links.getInitialLink();
      if (initial != null) await _handleEmailLink(initial.toString());
    } catch (_) {
      // No initial link / platform error: warm stream still covers it.
    }
    _linkSub = links.uriLinkStream.listen((uri) {
      unawaited(_handleEmailLink(uri.toString()));
    });
  }

  Future<void> _handleEmailLink(String link) async {
    final auth = firebaseAuthOrNull;
    if (auth == null || !auth.isEmailSignInLink(link)) return;
    try {
      await auth.completeEmailLink(link);
      await syncRepository.syncPending();
    } on EmailLinkNeedsEmailException {
      pendingEmailLink = link;
    } catch (_) {
      // Invalid/expired link: sign-in screen surfaces generic error.
    }
  }

  /// Reflect server custom-claim role into the local profile so the
  /// officer gate (router) works without a client-side toggle.
  Future<void> _syncRoleFromClaims(User user) async {
    try {
      final role = await firebaseAuthOrNull!.userRole(user);
      final profile = authRepository.getProfile();
      final isOfficer = role == 'officer';
      if (profile.isOfficer != isOfficer) {
        await authRepository.saveProfile(
          profile.copyWith(
            role: isOfficer ? UserRole.officer : UserRole.citizen,
          ),
        );
      }
    } catch (_) {
      // Offline / expired token: keep last known role.
    }
  }

  void dispose() {
    _linkSub?.cancel();
  }
}
