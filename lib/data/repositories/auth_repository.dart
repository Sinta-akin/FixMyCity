// FixMyStreet — Auth / Profile Repository
// ponytail: user profile persistence behind one interface

import 'package:fixmycity/data/models/user_profile.dart';
import 'package:fixmycity/data/repositories/local_storage.dart';

class AuthRepository {
  AuthRepository(this._storage);
  final LocalStorage _storage;

  UserProfile getProfile() => _storage.getProfile();

  Future<void> saveProfile(UserProfile profile) async {
    await _storage.saveProfile(profile);
  }

  Future<void> addPoints(int pts) async {
    await _storage.addPoints(pts);
  }

  Future<void> addBadge(String badge) async {
    await _storage.addBadge(badge);
  }

  String getLanguage() => _storage.getLanguage();

  Future<void> setLanguage(String lang) async {
    await _storage.setLanguage(lang);
  }

  Future<void> resetAll() async {
    await _storage.resetAll();
  }
}
