// FixMyStreet — Drift app database (offline-first store).
// Tables: issues (outbox queue), profile (single row), prefs (key-value).
// Migrates legacy SharedPreferences JSON on first open (see LocalStorage).

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class Issues extends Table {
  TextColumn get ticketId => text().named('ticket_id')();
  TextColumn get category => text()();
  TextColumn get payload =>
      text()(); // IssueReport.toMap() JSON (source of truth)
  DateTimeColumn get syncedAt => dateTime().nullable()();
  IntColumn get syncAttempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextRetryAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {ticketId};
}

class Profile extends Table {
  TextColumn get rowKey => text().named('row_key')(); // always 'me'
  TextColumn get payload => text()(); // UserProfile.toMap() JSON

  @override
  Set<Column<Object>> get primaryKey => {rowKey};
}

class Prefs extends Table {
  TextColumn get key =>
      text()(); // language_v1, ward_v1, draft_report_v1, sync_meta_v1
  TextColumn get value => text()(); // JSON or plain string

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(tables: [Issues, Profile, Prefs])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Production: on-disk SQLite via drift_flutter (sqflite-free).
  factory AppDatabase.production() =>
      AppDatabase(driftDatabase(name: 'fixmycity'));

  /// Tests: in-memory database.
  factory AppDatabase.memory() => AppDatabase(NativeDatabase.memory());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
