# FixMyCity

Offline-first civic issue reporting app for Nepal. Citizens photograph problems (potholes, garbage, streetlights, water leaks), the app attaches GPS location, and the report goes to the correct ward/municipality officer.

## Features

- **Citizen Mode**: Report issues with photo + GPS, track status, earn points & badges
- **Officer Mode**: Priority queue, SLA tracking, assign crews, upload resolution proof
- **Offline-First**: Reports saved locally, sync when online
- **Nepali Localization**: Full support for Nepali (नेपाली) and English
- **Apple-Inspired UI**: Clean, minimal design with fluid animations

## Tech Stack

- Flutter 3.x + Dart 3.x
- Riverpod for state management
- Drift (SQLite) for offline queue; legacy SharedPreferences migrated once
- Flutter Map for OpenStreetMap rendering
- Geolocator for GPS
- Firebase (Auth, Firestore, Storage, FCM, Crashlytics, App Check) — guarded; demo runs offline without config

## Quick Start

```bash
# Install dependencies
flutter pub get

# Run on connected device
flutter run

# Build Android release
flutter build appbundle --release
```

## Project Structure

```
lib/
├── core/           # Theme, routes, DI, config
├── data/           # Models, repositories, providers
├── services/       # Business logic (severity, seed, ticket)
├── viewmodels/     # ViewModel layer
├── views/          # UI screens
└── widgets/        # Reusable widgets
```

## Development

```bash
# Run analyzer
flutter analyze

# Format code (project gate: lib/ test/ integration_test/)
dart format lib/ test/ integration_test/

# Run tests + coverage (CI gates domain/data >= 70%)
flutter test --coverage

# Firestore rules tests (emulator)
npm --prefix test/rules ci
firebase emulators:exec --only firestore,auth \
  --project fixmystreet-demo "npm --prefix test/rules test"

# STE check on English user guides
python3 tools/ste_check.py
```

## Documentation

- [Architecture](ARCHITECTURE.md) - System design and patterns
- [Setup](SETUP.md) - Environment configuration
- [Security](SECURITY.md) - Security considerations
- [API and Data Model](API-and-DATA-MODEL.md) - Firestore layout, Drift tables
- [Release Checklist](RELEASE-CHECKLIST.md) - Play Console gates
- [Runbook](RUNBOOK.md) - Incident response, rollback, key rotation
- [Dependencies](DEPENDENCIES.md) - Package justifications and audit
- [Threat Model](security/threat-model.md) - STRIDE analysis
- [MASVS Checklist](security/masvs-checklist.md) - OWASP coverage with evidence
- [User Guide (EN)](user-guide/en/USER-GUIDE.md) - Citizens
- [Officer Guide (EN)](user-guide/en/OFFICER-GUIDE.md) - Officers
- [STE Report](STE-REPORT.md) - Measured STE compliance results
