// FixMyStreet — Riverpod Providers
// ponytail: state management via Riverpod

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fixmycity/data/repositories/issue_repository.dart';
import 'package:fixmycity/data/repositories/local_storage.dart';
import 'package:fixmycity/data/repositories/location_repository.dart';
import 'package:fixmycity/data/repositories/auth_repository.dart';
import 'package:fixmycity/viewmodels/splash_viewmodel.dart';
import 'package:fixmycity/viewmodels/report_issue_viewmodel.dart';
import 'package:fixmycity/viewmodels/map_viewmodel.dart';
import 'package:fixmycity/viewmodels/profile_viewmodel.dart';
import 'package:fixmycity/data/repositories/sync_repository.dart';
import 'package:fixmycity/viewmodels/officer_dashboard_viewmodel.dart';

// DI providers — overridden in main() after AppDI.init() with real instance.
final localStorageProvider = Provider<LocalStorage>((ref) {
  throw UnimplementedError(
    'localStorageProvider must be overridden in ProviderScope',
  );
});

final issueRepositoryProvider = Provider<IssueRepository>((ref) {
  final storage = ref.watch(localStorageProvider);
  return IssueRepository(storage);
});

final locationRepositoryProvider = Provider<LocationRepository>((ref) {
  final storage = ref.watch(localStorageProvider);
  return LocationRepository(storage);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final storage = ref.watch(localStorageProvider);
  return AuthRepository(storage);
});

// ViewModels (not ideal for Riverpod but matches current pattern)
final splashViewModelProvider = Provider<SplashViewModel>((ref) {
  final repo = ref.watch(issueRepositoryProvider);
  return SplashViewModel(repo);
});

final reportIssueViewModelProvider = Provider<ReportIssueViewModel>((ref) {
  final repo = ref.watch(issueRepositoryProvider);
  final locRepo = ref.watch(locationRepositoryProvider);
  return ReportIssueViewModel(repo, locRepo);
});

final mapViewmodelProvider = Provider<MapViewModel>((ref) {
  final repo = ref.watch(issueRepositoryProvider);
  return MapViewModel(repo);
});

final profileViewModelProvider = Provider<ProfileViewModel>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  final issueRepo = ref.watch(issueRepositoryProvider);
  return ProfileViewModel(authRepo, issueRepo);
});

final officerDashboardViewModelProvider = Provider<OfficerDashboardViewModel>((
  ref,
) {
  final repo = ref.watch(issueRepositoryProvider);
  return OfficerDashboardViewModel(repo);
});

final syncRepositoryProvider = Provider<SyncRepository>((ref) {
  final issues = ref.watch(issueRepositoryProvider);
  final storage = ref.watch(localStorageProvider);
  return SyncRepository(issues, storage);
});
