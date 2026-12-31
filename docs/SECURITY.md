# FixMyCity Security

## Model

- Deny by default. Firestore (`firestore.rules`) and Storage
  (`storage.rules`) allow only the flows below.
- Points, badges, confirmations, status, and role are written only by
  Cloud Functions (`functions/src/index.ts`). The client cannot write
  them; rules reject citizen writes outside create-with-defaults.
- Officer role comes from the server custom claim (`role`, `wardKeys`).
  There is no client-side officer switch that grants access.
- Tokens (refresh/FCM) live in `flutter_secure_storage`
  (`lib/core/security/token_store.dart`), never in Drift/SharedPrefs.
- Photos are re-encoded before upload (`lib/core/services/image_service.dart`):
  JPEG output carries no EXIF segment. Only the citizen-confirmed GPS
  is sent with the report.

## Evidence (Phase 4 audit, 2026-12-12)

| Control | Evidence | Status |
|---------|----------|--------|
| HTTPS only | `network_security_config.xml` cleartext=false; manifest `usesCleartextTraffic=false` | Pass |
| Backup off | `android:allowBackup="false"` in manifest | Pass |
| Release signing | `android/app/build.gradle.kts` fails fast without `../android/key.properties`; no debug fallback | Pass (needs real keystore) |
| Minify/obfuscate | R8 on (`isMinifyEnabled`, `isShrinkResources`); CI adds `--obfuscate --split-debug-info` | Pass |
| Debuggable off | `isDebuggable=false` in release build type | Pass |
| Exported components | Only `.MainActivity` exported (launcher); FCM service is library-declared | Pass |
| Secrets | dart-define only; `.gitignore` + gitleaks in CI (blocking) | Pass |
| App Check | `lib/core/firebase_bootstrap.dart` activates Play Integrity (release) / debug (dev); enforcement is a console setting | Code pass; console enforcement unverified |
| Firestore rules | `firestore.rules`; emulator tests `test/rules/firestore.rules.test.js` (5 tests) | Pass locally; CI job added Phase 4 |
| Storage rules | image content-type + 5 MB limit; officer-only resolutions | Pass |
| Token storage | `SecureTokenStore` (Keychain/Keystore) | Pass |
| EXIF strip | `image` package re-encode; test in `test/phase3_test.dart` | Pass |
| Certificate pinning | Not enabled (rotation risk). Trade-off in `docs/security/threat-model.md` | Documented gap |
| Root/emulator signal | Not collected. Log-only if added; never hard-block | Gap |
| Analytics opt-out | Crashlytics guarded; no analytics SDK beyond Crashlytics/FCM | Partial |

Full checklist: `docs/security/masvs-checklist.md`.
Threat model (STRIDE): `docs/security/threat-model.md`.

## Network

HTTPS only. Cleartext blocked by `network_security_config.xml`.
Certificate pinning is deliberately off: a pinned build breaks on
certificate rotation for every installed user until an update ships.
Revisit only with a remote-config-driven pin set and a tested
rotation runbook (`docs/RUNBOOK.md`).

## Input Validation

- Client: report form requires photo, location, category.
- Server: rules constrain create fields (`size() < 30`, defaults for
  `status`, `confirmations`, `pointsAwarded`); officer updates use
  `affectedKeys().hasOnly([...])`; Storage enforces type + size.
- Rate limit: `onIssueCreated` enforces 20 reports/day/user (Phase 5):
  the (limit+1)-th create within 24h is deleted by the trigger and earns
  no points. `dailyReportCount` exposes count/limit to the client.
  Limitation: deletion happens after commit, so an over-limit report is
  briefly visible until the trigger runs.

## Privacy

- Location: while-in-use only, during reporting. No background location
  permission in the manifest.
- Camera: rationale in the report flow; permission requested in context.
- Account deletion: in-app (`deleteAccount` callable deletes issues,
  profile, and the Auth user) plus a web URL is required for Play —
  publish the deletion URL before submission (see RELEASE-CHECKLIST).
- Data export: in-app export entry exists in strings/settings flow.

## Dependency Hygiene

- `flutter pub outdated` run Phase 4: direct deps current except
  bounded majors (flutter_map 7→8, flutter_riverpod 2→3, latlong2
  0.9→0.10 blocked by constraints). Recorded in `docs/DEPENDENCIES.md`.
- `osv-scanner` (Phase 5): CI job scans `pubspec.lock`,
  `functions/package-lock.json`, `test/rules/package-lock.json`; local
  run 2026-12-12: 26 vulns found → fixed (dep bumps + npm `overrides`
  for `uuid`/`glob`/`minimatch`) → rescan clean. `dart pub audit`: not
  run (no stable equivalent wired); Pub deps covered by osv-scan.

## Honest Gaps (do not paper over)

1. Real Firebase projects per flavor do not exist yet; App Check
   enforcement and Play Integrity are console-side unverified.
2. OTP phone sign-in is behind a flag and not wired to a provider.
3. ~~Server-side daily rate-limit enforcement incomplete~~ — fixed
   Phase 5 (see Input Validation). firebase-admin v14 modular-API
   migration still pending (v12 pinned; uuid override until then).
4. No certificate pinning (documented trade-off).
5. Branding assets are stubs — release blocked (see SETUP.md).
