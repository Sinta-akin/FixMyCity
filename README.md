# FixMyCity

Offline-first civic issue reporting app for Nepal. Citizens report potholes, waste, drainage, water, electricity, and safety problems with a photo and GPS location. Ward officers triage the queue, assign crews, and resolve issues with photo proof.

![Flutter](https://img.shields.io/badge/Flutter-%3E%3D3.22.0-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%3E%3D3.10.0-0175C2?logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/Riverpod-%5E2.5.0-8B5CF6)
![go_router](https://img.shields.io/badge/go__router-%5E18.2.0-34495E)
![Drift](https://img.shields.io/badge/Drift-%5E2.36.0-4B5563)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%2F%20Firestore%20%2F%20Storage%20%2F%20FCM-DD2C00)
![Functions](https://img.shields.io/badge/Functions-Node%2020-339933?logo=node.js&logoColor=white)
![License](https://img.shields.io/badge/License-none%20specified-lightgrey)

## Key features

### Citizen

- Report an issue with a photo from camera or gallery, GPS location, a category, and a description. The app generates a ticket ID (for example `FMS-2841`).
- Categories: Road & Footpath, Waste Management, Drainage & Waterlogging, Drinking Water, Streetlight & Electricity, Public Safety & Parks, Other.
- View issues as pins on the map (`flutter_map`).
- Track an issue on the 5-step timeline: Submitted → Verified → Assigned → In Progress → Resolved.
- Confirm an issue with "I confirm too". Each user can confirm an issue only once. The server enforces this rule.
- View points and badges on the profile. Points and badges come only from Cloud Functions.
- Track your reports on the My Reports screen. The screen separates synced reports from pending-sync reports. Retry a failed sync from the pending list.

### Officer (server-assigned role only)

- View dashboard statistics: total issues, resolved percentage, average resolution time, SLA figures, open issues.
- Assign a crew to an issue.
- Mark an issue as in progress.
- Upload a resolution photo. Mark the issue resolved. The app and the Firestore rules block resolution without a photo.

### Platform

- Work offline first. The app saves reports to a local Drift (SQLite) database.
- Retry failed uploads with exponential backoff. The queue marks an item dead after 5 attempts. Retry dead items manually.
- Sync to Firebase in production (Firestore + Storage). The app strips EXIF metadata from photos before upload. Only the GPS coordinates you confirm stay attached.
- Run in demo mode without Firebase configuration. Demo mode uses bundled Kathmandu seed data and works fully offline.
- Switch language between English and Nepali. Optionally display Nepali numerals and Bikram Sambat dates. Stored timestamps remain UTC Gregorian.
- Use light or dark theme. The app bundles Inter and Noto Sans Devanagari fonts. No font loads from the network.
- Send a WhatsApp ticket to the ward officer. The app shows this action only when you configure `WHATSAPP_NUMBER`.

### Honest limits

- Priority is a deterministic rules engine (category weight + landmark + confirmations + waiting time). The app labels it "Estimated priority". It is not AI.
- Voice notes are not supported. The app removed the fake recording control.
- Branding assets are incomplete. See [Status](#status-and-known-blockers).

### Backend (Cloud Functions, `functions/`)

- `onIssueCreated` recomputes severity on the server, enforces 20 reports per user per day, and awards 10 points once per ticket.
- `confirmIssue` records one confirmation per user in a transaction and awards 5 points.
- `setUserRole` sets the citizen/officer role. Only an admin claim can call it.
- `deleteAccount` deletes the user, the user's issues, confirmations, and storage files.
- `dailyReportCount` returns the daily report count and limit.

## Tech stack and architecture

| Layer | Technology |
|---|---|
| UI framework | Flutter (`>=3.22.0` in `pubspec.yaml`; developed on 3.47.5) |
| Language | Dart (`>=3.10.0 <4.0.0`) |
| State | `flutter_riverpod ^2.5.0` for DI/providers, `ChangeNotifier` view models for screens |
| Routing | `go_router ^18.2.0` (`StatefulShellRoute` with role redirect guard) |
| Local DB | Drift `^2.36.0` (SQLite): offline queue, profile, prefs |
| Maps | `flutter_map ^7.0.1`, `latlong2 ^0.9.0` |
| Location / photo | `geolocator ^14.2.0`, `image_picker ^1.1.0`, `image ^4.13.1` (EXIF strip) |
| Backend | Firebase Auth, Firestore, Storage, App Check, Crashlytics, FCM (guarded — demo runs offline) |
| Functions | TypeScript on Node 20 (`firebase-functions ^5.0.1`, `firebase-admin ^12.1.0`) |
| Secure storage | `flutter_secure_storage ^11.2.0` |
| Connectivity | `connectivity_plus ^7.3.1` |
| Localization | `flutter_localizations` + custom EN/ने delegates |
| Lint | `flutter_lints ^6.0.0` |

Architecture pattern: MVVM-style layering migrating to feature-first clean architecture. Views stay thin. View models hold screen state. Repositories and services hold data logic. The `features/` folders are empty scaffolding; live code uses the layout below.

```
lib/
├── main.dart               # Active entry point (DI + Firebase bootstrap + Riverpod)
├── app.dart                # Alternate entry shim
├── core/                   # Config (--dart-define), DI, go_router, themes/tokens,
│                           #   Drift DB, l10n (EN/ने), secure token store, utils
├── data/                   # Models, repositories, Riverpod providers
├── services/               # Severity rules engine, ticket IDs, Kathmandu seed
├── viewmodels/             # ChangeNotifier view models, one per screen
├── views/                  # Screens: home, map, report, issue detail, my reports,
│                           #   profile, officer dashboard, ticket confirmed, splash
├── widgets/                # Bottom nav, issue card, status chips, timeline…
└── features/               # citizen/officer/onboarding/shared scaffold (empty)
functions/                  # TypeScript Cloud Functions (see above)
assets/                     # Fonts, branding, category images, ward JSON
docs/                       # Architecture, setup, security, guides (EN/ने)
test/                       # Unit, widget, golden tests + rules emulator tests
integration_test/           # Device flows: offline→sync, confirm, officer resolve
tools/                      # ste_check.py (STE gate for the English guides)
```

## Screenshots

Captures come from the golden tests in `test/golden_test.dart`. Regenerate them with:

```bash
flutter test --update-goldens test/golden_test.dart
```

| Capture | Screenshot |
|---|---|
| Issue card — English, light | ![Issue card, English light](test/goldens/issue_card_en_light.png) |
| Issue card — Nepali, dark | ![Issue card, Nepali dark](test/goldens/issue_card_ne_dark.png) |
| Status timeline — EN, Nepali numerals + Bikram Sambat dates | ![Status timeline EN with BS dates](test/goldens/timeline_en_light_bs.png) |
| Status timeline — NE dark, Bikram Sambat dates | ![Status timeline NE dark with BS dates](test/goldens/timeline_ne_dark_bs.png) |
| Status timeline — EN dark, Gregorian dates | ![Status timeline EN dark Gregorian](test/goldens/timeline_en_dark_gregorian.png) |

<!--
Full-app screenshots: drop real captures into docs/screenshots/ and uncomment.

![Home](docs/screenshots/home.png)
![Map](docs/screenshots/map.png)
![Report an issue](docs/screenshots/report.png)
![Officer dashboard](docs/screenshots/officer.png)
-->

## Getting started

### Prerequisites

- Flutter stable `>=3.22.0` (pubspec constraint). The project was developed on Flutter 3.47.5. Dart ships with Flutter. Run `flutter --version` to check.
- Android SDK. Flutter supplies the compile and target SDK versions (36 on the current template). Min SDK is 24.
- Node.js 20 — required for Cloud Functions and the Firestore rules tests.
- Firebase CLI (`firebase-tools`) — required for the emulator and for deploys.
- Python 3 — required only for `tools/ste_check.py` (standard library only).

### Install

```bash
git clone <repo-url>
cd FixMyCity
flutter pub get
```

### Configuration

- The app reads configuration from `--dart-define` flags. The app does not read a `.env` file at runtime.
- `.env.example` lists every supported key. Use it as your checklist. Never commit real values.

| Variable | Required | Purpose |
|---|---|---|
| `FLAVOR` | No (default `dev`) | `dev`, `staging`, or `prod` |
| `WHATSAPP_NUMBER` | No | Ward officer number in E.164 format without `+`. Empty hides the WhatsApp action. |
| `DEMO_MODE` | No | `true` forces demo mode. Default: demo when Firebase config is empty. |
| `DEMO_IMAGE_BASE_URL` | No | CDN base for demo images. Empty uses bundled assets. |
| `TILE_URL_TEMPLATE` | Yes, in `prod` | Map tile URL. The prod build fails without it. Dev falls back to `tile.openstreetmap.org`. |
| `TILE_ATTRIBUTION` | No | Tile copyright text. Default: `© OpenStreetMap contributors`. |
| `FIREBASE_API_KEY` | Yes, in production | Firebase API key. |
| `FIREBASE_AUTH_DOMAIN` | Yes, in production | Firebase auth domain. |
| `FIREBASE_PROJECT_ID` | Yes, in production | Firebase project ID. |
| `FIREBASE_STORAGE_BUCKET` | Yes, in production | Storage bucket. |
| `FIREBASE_MESSAGING_SENDER_ID` | Yes, in production | FCM sender ID. |
| `FIREBASE_APP_ID` | Yes, in production | Firebase app ID. |

Firebase initializes only when the API key, auth domain, and project ID are all set. Otherwise the app runs in offline demo mode.

Android flavors (`android/app/build.gradle.kts`):

| Flavor | applicationId |
|---|---|
| `dev` | `com.fixmystreet.fixmystreet.dev` |
| `staging` | `com.fixmystreet.fixmystreet.staging` |
| `prod` | `com.fixmystreet.fixmystreet` |

### Run

Demo mode (no Firebase config needed):

```bash
flutter run --flavor dev
```

With a WhatsApp number (replace the placeholder):

```bash
flutter run --flavor dev --dart-define=WHATSAPP_NUMBER=9779XXXXXXXX
```

### Build a release AAB

Release signing needs `android/key.properties`. The build fails fast without it. See `docs/SETUP.md`.

```bash
flutter build appbundle --release --flavor prod \
  --dart-define=FLAVOR=prod \
  --dart-define=TILE_URL_TEMPLATE='https://your-provider/{z}/{x}/{y}.png' \
  --obfuscate --split-debug-info=build/debug-info
```

## Tests and quality gates

```bash
flutter analyze
dart format --set-exit-if-changed lib/ test/ integration_test/
flutter test --coverage
```

- 63 unit, widget, and golden tests (measured at Phase 8).
- CI enforces ≥70% coverage on `lib/data/` and `lib/services/` (measured 76.1%).
- Firestore rules tests (10 tests, Firebase emulator):

```bash
npm --prefix test/rules ci
firebase emulators:exec --only firestore,auth \
  --project fixmystreet-demo "npm --prefix test/rules test"
```

- Cloud Functions build: `npm --prefix functions ci && npm --prefix functions run build`
- STE check on the English guides: `python3 tools/ste_check.py` (measured 100.0%, 135 sentences, 0 failing — see `docs/STE-REPORT.md`).
- CI (`.github/workflows/ci.yml`) runs analyze, the format gate, tests with the coverage gate, a gitleaks secret scan, an OSV vulnerability scan, the rules emulator tests, and the functions build. Tag builds (`v*`) build a signed AAB and need keystore secrets.
- Integration tests in `integration_test/app_flow_test.dart` run on a device or emulator.

After you change `lib/core/db/app_database.dart`, regenerate Drift code:

```bash
dart run build_runner build
```

## Status and known blockers

- Branding incomplete: `assets/branding/logo.png` and `assets/images/*.png` are 25-byte placeholder stubs. `assets/branding/splashscreen.jpeg` is a real 1512×2688 JPEG. Launcher-icon and splash generation stay blocked until real assets land. See `docs/SETUP.md`.
- No production Firebase project is configured in the repo. The app runs in demo mode until you supply the Firebase defines.
- Production map tiles need a provider key in `TILE_URL_TEMPLATE`. Do not ship the dev OpenStreetMap fallback.
- `lib/features/` folders are empty scaffolding. Live code uses the `core/data/services/viewmodels/views` layout.
- Android is the release target. The `ios/` folder comes from the Flutter template and is not release-ready.

## Documentation

- [docs/README.md](docs/README.md) — internal project overview
- [Architecture](docs/ARCHITECTURE.md)
- [Setup](docs/SETUP.md)
- [Security](docs/SECURITY.md) · [Threat model](docs/security/threat-model.md) · [MASVS checklist](docs/security/masvs-checklist.md)
- [API and data model](docs/API-and-DATA-MODEL.md)
- [Release checklist](docs/RELEASE-CHECKLIST.md)
- [Runbook](docs/RUNBOOK.md)
- [Dependencies](docs/DEPENDENCIES.md)
- [STE report](docs/STE-REPORT.md)
- [Citizen guide (EN)](docs/user-guide/en/USER-GUIDE.md) · [Citizen guide (ने)](docs/user-guide/ne/USER-GUIDE.md)
- [Officer guide (EN)](docs/user-guide/en/OFFICER-GUIDE.md) · [Officer guide (ने)](docs/user-guide/ne/OFFICER-GUIDE.md)

## Contributing

- Create a branch. Open a pull request against `main`.
- Use conventional commit messages. History uses forms such as `feat(phase8): …`, `fix: …`, `docs: …`.
- Run the quality gates before you open the pull request: `flutter analyze`, the format check, `flutter test --coverage`, and the rules emulator tests.
- Never commit `.env`, `android/key.properties`, keystores, or `google-services.json`. Git ignores all of them. CI runs a gitleaks secret scan.

## License

No license file exists in this repository. `pubspec.yaml` sets `publish_to: 'none'`. All rights remain with the project owner until a `LICENSE` file is added.
