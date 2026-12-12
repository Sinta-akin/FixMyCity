// FixMyStreet — Local Storage (Drift/SQLite, offline-first).
// Source of truth for offline queue + cache. Migrates legacy
// SharedPreferences JSON (reports_v1 etc.) on first open, then clears it.

import 'dart:convert';

import 'package:drift/drift.dart' hide Column;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fixmycity/core/db/app_database.dart';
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
  LocalStorage._(this._db, this._legacy);

  final AppDatabase _db;
  final SharedPreferences _legacy;

  static LocalStorage? _instance;

  static Future<LocalStorage> getInstance({AppDatabase? db}) async {
    if (_instance != null) return _instance!;
    final legacy = await SharedPreferences.getInstance();
    final storage = LocalStorage._(db ?? AppDatabase.production(), legacy);
    await storage._migrateLegacy();
    await storage.ensureLoaded();
    await storage.loadProfile();
    await storage.primePrefs();
    _instance = storage;
    return storage;
  }

  /// Test-only: build storage over an in-memory Drift DB.
  static Future<LocalStorage> forTest(AppDatabase db) async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final legacy = await SharedPreferences.getInstance();
    final storage = LocalStorage._(db, legacy);
    await storage._migrateLegacy();
    await storage.ensureLoaded();
    await storage.loadProfile();
    await storage.primePrefs();
    return storage;
  }

  static void resetInstanceForTest() => _instance = null;

  static const _kReports = 'reports_v1';
  static const _kProfile = 'profile_v1';
  static const _kLanguage = 'language_v1';
  static const _kDraft = 'draft_report_v1';
  static const _kWard = 'ward_v1';
  static const _kSyncMeta = 'sync_meta_v1';
  static const _migratedKey = '__drift_migrated_v1';

  /// One-time migration from SharedPreferences JSON → Drift tables.
  /// Idempotent: guarded by a prefs row; legacy keys removed after copy.
  Future<void> _migrateLegacy() async {
    final done = await _getPref(_migratedKey);
    if (done == '1') return;

    final reportsJson = _legacy.getString(_kReports);
    if (reportsJson != null) {
      try {
        final decoded = jsonDecode(reportsJson);
        if (decoded is List) {
          for (final entry in decoded.whereType<Map<String, dynamic>>()) {
            final issue = IssueReport.fromJson(entry);
            await _db
                .into(_db.issues)
                .insertOnConflictUpdate(
                  IssuesCompanion.insert(
                    ticketId: issue.ticketId,
                    category: issue.category.name,
                    payload: jsonEncode(issue.toMap()),
                    syncedAt: Value(issue.syncedAt),
                    createdAt: issue.createdAt,
                  ),
                );
          }
        }
      } catch (_) {
        // Corrupt legacy payload: skip migration of reports, keep app usable.
      }
    }

    final profileJson = _legacy.getString(_kProfile);
    if (profileJson != null) {
      await _db
          .into(_db.profile)
          .insertOnConflictUpdate(
            ProfileCompanion.insert(rowKey: 'me', payload: profileJson),
          );
    }

    for (final key in [_kLanguage, _kDraft, _kWard, _kSyncMeta]) {
      final v = _legacy.getString(key);
      if (v != null) await _setPref(key, v);
    }
    // Legacy sync attempts were per-key ints in SharedPrefs.
    for (final key in _legacy.getKeys()) {
      if (key.startsWith('sync_attempts_')) {
        final ticketId = key.substring('sync_attempts_'.length);
        final attempts = _legacy.getInt(key) ?? 0;
        if (attempts > 0) {
          await (_db.update(_db.issues)
                ..where((t) => t.ticketId.equals(ticketId)))
              .write(IssuesCompanion(syncAttempts: Value(attempts)));
        }
      }
    }

    await _setPref(_migratedKey, '1');
    await _legacy.remove(_kReports);
    await _legacy.remove(_kProfile);
    await _legacy.remove(_kLanguage);
    await _legacy.remove(_kDraft);
    await _legacy.remove(_kWard);
    await _legacy.remove(_kSyncMeta);
    for (final key in _legacy.getKeys().where(
      (k) => k.startsWith('sync_attempts_'),
    )) {
      await _legacy.remove(key);
    }
  }

  Future<String?> _getPref(String key) async {
    final row = await (_db.select(
      _db.prefs,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> _setPref(String key, String value) => _db
      .into(_db.prefs)
      .insertOnConflictUpdate(PrefsCompanion.insert(key: key, value: value));

  // --- Issues (synchronous façade over cached Drift rows) ---
  // Drift queries are async; the app's viewmodels/repositories read
  // synchronously. We keep an in-memory mirror refreshed on every write
  // and on init. Writes go to Drift first, then the mirror.

  List<IssueReport> _cache = [];
  bool _cacheLoaded = false;

  Future<void> _refreshCache() async {
    final rows = await _db.select(_db.issues).get();
    _cache = rows
        .map(
          (r) => IssueReport.fromJson(
            jsonDecode(r.payload) as Map<String, dynamic>,
          ),
        )
        .toList();
    _cacheLoaded = true;
  }

  Future<void> ensureLoaded() async {
    if (!_cacheLoaded) await _refreshCache();
  }

  List<IssueReport> getIssues() => List.of(_cache);

  Future<void> saveIssues(List<IssueReport> issues) async {
    await _db.batch((b) {
      b.deleteAll(_db.issues);
      for (final issue in issues) {
        b.insert(
          _db.issues,
          IssuesCompanion.insert(
            ticketId: issue.ticketId,
            category: issue.category.name,
            payload: jsonEncode(issue.toMap()),
            syncedAt: Value(issue.syncedAt),
            createdAt: issue.createdAt,
          ),
        );
      }
    });
    _cache = List.of(issues);
    _cacheLoaded = true;
  }

  Future<void> addIssue(IssueReport issue) async {
    await _db
        .into(_db.issues)
        .insertOnConflictUpdate(
          IssuesCompanion.insert(
            ticketId: issue.ticketId,
            category: issue.category.name,
            payload: jsonEncode(issue.toMap()),
            syncedAt: Value(issue.syncedAt),
            createdAt: issue.createdAt,
          ),
        );
    _cache = [issue, ..._cache.where((i) => i.ticketId != issue.ticketId)];
  }

  Future<void> updateIssue(IssueReport updated) async {
    await addIssue(updated);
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
    await (_db.update(
      _db.issues,
    )..where((t) => t.ticketId.equals(ticketId))).write(
      const IssuesCompanion(syncAttempts: Value(0), nextRetryAt: Value(null)),
    );
  }

  Future<int> getSyncAttempts(String ticketId) async {
    final row = await (_db.select(
      _db.issues,
    )..where((t) => t.ticketId.equals(ticketId))).getSingleOrNull();
    return row?.syncAttempts ?? 0;
  }

  Future<void> bumpSyncAttempts(String ticketId) async {
    await _db.customUpdate(
      'UPDATE issues SET sync_attempts = sync_attempts + 1 WHERE ticket_id = ?',
      variables: [Variable.withString(ticketId)],
    );
  }

  Future<DateTime?> getNextRetryAt(String ticketId) async {
    final row = await (_db.select(
      _db.issues,
    )..where((t) => t.ticketId.equals(ticketId))).getSingleOrNull();
    return row?.nextRetryAt;
  }

  Future<void> setNextRetryAt(String ticketId, DateTime? t) async {
    await (_db.update(_db.issues)..where((t) => t.ticketId.equals(ticketId)))
        .write(IssuesCompanion(nextRetryAt: Value(t)));
  }

  Future<DateTime?> getLastSyncTime() async {
    final s = await _getPref(_kSyncMeta);
    return s == null ? null : DateTime.tryParse(s);
  }

  Future<void> setLastSyncTime(DateTime t) =>
      _setPref(_kSyncMeta, t.toIso8601String());

  // --- Profile (cached mirror) ---
  UserProfile? _profileCache;

  Future<UserProfile> loadProfile() async {
    if (_profileCache != null) return _profileCache!;
    final row = await (_db.select(
      _db.profile,
    )..where((t) => t.rowKey.equals('me'))).getSingleOrNull();
    _profileCache = row == null
        ? UserProfile()
        : UserProfile.fromJson(jsonDecode(row.payload) as Map<String, dynamic>);
    return _profileCache!;
  }

  UserProfile getProfile() => _profileCache ?? UserProfile();

  Future<void> primeProfile() async => loadProfile();

  Future<void> saveProfile(UserProfile p) async {
    _profileCache = p;
    await _db
        .into(_db.profile)
        .insertOnConflictUpdate(
          ProfileCompanion.insert(rowKey: 'me', payload: jsonEncode(p.toMap())),
        );
  }

  Future<void> addPoints(int pts) async {
    final p = await loadProfile()
      ..addPoints(pts);
    await saveProfile(p);
  }

  Future<void> addBadge(String badge) async {
    final p = await loadProfile();
    p.addBadge(badge);
    await saveProfile(p);
  }

  // --- Language / draft / ward (sync façade over cached prefs) ---
  final Map<String, String> _prefCache = {};

  Future<void> primePrefs() async {
    final rows = await _db.select(_db.prefs).get();
    for (final r in rows) {
      _prefCache[r.key] = r.value;
    }
    if (!_prefCache.containsKey(_kLanguage)) {
      _prefCache[_kLanguage] = 'en';
    }
  }

  String getLanguage() => _prefCache[_kLanguage] ?? 'en';

  Future<void> setLanguage(String lang) async {
    _prefCache[_kLanguage] = lang;
    await _setPref(_kLanguage, lang);
  }

  Map<String, dynamic>? getDraft() {
    final json = _prefCache[_kDraft];
    return json == null ? null : jsonDecode(json) as Map<String, dynamic>;
  }

  Future<void> saveDraft(Map<String, dynamic> draft) async {
    final encoded = jsonEncode(draft);
    _prefCache[_kDraft] = encoded;
    await _setPref(_kDraft, encoded);
  }

  Future<void> clearDraft() async {
    _prefCache.remove(_kDraft);
    await (_db.delete(_db.prefs)..where((t) => t.key.equals(_kDraft))).go();
  }

  Ward? getWard() {
    final json = _prefCache[_kWard];
    return json == null
        ? null
        : Ward.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  Future<void> saveWard(Ward ward) async {
    final encoded = jsonEncode(ward.toMap());
    _prefCache[_kWard] = encoded;
    await _setPref(_kWard, encoded);
  }

  // --- Seed demo data (Nepal / Kathmandu Ward 12) ---
  Future<void> seedIfEmpty() async {
    await ensureLoaded();
    if (_cache.isNotEmpty) return;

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
    final seeded = getProfile();
    seeded.badges.addAll(['first_report', 'road_watcher']);
    await saveProfile(seeded);

    await saveWard(demoWard);
    await setLanguage('en');
  }

  Future<void> resetAll() async {
    await _db.batch((b) {
      b.deleteAll(_db.issues);
      b.deleteAll(_db.profile);
      b.deleteAll(_db.prefs);
    });
    _cache = [];
    _cacheLoaded = true;
    _profileCache = null;
    _prefCache.clear();
    await _setPref(_migratedKey, '1');
    await _legacy.clear();
    await seedIfEmpty();
  }
}
