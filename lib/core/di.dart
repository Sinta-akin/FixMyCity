// FixMyStreet — Dependency Injection
// ponytail: manual DI, no get_it or injectable

import 'package:fixmycity/data/repositories/auth_repository.dart';
import 'package:fixmycity/data/repositories/issue_repository.dart';
import 'package:fixmycity/data/repositories/location_repository.dart';
import 'package:fixmycity/data/repositories/local_storage.dart';

class AppDI {
  AppDI._();
  static AppDI? _instance;
  static AppDI get instance => _instance!;

  late final LocalStorage localStorage;
  late final IssueRepository issueRepository;
  late final LocationRepository locationRepository;
  late final AuthRepository authRepository;

  static Future<void> init() async {
    _instance = AppDI._();
    final storage = await LocalStorage.getInstance();
    _instance!..localStorage = storage
      ..issueRepository = IssueRepository(storage)
      ..locationRepository = LocationRepository(storage)
      ..authRepository = AuthRepository(storage);
    await _instance!.issueRepository.seedIfEmpty();
  }
}
