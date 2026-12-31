# FixMyCity Setup

## Prerequisites

- Flutter stable (see `flutter --version`; project developed on 3.47.5)
- Dart SDK bundled with Flutter
- Android Studio or VS Code with the Flutter extension
- Android SDK platform 36 (compile/target come from `flutter.*Version`)
- Xcode 14+ only for iOS builds (not required for Android release)

## Clone and Install

```bash
git clone <repo-url>
cd FixMyCity
flutter pub get
```

## Configuration (dart-define, never committed)

Secrets and endpoints come from `--dart-define-from-file` or repeated
`--dart-define=` flags. See `.env.example` for the full list.
`lib/core/config.dart` is the single reader. No `lib/core/env.dart`.

Required for a prod build:

```bash
flutter run --flavor prod \
  --dart-define=FLAVOR=prod \
  --dart-define=TILE_URL_TEMPLATE='https://your-provider/{z}/{x}/{y}.png' \
  --dart-define=TILE_ATTRIBUTION='...' \
  --dart-define=WHATSAPP_NUMBER=977XXXXXXXXX
```

Without `TILE_URL_TEMPLATE` the prod map renders no tiles (fail loud,
see `lib/core/config.dart`). Dev/staging fall back to
tile.openstreetmap.org — dev only.

Firebase (per flavor project; dev runs offline without it):

```bash
--dart-define=FIREBASE_API_KEY=... \
--dart-define=FIREBASE_AUTH_DOMAIN=... \
--dart-define=FIREBASE_PROJECT_ID=... \
--dart-define=FIREBASE_STORAGE_BUCKET=... \
--dart-define=FIREBASE_MESSAGING_SENDER_ID=... \
--dart-define=FIREBASE_APP_ID=...
```

## Android Flavors

Defined in `android/app/build.gradle.kts`:

| Flavor | applicationId |
|--------|---------------|
| dev | `com.fixmystreet.fixmystreet.dev` |
| staging | `com.fixmystreet.fixmystreet.staging` |
| prod | `com.fixmystreet.fixmystreet` |

Build values come from Flutter defaults: compileSdk 36, targetSdk 36,
minSdk 24 (Flutter 3.47 template). Verify with
`flutter build appbundle --release` output before upload.
Google Play currently requires target API 35+ for new apps and updates
(verify at submission time; do not hardcode the number here).

## Signing (release)

Create `android/key.properties` (gitignored). The release build type
fails fast without it — no debug-key fallback.

```properties
storeFile=/absolute/path/to/release.jks
storePassword=...
keyAlias=...
keyPassword=...
```

CI (tag builds) decodes `KEYSTORE_BASE64` and writes this file from
secrets. See `.github/workflows/ci.yml`.

```bash
flutter build appbundle --release --flavor prod \
  --dart-define=FLAVOR=prod \
  --obfuscate --split-debug-info=build/debug-info
```

Keep the split debug info with the release. Upload it to Play Console
for deobfuscation. Never commit the keystore or `key.properties`.

## Branding (BLOCKED — assets required)

`assets/branding/logo.png` is still a 25-byte text stub;
`assets/images/*.png` are stubs. `assets/branding/splashscreen.jpeg`
is now a real 1512x2688 JPEG (renamed from the misspelled
`spalshscreen.jpeg` in Phase 6).

Required before any release (drop real files over the stubs —
do not rename or reference other files; current stubs contain
the literal text of another asset path):

- `assets/branding/logo.png` — real PNG, 1024x1024, transparent
  background, square (launcher icon + splash source).
- `assets/images/avatar.png`, `garbage.png`, `placeholder.png`,
  `pothole.png`, `streetlight.png`, `water.png` — real PNGs
  (category art shown on cards/detail; ≥480px wide recommended).
- Keep `assets/branding/splashscreen.jpeg` as-is (real 1512x2688).

Then run (config already in `pubspec.yaml`: adaptive icon bg
`#007AFF`, Android 12 splash `#F5F5F7`):

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
flutter analyze   # generation touches android/ios res; verify clean
```

Running these commands on the current stubs fails by design —
the tools refuse non-image input, which is why generation is
blocked until the real PNGs land. No substitute logo is
generated (AGENTS.md honesty rule).

Config for both lives in `pubspec.yaml` (Phase 4). Do not generate a
substitute logo; provide the real assets.

## Firebase Setup

1. Create three projects (dev/staging/prod) or one project with three
   Android apps, one per flavor applicationId.
2. Place `google-services.json` in `android/app/src/<flavor>/` per flavor
   (gitignored). The app also accepts dart-define options (above), so
   google-services.json is optional when defines are supplied.
3. Deploy rules and functions:

```bash
firebase deploy --only firestore:rules,storage,functions
```

4. Enable App Check (Play Integrity) in the console and enforce it on
   Firestore, Storage, and Functions. The client activates Play
   Integrity in release and the debug provider in dev
   (`lib/core/firebase_bootstrap.dart`).
5. Grant officer roles only (server-side, see `functions/src/index.ts`
   `setUserRole`). Never grant from the client.

Local emulator (rules tests):

```bash
npm --prefix test/rules ci
npx firebase emulators:exec --only firestore,auth \
  --project fixmystreet-demo "npm --prefix test/rules test"
```

## Run

```bash
flutter run --flavor dev          # offline/demo capable
flutter analyze
flutter test
python3 tools/ste_check.py        # STE gate for English guides
```

## iOS (not in release scope)

Android is the target platform. iOS folders exist from the Flutter
template. Do not ship iOS until Info.plist usage descriptions, signing,
and a Mac/Xcode environment are verified.
