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

# Format code
dart format lib/

# Run tests
flutter test
```

## Documentation

- [Architecture](ARCHITECTURE.md) - System design and patterns
- [Setup](SETUP.md) - Environment configuration
- [Security](SECURITY.md) - Security considerations
