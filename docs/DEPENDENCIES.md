# FixMyCity Dependencies

| Package | Version | License | Purpose |
|---------|---------|---------|---------|
| flutter | sdk: flutter | BSD-3-Clause | Core framework |
| flutter_riverpod | ^2.5.0 | MIT | State management |
| shared_preferences | ^2.3.0 | BSD-3-Clause | Offline storage |
| url_launcher | ^6.3.0 | BSD-3-Clause | WhatsApp deep links |
| image_picker | ^1.1.0 | BSD-3-Clause | Camera/gallery photos |
| geolocator | ^14.2.0 | MIT | GPS location |
| flutter_map | ^7.0.1 | MIT | OpenStreetMap rendering |
| latlong2 | ^0.9.0 | MIT | Latitude/longitude types |
| drift | ^2.36.0 | MIT | Local SQLite store: offline queue + profile + prefs (replaces hive) |
| drift_flutter | ^0.3.1 | MIT | Drift on-disk open helper |
| sqlite3_flutter_libs | ^0.6.0+eol | MIT | Bundled SQLite native libs |
| flutter_secure_storage | ^11.2.0 | MIT | Keychain/Keystore token storage (MASVS L1) |
| image | ^4.13.1 | MIT | JPEG re-encode (EXIF strip) + resize before upload |
| firebase_crashlytics | ^6.1.0 | Apache-2.0 | Crash reporting (guarded, no PII) |
| firebase_messaging | ^17.1.0 | Apache-2.0 | FCM token persistence (guarded) |
| hive_flutter (legacy) | ^1.1.0 | BSD-3-Clause | Unused leftover; scheduled removal next phase |
| path_provider | ^2.1.1 | BSD-3-Clause | File system paths |

## Dev Dependencies

| Package | Version | License | Purpose |
|---------|---------|---------|---------|
| flutter_test | sdk: flutter | BSD-3-Clause | Unit tests |
| integration_test | sdk: flutter | BSD-3-Clause | Device integration flows |
| flutter_lints | ^6.0.0 | MIT | Lint rules |
| build_runner | ^2.17.1 | MIT | Code generation runner |
| drift_dev | ^2.36.0 | MIT | Drift table codegen |

## Unused Imports Removed

- Firebase packages present but guarded by hasFirebaseConfig (demo runs offline)
- No geocoding (replaced with hardcoded demo data)

## Future Dependencies

| Package | Reason |
|---------|--------|
| firebase_core, firebase_auth, cloud_firestore | P2 cloud sync |
| flutter_map_tile_caching | OSM tile caching |
| geocoding | Reverse geocoding |
| flutter_localizations | Intl-based localization |

## Phase 2 additions
| Package | Version (pubspec.lock) | Licence | Why |
|---|---|---|---|
| go_router | ^14.8.1 | BSD-3 | StatefulShellRoute + role redirect guards |
| cupertino_icons | ^1.0.9 | MIT | Bundled icon set (no web font) |
| connectivity_plus | ^7.3.1 | BSD-3 | Offline/online sync trigger |
| flutter_localizations | sdk | BSD-3 | Material/Cupertino delegates for ne locale |
| firebase_core/auth/firestore/storage/app_check | latest resolvable | Apache-2.0 | Guarded init; demo runs without config |
| functions: firebase-admin/functions | ^12.1/^5.0 | Apache-2.0 | Server-only points/roles/confirm |

## Phase 3 additions
| Package | Version | Licence | Why |
|---|---|---|---|
| drift + drift_dev | ^2.36.0 | MIT | Offline queue on SQLite; legacy SharedPrefs JSON migrated once |
| flutter_secure_storage | ^11.2.0 | MIT | Tokens (refresh/FCM) in Keychain/Keystore |
| image | ^4.13.1 | MIT | EXIF-strip re-encode (no EXIF segment in encodeJpg output) |
| firebase_crashlytics / messaging | ^6.1.0 / ^17.1.0 | Apache-2.0 | Guarded bootstrap; skipped without Firebase config |
| integration_test | sdk | BSD-3 | Offline→sync, confirm-once, officer-resolve device flows |

Removed: `hive`, `hive_generator` (blocked drift_dev version solving; Hive unused in code).
`hive_flutter` still in pubspec (no lib imports) — remove next phase; not bundled into code paths.
