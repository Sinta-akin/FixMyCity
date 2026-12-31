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
flutter run \
  --dart-define=TILE_URL_TEMPLATE='https://your-provider/{z}/{x}/{y}.png' \
  --dart-define=TILE_ATTRIBUTION='...' \
  --dart-define=WHATSAPP_NUMBER=977XXXXXXXXX
```

Without `TILE_URL_TEMPLATE` the map falls back to
tile.openstreetmap.org — dev only, do not ship.

Firebase config lives in `lib/firebase_options.dart` (flutterfire-style,
generated from `firebase apps:sdkconfig`). There are no Android flavors
(single app, single project — see Firebase section below). To run fully
offline demo mode:

```bash
flutter run --dart-define=DEMO_MODE=true
```

Local emulators (auth 9099 / firestore 8080 / storage 9199):

```bash
firebase emulators:start
flutter run --dart-define=USE_EMULATOR=true
```

## Android (single app, no flavors)

Single `applicationId`: `com.fixmystreet.fixmystreet`
(`android/app/build.gradle.kts`).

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
flutter build appbundle --release \
  --obfuscate --split-debug-info=build/debug-info
```

Keep the split debug info with the release. Upload it to Play Console
for deobfuscation. Never commit the keystore or `../android/key.properties`.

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

Project: **`fixmycity-57717`** (single project, single Android app
`com.fixmystreet.fixmystreet`, single iOS app
`com.fixmystreet.fixmystreet`). Flavors were removed — dev data and prod
data share one project until a later split. `.firebaserc` pins the
default project.

Native config (gitignored, regenerate anytime):

```bash
firebase apps:sdkconfig ANDROID 1:643611885293:android:567d3f2ffd8724b511d6e4 \
  --project fixmycity-57717 -o android/app/google-services.json
firebase apps:sdkconfig IOS 1:643611885293:ios:00320df0c7e2cd7d11d6e4 \
  --project fixmycity-57717 -o ios/Runner/GoogleService-Info.plist
# Then refresh lib/firebase_options.dart values from the new output
# (or run: flutterfire configure --project=fixmycity-57717
#        --android-package-name=com.fixmystreet.fixmystreet
#        --ios-bundle-id=com.fixmystreet.fixmystreet)
```

Console steps — **manual, no CLI equivalent** (must be done by project owner):

1. **Firestore** — enable Cloud Firestore API
   (<https://console.developers.google.com/apis/api/firestore.googleapis.com/overview?project=fixmycity-57717>),
   then create database `(default)` in `asia-south1`.
   CLI equivalent once API enabled:
   `firebase firestore:databases:create "(default)" --location asia-south1`
2. **Storage** — create bucket `fixmycity-57717.firebasestorage.app`.
3. **Auth → Sign-in method** — enable **Google** (support email + OAuth
   consent) and **Email/Password → Email link (passwordless)**.
   - Register SHA-1/SHA-256 fingerprints on the Android app
     (Project settings → Your apps → Android → Add fingerprint).
     Debug keystore SHA-1 (this dev machine):
     `02:DB:3F:6A:AA:41:BC:8E:25:E0:4A:39:76:74:57:35:B9:97:77:EC`,
     SHA-256:
     `CB:CE:32:74:0F:EB:94:40:1F:9B:70:14:40:01:68:40:29:22:23:BE:F2:ED:52:AE:66:39:8C:88:5C:67:B4:B8`.
     Add release-keystore SHA pair + Play App Signing SHA pair the same
     way when available; Google Sign-In fails without a matching SHA.
   - After enabling Google, re-download `GoogleService-Info.plist` and copy
     `CLIENT_ID` → `GIDClientID` and `REVERSED_CLIENT_ID` →
     `CFBundleURLSchemes` in `ios/Runner/Info.plist` (currently placeholder).
   - **Authorized domains**: email-link continue URL
     (`FirebaseAuthRepository.emailLinkUrl`, default
     `https://fixmycity-57717.firebaseapp.com/finishSignUp`) must be
     allowed. For app-link opening on Android/iOS you need a **custom
     Firebase Hosting domain** (default `*.firebaseapp.com` domains cannot
     be used as `linkDomain`): register a custom domain in Hosting, set it
     as `linkDomain`, and update the Android intent-filter host in
     `android/app/src/main/AndroidManifest.xml` + iOS associated-domains
     entitlement (`applinks:<domain>`) to match. Until then email links
     complete in-browser/manual paste only.
4. **App Check** — register Android (Play Integrity) + iOS
   (DeviceCheck/App Attest), get a debug token for dev devices, enforce on
   Firestore/Storage/Functions once clients verify clean. Client activates
   Play Integrity in release, debug provider in dev
   (`lib/core/firebase_bootstrap.dart`).
5. **Blaze plan** — required to deploy Cloud Functions. Confirm billing
   enabled on `fixmycity-57717`.
6. Grant officer roles only (server-side, see `functions/src/index.ts`
   `setUserRole`). Never grant from the client.

Deploy (after console steps 1–5):

```bash
firebase deploy --only firestore:rules,firestore:indexes,storage,functions
```

Seed wards (Admin SDK; client writes denied by rules):

```bash
gcloud auth application-default login   # or GOOGLE_APPLICATION_CREDENTIALS
npm --prefix functions install
node tools/seed_wards.mjs               # seeds assets/data/kathmandu_wards.json
```

Local emulator (rules tests):

```bash
npm --prefix test/rules ci
npx firebase emulators:exec --only firestore,auth \
  --project fixmystreet-demo "npm --prefix test/rules test"
```

## Run

```bash
flutter run                        # Firebase (if configured) or demo fallback
flutter run --dart-define=DEMO_MODE=true   # fully offline demo
flutter analyze
flutter test
python3 tools/ste_check.py        # STE gate for English guides
```

## iOS (not in release scope)

Android is the target platform. iOS folders exist from the Flutter
template. Do not ship iOS until Info.plist usage descriptions, signing,
and a Mac/Xcode environment are verified.
