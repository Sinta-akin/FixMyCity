// FixMyStreet — storage layer (SharedPreferences only)
// ponytail: no hive, no codegen, no build_runner — just JSON in prefs

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class Storage {
  Storage._(this._prefs);
  static Storage? _instance;
  final SharedPreferences _prefs;

  static Future<Storage> getInstance() async {
    _instance ??= Storage._(await SharedPreferences.getInstance());
    return _instance!;
  }

  // Keys
  static const _kReports = 'reports_v1';
  static const _kProfile = 'profile_v1';
  static const _kLanguage = 'language_v1';
  static const _kDraft = 'draft_report_v1';

  /// All reports (synced + pending)
  List<CivicReport> getReports() {
    final json = _prefs.getString(_kReports);
    if (json == null) return [];
    final list = jsonDecode(json) as List;
    return list
        .map((e) => CivicReport.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveReports(List<CivicReport> reports) async {
    await _prefs.setString(
      _kReports,
      jsonEncode(reports.map((r) => r.toJson()).toList()),
    );
  }

  Future<void> addReport(CivicReport report) async {
    final reports = getReports()..insert(0, report);
    await saveReports(reports);
  }

  Future<void> updateReport(CivicReport updated) async {
    final reports = getReports();
    final idx = reports.indexWhere((r) => r.ticketId == updated.ticketId);
    if (idx >= 0) {
      reports[idx] = updated;
      await saveReports(reports);
    }
  }

  /// Pending sync queue (reports with syncedAt == null)
  List<CivicReport> getPendingSync() =>
      getReports().where((r) => r.syncedAt == null).toList();

  /// Mark report as synced
  Future<void> markSynced(String ticketId) async {
    final reports = getReports();
    final idx = reports.indexWhere((r) => r.ticketId == ticketId);
    if (idx >= 0) {
      reports[idx] = CivicReport(
        ticketId: reports[idx].ticketId,
        category: reports[idx].category,
        lat: reports[idx].lat,
        lng: reports[idx].lng,
        address: reports[idx].address,
        photoPath: reports[idx].photoPath,
        description: reports[idx].description,
        severityScore: reports[idx].severityScore,
        severityLevel: reports[idx].severityLevel,
        status: reports[idx].status,
        confirmations: reports[idx].confirmations,
        wardId: reports[idx].wardId,
        nearLandmark: reports[idx].nearLandmark,
        resolutionPhotoPath: reports[idx].resolutionPhotoPath,
        createdAt: reports[idx].createdAt,
        updatedAt: reports[idx].updatedAt,
        syncedAt: DateTime.now(),
      );
      await saveReports(reports);
    }
  }

  /// Profile
  UserProfile getProfile() {
    final json = _prefs.getString(_kProfile);
    return json != null
        ? UserProfile.fromJson(jsonDecode(json) as Map<String, dynamic>)
        : UserProfile();
  }

  Future<void> saveProfile(UserProfile p) async {
    await _prefs.setString(_kProfile, jsonEncode(p.toJson()));
  }

  Future<void> addPoints(int pts) async {
    final p = getProfile()..addPoints(pts);
    await saveProfile(p);
  }

  Future<void> addBadge(String badge) async {
    final p = getProfile();
    if (!p.badges.contains(badge)) {
      p.badges.add(badge);
      await saveProfile(p);
    }
  }

  /// Language
  String getLanguage() => _prefs.getString(_kLanguage) ?? 'en';

  Future<void> setLanguage(String lang) async {
    await _prefs.setString(_kLanguage, lang);
  }

  /// Draft report (survives app kill)
  Map<String, dynamic>? getDraft() {
    final json = _prefs.getString(_kDraft);
    return json != null ? jsonDecode(json) as Map<String, dynamic> : null;
  }

  Future<void> saveDraft(Map<String, dynamic> draft) async {
    await _prefs.setString(_kDraft, jsonEncode(draft));
  }

  Future<void> clearDraft() async {
    await _prefs.remove(_kDraft);
  }

  /// Seed demo data on first launch
  Future<void> seedIfEmpty() async {
    if (_prefs.containsKey(_kReports)) return;

    final now = DateTime.now();
    final demo = [
      CivicReport(
        ticketId: 'FMS-2841',
        category: Category.pothole,
        lat: 28.6315,
        lng: 77.2167,
        address: 'Connaught Place, New Delhi',
        photoPath:
            'https://lh3.googleusercontent.com/aida/ALJJyrBVCiAN6jajYO5Bj1D7HLayrFSlW9NW6Dkha9x1pMLZSK6SZzOeJBTqpvD1evHFxHj8okHIfByRy5AhC9cMcAnOcUDuZG_Q9qbqHJciCzgc4DwNsnNqRktVoByr70-TvuPQsA2mLMpZ_DXcP0Mp1sVqa0s9hscqNpuHtaXSZEQpebq6242u5PcKutN5iERBE-dFnEy75DQIh0Zji5UPyNLyk32-i8XQPSNq1NBB1_j8bjYs7A',
        description:
            'Deep pothole near Block B inner circle, dangerous for two-wheelers',
        severityScore: 92,
        severityLevel: SeverityLevel.critical,
        status: Status.inProgress,
        confirmations: 12,
        nearLandmark: true,
        createdAt: now.subtract(const Duration(hours: 3)),
        updatedAt: now.subtract(const Duration(hours: 1)),
      ),
      CivicReport(
        ticketId: 'FMS-2837',
        category: Category.garbage,
        lat: 28.6280,
        lng: 77.2180,
        address: 'Janpath Market, Ward 12',
        photoPath:
            'https://lh3.googleusercontent.com/aida/ALJJyrDQO3RSPkR462ERG3Rb9gU21R2dIzTUYsxz_Mgg2Cz9mKoM6tkjkuQ06dBG1QWXGmnFTAHu9r1StgRfMHYpp5WtWvb9cR2gLKG_H584LDvTh6neR9Bv39_j0nkKELff0pEVoYFxvn3V4R8kltSK9Gz3gsK7LqZ7MI1zhB5DFBLgK8TtbjAZuCvlRF8NKQdX_j3OAdbvZ8CIRYmLPIBntVO5C9mUEbuzzx6jc2QvMpkXRBLhQTg',
        severityScore: 78,
        severityLevel: SeverityLevel.high,
        status: Status.assigned,
        confirmations: 5,
        createdAt: now.subtract(const Duration(hours: 14)),
        updatedAt: now.subtract(const Duration(hours: 12)),
      ),
      CivicReport(
        ticketId: 'FMS-2832',
        category: Category.waterLeakage,
        lat: 28.6250,
        lng: 77.2100,
        address: 'Barakhamba Road, New Delhi',
        photoPath:
            'https://lh3.googleusercontent.com/aida/ALJJyrAlXmm3i5recP6fMGYrK2Woo5odEtWIp7540g1IC2VKcq1zxaVzGWNMIE0PrtV4IAxbo7_r4ACJahjCdkfL4K5T9JUANvFSjssqyfjAoDqLS1wiQhBrdD9JH0GVcuLMIn0Wb6Hll34vVegUjzrvozwFoQKHhECZA3-bqs3P2nLqRQ3H96LCiXffhUd2vbAfFkekfoeRhDXnWSapVlmoLEQeYAP01ZVTED9LYjJjbS6Fg3uoXIVV3w',
        severityScore: 88,
        severityLevel: SeverityLevel.critical,
        status: Status.submitted,
        confirmations: 8,
        nearLandmark: true,
        createdAt: now.subtract(const Duration(hours: 49)),
        updatedAt: now.subtract(const Duration(hours: 49)),
      ),
      CivicReport(
        ticketId: 'FMS-2819',
        category: Category.streetlight,
        lat: 28.6200,
        lng: 77.2050,
        address: 'Tolstoy Marg, New Delhi',
        photoPath:
            'https://lh3.googleusercontent.com/aida/ALJJyrCjF0RzP8pqOcFN3kqstOQvapIRUOWxpb40x2T_6IkFWTLBBldOKXG-7ffhv1ZkMxr2AA7Loz_Xk7YmGxX2WiYITjfANggoLBQrkAlSb2S7pYD_TqyXwZ2kRjGbBmjktvU55_YdO3anqau5Pkiu6Ng8rnEFddXOeUT-SeF-k8klsld4wOcbKXqx_Nces7yI_xn6irppeVS2P18JTQn5SxaekzlrFDgQL2iRaXwOY6MT-gDRI6JbqYAVqQ',
        severityScore: 62,
        severityLevel: SeverityLevel.medium,
        status: Status.assigned,
        confirmations: 3,
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(hours: 20)),
      ),
      CivicReport(
        ticketId: 'FMS-2790',
        category: Category.damagedRoad,
        lat: 28.6150,
        lng: 77.2000,
        address: 'Minto Road, Ward 12',
        photoPath:
            'https://lh3.googleusercontent.com/aida/ALJJyrB2Lc6du82tdr4K_DOWP3q27z_ZgZIUEW_AXS4fJ8T9DHN2Xx4y93TULp9771rDtQAD5M0R30QUeMiz53iwHx5J9hZ5or2rfT9JNKzRyt-bWfyjm3tPfzpDM67UagQ57RGKDmGI5Xbf1hwwd57Ns6GccPd2-b0ltO6nlHszvcnLk5wkp2M4Hm68wyx-gxmtX7bdqAJjxvxc1iMz_E7lIrWG9NGSfzYBtR-rnP4Syf_abtflVB4BBw',
        severityScore: 70,
        severityLevel: SeverityLevel.high,
        status: Status.resolved,
        confirmations: 4,
        resolutionPhotoPath:
            'https://lh3.googleusercontent.com/aida/ALJJyrB2Lc6du82tdr4K_DOWP3q27z_ZgZIUEW_AXS4fJ8T9DHN2Xx4y93TULp9771rDtQAD5M0R30QUeMiz53iwHx5J9hZ5or2rfT9JNKzRyt-bWfyjm3tPfzpDM67UagQ57RGKDmGI5Xbf1hwwd57Ns6GccPd2-b0ltO6nlHszvcnLk5wkp2M4Hm68wyx-gxmtX7bdqAJjxvxc1iMz_E7lIrWG9NGSfzYBtR-rnP4Syf_abtflVB4BBw',
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(days: 1)),
        syncedAt: now.subtract(const Duration(days: 1)),
      ),
      // Pending sync (offline) - 2 items
      CivicReport(
        ticketId: 'FMS-2845',
        category: Category.garbage,
        lat: 28.6330,
        lng: 77.2200,
        address: 'Outer Circle Gate 4, Connaught Place',
        photoPath:
            'https://lh3.googleusercontent.com/aida/ALJJyrDQO3RSPkR462ERG3Rb9gU21R2dIzTUYsxz_Mgg2Cz9mKoM6tkjkuQ06dBG1QWXGmnFTAHu9r1StgRfMHYpp5WtWvb9cR2gLKG_H584LDvTh6neR9Bv39_j0nkKELff0pEVoYFxvn3V4R8kltSK9Gz3gsK7LqZ7MI1zhB5DFBLgK8TtbjAZuCvlRF8NKQdX_j3OAdbvZ8CIRYmLPIBntVO5C9mUEbuzzx6jc2QvMpkXRBLhQTg',
        severityScore: 65,
        severityLevel: SeverityLevel.high,
        status: Status.submitted,
        createdAt: now.subtract(const Duration(minutes: 30)),
        updatedAt: now.subtract(const Duration(minutes: 30)),
      ),
      CivicReport(
        ticketId: 'FMS-2846',
        category: Category.waterLeakage,
        lat: 28.6180,
        lng: 77.1950,
        address: 'Baba Kharak Singh Marg, New Delhi',
        photoPath:
            'https://lh3.googleusercontent.com/aida/ALJJyrAlXmm3i5recP6fMGYrK2Woo5odEtWIp7540g1IC2VKcq1zxaVzGWNMIE0PrtV4IAxbo7_r4ACJahjCdkfL4K5T9JUANvFSjssqyfjAoDqLS1wiQhBrdD9JH0GVcuLMIn0Wb6Hll34vVegUjzrvozwFoQKHhECZA3-bqs3P2nLqRQ3H96LCiXffhUd2vbAfFkekfoeRhDXnWSapVlmoLEQeYAP01ZVTED9LYjJjbS6Fg3uoXIVV3w',
        severityScore: 72,
        severityLevel: SeverityLevel.high,
        status: Status.submitted,
        createdAt: now.subtract(const Duration(minutes: 15)),
        updatedAt: now.subtract(const Duration(minutes: 15)),
      ),
    ];
    await saveReports(demo);

    // Profile with some points/badges
    await saveProfile(
      UserProfile(
        name: 'Rahul Sharma',
        points: 340,
        badges: ['first_report', 'road_watcher'],
      ),
    );

    await setLanguage('en');
  }

  /// Reset all demo data (for hackathon re-runs)
  Future<void> resetAll() async {
    await _prefs.clear();
    await seedIfEmpty();
  }
}
