# FixMyCity Architecture

## System Overview

FixMyCity is an offline-first Flutter mobile app with a two-role system:
- **Citizen**: Report issues, track status, earn points
- **Officer**: Triage queue, assign work, resolve issues

### Architecture Pattern

```
Feature-First Clean Architecture
lib/
├── core/           # Cross-cutting concerns (theme, routes, DI)
├── data/           # Data sources (repositories, models, providers)
├── services/       # Domain services (pure Dart, testable)
├── viewmodels/     # Business logic per screen
├── views/          # UI layer (thin, reactive to VMs)
└── widgets/        # Reusable widgets
```

## Data Flow

```
User Action → ViewModel → Service → Repository → LocalStorage
                                         ↓
                                    Cloud (Firestore)
```

### State Management

- **Riverpod** for dependency injection and state
- **ChangeNotifier** in ViewModels for UI reactivity
- **Drift (SQLite)** for local persistence (see Phase 3 note; legacy
  SharedPreferences JSON migrated once on first open)

### Navigation

- Named routes with `RouteGenerator`
- Role-based route guards
- Deep linking support for issue detail

## Core Components

### Models (`lib/data/models/`)
- **IssueReport**: Civic issue entity with severity, status, location
- **UserProfile**: Citizen profile with points, badges, language
- **Ward**: Administrative division (Province → District → Municipality → Ward)
- **Location**: GPS coordinates + address + landmark

### Repositories (`lib/data/repositories/`)
- **LocalStorage**: Drift-backed offline cache (Phase 3)
- **IssueRepository**: CRUD operations for issues
- **AuthRepository**: Profile, points, language, badges
- **LocationRepository**: GPS, ward resolution

### Services (`lib/services/`)
- **SeverityService**: Deterministic scoring (base + landmark bonus + confirmations)
- **TicketService**: FMS-XXXX ticket ID generation
- **SeedService**: Demo data seeding (Kathmandu Ward 12)

## Offline-First Design

1. **LocalStorage** is the source of truth
2. Reports saved immediately to Drift (SQLite); sync queue persisted
   with `syncAttempts` + `nextRetryAt` (Phase 3)
3. Sync service listens for connectivity changes
4. Outbox pattern for unsynced reports

## Security

- OWASP MASVS L1 minimum
- App Check (Play Integrity) for production
- Firestore security rules with role-based access
- No secrets in code (dart-define)
- Network security config (HTTP blocked)

## Internationalization

- EN (English) + NE (नेपाली)
- ARB-style string maps
- Locale detected from device or user preference

## Phase 2 (2026-12-12)
- Routing: go_router StatefulShellRoute (5 citizen branches: Home/Map/My Reports/Profile + Officer branch gated by server claim). Push routes: /report, /issue/:id, /ticket-confirmed/:id.
- State: Riverpod 2.6 providers in lib/data/providers.dart (override in main after AppDI.init); existing ChangeNotifier viewmodels retained behind providers (migration in progress, not big-bang).
- Theme: FixMyCityThemeExtension now a real ThemeExtension; tokens fixed (ctaOrangeContainer #FFEDE8, errorContainer #FFDAD6). Fonts bundled: Inter 400-700 + Noto Sans Devanagari 400/600/700.
- Sync: SyncRepository (connectivity_plus, exp backoff 1-16s, max 5 retries, idempotency via ticketId). Demo mode marks local synced; prod upload throws until Firestore wiring (see SETUP).
- Firebase scaffold: firebase.json, firestore.rules/storage.rules (emulator-tested 5/5), functions/ TypeScript (confirmIssue, onIssueCreated severity+points, setUserRole, deleteAccount). Guarded by hasFirebaseConfig — app runs offline/demo without google-services.json.
- Flavors: dev/staging/prod in android/app/build.gradle.kts; --dart-define=FLAVOR=, TILE_URL_TEMPLATE=, WHATSAPP_NUMBER=.
- Honesty: severity relabeled "Estimated priority" (deterministic rules, +waiting-time); Reset Demo gated to isDemoMode; officer toggle removed (role from claim/profile.role); WhatsApp hidden when unconfigured.
- Branding BLOCKER: assets/branding/logo.png + assets/images/*.png are 25-byte text stubs; real splash is misspelled spalshscreen.jpeg (1512x2688). SplashView falls back to icon+text. Provide real logo (1024px PNG) + splash + category images before release. Do not generate substitute.
- Deferred (next phase): Drift migration (SharedPrefs+Hive interim), freezed codegen (build_runner pinned old; avoid churn), real Firebase projects/flavors google-services per flavor, Crashlytics/App Check activation, integration tests on device.

## Phase 3 (2026-12-12)
- Local DB: Drift (SQLite) in `lib/core/db/app_database.dart` (Issues/Profile/Prefs tables). `LocalStorage` rewritten on Drift with sync façade (in-memory mirror refreshed on write + init) so viewmodels keep sync reads. Legacy SharedPreferences JSON (`reports_v1` etc.) migrated once on first open, then cleared. Sync attempts persisted as `sync_attempts` + `next_retry_at` columns.
- Sync: `SyncRepository.syncPending()` processes pending queue with exp backoff (1s→16s, max 5), skips future `nextRetryAt`, exposes `deadLettered()` for My Reports pending tab (retry button added). Demo mode marks synced locally; prod path uses `RemoteIssueRepository` (Firestore set merge:true idempotent by ticketId + Storage photo upload after EXIF strip).
- Images: `ImageService` re-encodes JPEG (max-width 1600, q80) — output has no EXIF segment; GPS kept only as user-confirmed coords on the report.
- Remote: `RemoteIssueRepository.uploadIssue/updateStatus/watchIssues` respecting `firestore.rules` (create-only defaults, officer `hasOnly` fields, photo required to resolve). `lib/core/firebase_bootstrap.dart`: guarded `Firebase.initializeApp(options:)` from dart-define, App Check (Play Integrity prod / debug dev), Crashlytics error handlers, FCM token → `flutter_secure_storage` (`SecureTokenStore`; `MemoryTokenStore` for tests).
- Officer flow: `IssueRepository.assignCrew/markInProgress/resolveWithPhoto` + `IssueDetailView` officer actions (assign crew dialog, mark in-progress, upload resolution photo → resolve). Resolve blocked without photo client-side and server-side (rules).
- Honesty: fake voice-note recording removed (button hidden; `toggleVoiceRecording` sets `voice_unavailable` error). Officer dashboard client role-switch icon removed.
- Tests: `test/phase3_test.dart` (13) — Drift round-trip, legacy migration, offline→sync, dead-letter at 5 retries, future-retry skip, officer resolve gate, confirm-once via repo, EXIF strip. `integration_test/app_flow_test.dart` (3, device-only; no Android device in this env — wiring analyze-clean, run on device/emulator).
- Freezed: skipped (build_runner upgraded to ^2.17.1 for drift_dev; freezed migration = model churn for no runtime gain — Drift rows + copyWith models suffice). Real Firebase projects + branding assets remain blockers (see Phase 2 note).

## Phase 4 (2026-12-12) — release hardening + CI + honest docs
- Signing: `android/app/build.gradle.kts` fails fast without `android/key.properties` (no debug-key fallback); release `isDebuggable=false`, R8/shrink on. CI (tag) decodes `KEYSTORE_BASE64`, writes key.properties, builds signed AAB with `--obfuscate --split-debug-info`; missing secrets fail the job. SDK levels stay Flutter-driven (compile/target 36, min 24 on Flutter 3.47).
- Manifest: `POST_NOTIFICATIONS` (API 33+ FCM), package-visibility queries for `tel:` dial + `https:` view intents. `allowBackup=false`, cleartext blocked (unchanged).
- Tiles: prod flavor without `TILE_URL_TEMPLATE` throws in config; map renders a placeholder instead of hammering tile.openstreetmap.org (`tileUrlTemplateOrNull`).
- Removed `hive_flutter` (unused). Added dev-only `flutter_launcher_icons` + `flutter_native_splash` config in pubspec — generation blocked on real branding assets (stubs; see SETUP). SplashView broken `assets/images/logo.png` path replaced with icon fallback (no substitute logo generated).
- CI: blocking gitleaks; coverage gate ≥70% on `lib/data/**`+`lib/services/**` (lcov parse in workflow); rules job runs Firestore emulator tests (was a hosting-deploy stub with continue-on-error).
- Goldens: `test/golden_test.dart` now has real `matchesGoldenFile` (en-light, ne-dark) + captures copied to `docs/user-guide/screenshots/`.
- Docs corrected to measured truth: SETUP (dart-define, flavors, signing, branding blocker), SECURITY + MASVS (evidence table; pinning/auth gaps stated), API (Drift tables, Firestore layout), RUNBOOK, RELEASE-CHECKLIST (Play data-safety answers, target-API verify note), DEPENDENCIES (outdated audit).
- STE: `tools/ste_check.py` built and run. English guides rewritten imperative/active; measured 100.0% (135 sentences, 0 failing) — replaces fabricated ~82%/~95% in the old report. Nepali guides rewritten to match (same structure/labels). Screenshots from goldens with alt-text note.
- Remaining blockers (unchanged, honest): real Firebase projects + App Check enforcement, branding assets, physical-device gates, server-side rate-limit write enforcement, osv-scanner in CI.

## Phase 5 (2026-12-12) — security fixes only (scope chosen by owner)
- Rate limit enforced: `onIssueCreated` deletes the (21st+/day) report and awards no points; points claim made atomic (no double-award on duplicate event delivery).
- `setUserRole` precedence bug fixed (`!x === true` → explicit unauthenticated/permission-denied checks).
- `deleteAccount`: chunked batches (was single batch >500 fails), deletes own issues' confirmations subcollections + own confirmations on others' issues (counter decremented), best-effort Storage cleanup under `reports/{uid}/`.
- Client↔server contract fixed: prod create now sends `reporterUid` + camelCase severity defaults (was: rules denied every create; severity read back as low/0); photo path `issues/{ticketId}/photo.jpg` → `reports/{uid}/{ticketId}/photo.jpg` to match storage.rules (was: catch-all deny). Signed-out prod sync now fails to retry/dead-letter instead of forging uid.
- Rules: citizen create must carry `severityScore==0`/`severityLevel=='low'` (no forged criticals). Rules tests 5→6, all pass in emulator.
- CI: added `osv` job (google/osv-scanner-action, blocking), `functions-build` job; fixed rules job (was `npx --prefix` with no firebase-tools installed → now installs firebase-tools@^15). Local osv scan: 26 vulns → bumps/overrides → clean.
- Gates: analyze clean, format clean, 49 flutter tests pass, 6 rules tests pass, functions `tsc` clean.
- Remaining blockers (unchanged): real Firebase projects + App Check console enforcement, branding assets (25-byte stubs), physical-device gates, firebase-admin v14 modular migration (v12 pinned + uuid override), live auth providers.

## Phase 6 (2026-12-13) — theme-token enforcement + rules expansion
- All hardcoded `Color(0x…)` literals removed from `lib/views/**` and `lib/widgets/**`; widgets use `context.fixTheme` (ThemeExtension). New exact-value tokens in `design_tokens.dart`: `systemBlue` #007AFF, `systemGreen` #34C759, `systemOrange` #FF9F0A, `systemRed` #FF3B30, `labelSecondary` #6E6E73, `fill` #F2F2F7, `separator` #E5E5EA, `selectedFill` #E5F1FF, `mapPlaceholder` #E8ECEF, `materialGrey600`.
- Status-chip colors now come from tokens: submitted→systemGray, verified→systemBlue, assigned→secondary (#456081), inProgress→ctaOrange (#FF6B35), resolved→severityLow (#43A047). One intentional visual change vs pre-Phase-6 (in-progress orange aligns with design system); goldens regenerated (diff verified = chip color + one text color, reverted to exact token).
- Branding: misspelled `spalshscreen.jpeg` copied to correct `splashscreen.jpeg` (1512x2688 real JPEG), misspelled file removed. `logo.png` and `assets/images/*.png` remain 25-byte stubs — launcher icons/splash generation still blocked.
- Rules tests expanded 6→10 (emulator, all pass): officer resolve without photo denied, officer wrong-ward denied, double-confirm denied, confirm-as-other denied, signed-out read denied, leaderboard write denied.
- Gates: analyze clean, format clean, 49 flutter tests pass, 10 rules tests pass, functions `tsc` clean, coverage 75.0% (686/915).

## Phase 8 (2026-12-13) — honest l10n formatting (Nepali numerals + BS dates)
- Before Phase 8 the **Nepali numerals** and **Bikram Sambat dates** settings toggles persisted flags (`UserProfile.useNepaliNumerals`/`useBsDates`) that nothing read — fake controls. Now `lib/core/utils/locale_format.dart` implements them for real: Devanagari digit conversion (`toNepaliDigits`) and AD→BS conversion over a verified month-length table (BS 2075–2095; source nepali-datetime, anchors 1 Baisakh 2081=2024-04-13 / 2082=2025-04-14 / 2083=2026-04-14, round-trips checked; out-of-range falls back to Gregorian, never guesses).
- Wiring: `LocaleFormat` exposed by Feed/IssueDetail/Profile/OfficerDashboard viewmodels from the profile; consumed by `StatusTimeline.dateTime` (absolute dates) and `number()` in Home stats + pending-sync banner, Profile points, IssueDetail confirmations, OfficerDashboard stats (total/resolved %/avg hrs/SLA/open issues; officer VM takes optional AuthRepository). Ticket IDs stay ASCII (identifiers, not display numbers).
- Tests: `test/phase8_test.dart` (9) + goldens `timeline_{en_light_bs,ne_dark_bs,en_dark_gregorian}.png`; guide screenshots copied to `docs/user-guide/screenshots/`. Gates: analyze clean, format clean, 63 flutter tests, coverage 76.1% (728/957, domain/data+utils), 10 rules tests, STE 100.0% (135 sentences), functions `tsc` clean.
- Branding (user-requested fix): still blocked — `assets/branding/logo.png` + `assets/images/*.png` remain 25-byte text stubs; no real logo exists anywhere in the repo (only Flutter-template default icons, which are not the project logo and must not be substituted). Exact assets + generation commands in SETUP.md "Branding". Firebase projects, tile key, keystore, physical-device gates remain external blockers (unchanged).

## Phase 7 (2026-12-13) — documentation truth pass + final gates
- Fixed stale pre-Drift text in this file (State Management, Repositories, Offline-First sections now describe Drift); SETUP branding section updated (splash renamed in Phase 6; logo/category stubs still blocked).
- `docs/README.md`: Drift tech stack, full docs index, dev commands matching CI gates (coverage, rules emulator, STE).
- `docs/DEPENDENCIES.md`: `shared_preferences` marked legacy-migration-only; `hive_flutter` row corrected to "removed in Phase 4".
- Re-ran every gate on the committed tree (see commit message for output): analyze clean, format clean, 49 flutter tests, coverage 75.0%, 10 rules tests, STE 100.0% (135 sentences, 0 failing), functions `tsc` clean.
- Unchanged external blockers: real Firebase projects + App Check console enforcement, branding assets (`logo.png` + category images are 25-byte stubs), physical-device QA, firebase-admin v14 modular migration, live auth providers, tile provider key.
