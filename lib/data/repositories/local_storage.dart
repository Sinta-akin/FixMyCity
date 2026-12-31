// FixMyStreet — Local Storage repository (SharedPreferences singleton)
// ponytail: single source of truth for offline persistence

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/data/models/user_profile.dart';
import 'package:fixmycity/data/models/ward.dart';
import 'package:fixmycity/data/models/location.dart';

// Demo ward data for Kathmandu Ward 12
final demoWard = Ward(
  province: 'Bagmati',
  district: 'Kathmandu',
  municipality: 'Kathmandu Metropolitan City',
  wardNumber: 12,
  latitude: 27.7240,
  longitude: 85.3180,
  contactPhone: '+977-01-4251012',
  contactEmail: 'ward12@kathmandu.gov.np',
);

class LocalStorage {
  LocalStorage._(this._prefs);
  static LocalStorage? _instance;
  final SharedPreferences _prefs;

  static Future<LocalStorage> getInstance() async {
    _instance ??= LocalStorage._(await SharedPreferences.getInstance());
    return _instance!;
  }

  static const _kReports = 'reports_v1';
  static const _kProfile = 'profile_v1';
  static const _kLanguage = 'language_v1';
  static const _kDraft = 'draft_report_v1';
  static const _kWard = 'ward_v1';
  static const _kSyncMeta = 'sync_meta_v1';

  // --- Issues ---
  List<IssueReport> getIssues() {
    final json = _prefs.getString(_kReports);
    if (json == null) return [];
    final dynamic decoded = jsonDecode(json);
    if (decoded == null || decoded is! List) return [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map((e) => IssueReport.fromJson(e))
        .toList();
  }

  Future<void> saveIssues(List<IssueReport> issues) async {
    await _prefs.setString(
      _kReports,
      jsonEncode(issues.map((i) => i.toMap()).toList()),
    );
  }

  Future<void> addIssue(IssueReport issue) async {
    final issues = getIssues()..insert(0, issue);
    await saveIssues(issues);
  }

  Future<void> updateIssue(IssueReport updated) async {
    final issues = getIssues();
    final idx = issues.indexWhere((i) => i.ticketId == updated.ticketId);
    if (idx >= 0) {
      issues[idx] = updated;
      await saveIssues(issues);
    }
  }

  List<IssueReport> getPendingSync() =>
      getIssues().where((i) => i.isPendingSync).toList();

  Future<void> markSynced(String ticketId) async {
    final issues = getIssues();
    final idx = issues.indexWhere((i) => i.ticketId == ticketId);
    if (idx >= 0) {
      issues[idx] = issues[idx].copyWith(syncedAt: DateTime.now());
      await saveIssues(issues);
    }
    await _prefs.remove('sync_attempts_$ticketId');
  }

  int getSyncAttempts(String ticketId) =>
      _prefs.getInt('sync_attempts_$ticketId') ?? 0;

  Future<void> bumpSyncAttempts(String ticketId) async {
    await _prefs.setInt(
      'sync_attempts_$ticketId',
      getSyncAttempts(ticketId) + 1,
    );
  }

  DateTime? getLastSyncTime() {
    final s = _prefs.getString(_kSyncMeta);
    return s == null ? null : DateTime.tryParse(s);
  }

  Future<void> setLastSyncTime(DateTime t) async {
    await _prefs.setString(_kSyncMeta, t.toIso8601String());
  }

  // --- Profile ---
  UserProfile getProfile() {
    final json = _prefs.getString(_kProfile);
    return json != null
        ? UserProfile.fromJson(jsonDecode(json) as Map<String, dynamic>)
        : UserProfile();
  }

  Future<void> saveProfile(UserProfile p) async {
    await _prefs.setString(_kProfile, jsonEncode(p.toMap()));
  }

  Future<void> addPoints(int pts) async {
    final p = getProfile()..addPoints(pts);
    await saveProfile(p);
  }

  Future<void> addBadge(String badge) async {
    final p = getProfile();
    p.addBadge(badge);
    await saveProfile(p);
  }

  // --- Language ---
  String getLanguage() => _prefs.getString(_kLanguage) ?? 'en';

  Future<void> setLanguage(String lang) async {
    await _prefs.setString(_kLanguage, lang);
  }

  // --- Draft ---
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

  // --- Ward ---
  Ward? getWard() {
    final json = _prefs.getString(_kWard);
    return json != null
        ? Ward.fromJson(jsonDecode(json) as Map<String, dynamic>)
        : null;
  }

  Future<void> saveWard(Ward ward) async {
    await _prefs.setString(_kWard, jsonEncode(ward.toMap()));
  }

  // --- Seed demo data (Nepal / Kathmandu Ward 12) ---
  Future<void> seedIfEmpty() async {
    if (_prefs.containsKey(_kReports)) return;

    final now = DateTime.now();
    final demo = [
      IssueReport(
        ticketId: 'FMS-2841',
        category: IssueCategory.roadFootpath,
        location: Location(
          latitude: 27.7145,
          longitude: 85.3205,
          address: 'Durbar Marg, Kathmandu',
          landmark: 'Near Bhatbhateni Supermarket',
        ),
        description:
            'Deep pothole near Durbar Marg, dangerous for two-wheelers',
        status: ReportStatus.inProgress,
        severityLevel: SeverityLevel.critical,
        severityScore: 92,
        confirmations: 12,
        photoPath: IssueCategory.roadFootpath.assetName,
        createdAt: now.subtract(const Duration(hours: 3)),
        updatedAt: now.subtract(const Duration(hours: 1)),
        ward: demoWard,
      ),
      IssueReport(
        ticketId: 'FMS-2837',
        category: IssueCategory.waste,
        location: Location(
          latitude: 27.7100,
          longitude: 85.3250,
          address: 'New Road, Kathmandu',
          landmark: 'Near Kantipur Chowk',
        ),
        description: 'Garbage pile uncollected for 3 days',
        status: ReportStatus.assigned,
        severityLevel: SeverityLevel.high,
        severityScore: 78,
        confirmations: 5,
        photoPath: IssueCategory.waste.assetName,
        createdAt: now.subtract(const Duration(hours: 14)),
        updatedAt: now.subtract(const Duration(hours: 12)),
        ward: demoWard,
      ),
      IssueReport(
        ticketId: 'FMS-2832',
        category: IssueCategory.drainage,
        location: Location(
          latitude: 27.7080,
          longitude: 85.3220,
          address: 'Putalisadak, Kathmandu',
          landmark: 'Near Putalisadak Chowk',
        ),
        description: 'Overflowing drain causing waterlogging',
        status: ReportStatus.submitted,
        severityLevel: SeverityLevel.critical,
        severityScore: 88,
        confirmations: 8,
        photoPath: IssueCategory.drainage.assetName,
        createdAt: now.subtract(const Duration(hours: 49)),
        updatedAt: now.subtract(const Duration(hours: 49)),
        ward: demoWard,
      ),
      IssueReport(
        ticketId: 'FMS-2819',
        category: IssueCategory.electricity,
        location: Location(
          latitude: 27.7120,
          longitude: 85.3180,
          address: 'Bagbazar, Kathmandu',
          landmark: 'Near Bagbazar Park',
        ),
        description: 'Broken streetlight near Bagbazar Park',
        status: ReportStatus.assigned,
        severityLevel: SeverityLevel.medium,
        severityScore: 62,
        confirmations: 3,
        photoPath: IssueCategory.electricity.assetName,
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(hours: 20)),
        ward: demoWard,
      ),
      IssueReport(
        ticketId: 'FMS-2790',
        category: IssueCategory.roadFootpath,
        location: Location(
          latitude: 27.7050,
          longitude: 85.3150,
          address: 'Thamel, Kathmandu',
          landmark: 'Near Thamel Chowk',
        ),
        description: 'Damaged footpath near Thamel',
        status: ReportStatus.resolved,
        severityLevel: SeverityLevel.high,
        severityScore: 70,
        confirmations: 4,
        photoPath: IssueCategory.roadFootpath.assetName,
        resolutionPhotoPath: IssueCategory.roadFootpath.assetName,
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(days: 1)),
        syncedAt: now.subtract(const Duration(days: 1)),
        ward: demoWard,
      ),
      // Pending sync (offline) - 2 items
      IssueReport(
        ticketId: 'FMS-2845',
        category: IssueCategory.waste,
        location: Location(
          latitude: 27.7160,
          longitude: 85.3280,
          address: 'Gongabu, Kathmandu',
          landmark: 'Near Gongabu Bus Park',
        ),
        description: 'Illegal garbage dumping near Gongabu',
        status: ReportStatus.submitted,
        severityLevel: SeverityLevel.high,
        severityScore: 65,
        confirmations: 0,
        photoPath: IssueCategory.waste.assetName,
        createdAt: now.subtract(const Duration(minutes: 30)),
        updatedAt: now.subtract(const Duration(minutes: 30)),
        ward: demoWard,
      ),
      IssueReport(
        ticketId: 'FMS-2846',
        category: IssueCategory.water,
        location: Location(
          latitude: 27.7000,
          longitude: 85.3100,
          address: 'Balaju, Kathmandu',
          landmark: 'Near Balaju Water Garden',
        ),
        description: 'Water pipeline leak near Balaju',
        status: ReportStatus.submitted,
        severityLevel: SeverityLevel.high,
        severityScore: 72,
        confirmations: 0,
        photoPath: IssueCategory.water.assetName,
        createdAt: now.subtract(const Duration(minutes: 15)),
        updatedAt: now.subtract(const Duration(minutes: 15)),
        ward: demoWard,
      ),
    ];
    await saveIssues(demo);

    await saveProfile(
      UserProfile(
        name: 'Citizen',
        points: 340,
        badges: ['first_report', 'road_watcher'],
        language: 'en',
        ward: demoWard,
      ),
    );
    // Seed profile role defaults (local dev only; server claim in prod).
    final seeded = getProfile();
    seeded.badges.addAll(['first_report', 'road_watcher']);
    await saveProfile(seeded);

    await saveWard(demoWard);
    await setLanguage('en');
  }

  Future<void> resetAll() async {
    await _prefs.clear();
    await seedIfEmpty();
  }
}
