# FixMyCity Release Checklist

## Blockers (must clear before upload)

- [ ] Branding assets replaced (`assets/branding/logo.png` 1024px PNG;
  `assets/branding/splashscreen.jpeg` real JPEG; category images) and
  `flutter_launcher_icons` + `flutter_native_splash` generated.
  Current assets are text stubs — see `docs/SETUP.md`. Do not ship.
- [ ] Real Firebase projects per flavor; App Check (Play Integrity)
  enforced in console on Firestore/Storage/Functions.
- [ ] Officer accounts provisioned server-side (`setUserRole`).
- [ ] `TILE_URL_TEMPLATE` set to a production-allowed provider.
- [ ] Signed build: `android/key.properties` present (build fails
  without it by design).

## Pre-Build Gates

- [ ] `flutter pub get`
- [ ] `flutter analyze` — zero issues
- [ ] `dart format --set-exit-if-changed lib/ test/ integration_test/`
- [ ] `flutter test --coverage` — domain/data coverage ≥ 70% (CI enforces)
- [ ] `python3 tools/ste_check.py` — English guides pass
- [ ] Rules tests: emulator run green (CI `rules` job)
- [ ] `flutter pub outdated` reviewed; output recorded in DEPENDENCIES.md
- [ ] Test on a physical Android device (offline→sync, confirm-once,
  officer resolve-with-photo). No device in CI — manual gate.

## Android Build

SDK levels come from Flutter (`flutter.compileSdkVersion` etc.):
compileSdk 36 / targetSdk 36 / minSdk 24 on Flutter 3.47. Verify the
values in the build output. Google Play requires target API 35+ for
new apps and updates at time of writing — verify the current
requirement in Play Console before submission; do not hardcode.

```bash
flutter build appbundle --release --flavor prod \
  --dart-define=FLAVOR=prod \
  --obfuscate --split-debug-info=build/debug-info
```

- [ ] AAB signed with the release key (never the debug key)
- [ ] Split debug info archived with the release
- [ ] Adaptive icon + monochrome themed icon present
- [ ] Android 12+ splash (light + dark) present
- [ ] `android:allowBackup="false"`, cleartext blocked, debuggable=false

## Google Play Console

- [ ] App Signing by Google Play enabled
- [ ] Data safety form:
  - Precise location collected (in-app report only, while-in-use),
    shared with the assigned ward office; not sold.
  - Photos collected (upload to Firebase Storage), EXIF-stripped.
  - Account data (email/name via sign-in provider), deletable in-app
    and via the account-deletion web URL.
  - No advertising ID. Crashlytics diagnostics, no PII.
- [ ] Content rating questionnaire completed
- [ ] Privacy policy URL live (hosted; link matches in-app text)
- [ ] Account deletion web URL live (Play requirement)
- [ ] Store listing EN + NE (title, short/full description)
- [ ] Screenshots EN + NE, light + dark (goldens in `test/goldens/`,
  guide captures in `docs/user-guide/screenshots/`)

## Localization

- [ ] All strings in `lib/core/l10n/strings_en.dart` + `strings_ne.dart`
- [ ] No hardcoded user-facing English in views (spot-check grep)
- [ ] Language toggle EN | नेपाली verified on device
- [x] Nepali numerals + Bikram Sambat date options in Settings
      (Phase 8: `lib/core/utils/locale_format.dart`; BS 2075–2095
      verified vs nepali-datetime; goldens `timeline_*_bs.png`)

## Final QA

- [ ] Offline report → sync on reconnect (ticket ID stable)
- [ ] Confirm-once enforced (second tap rejected, server-side in prod)
- [ ] Officer: assign → in-progress → photo → resolve; resolve blocked
      without photo
- [ ] SLA breach flag visible on overdue queue items
- [ ] Estimated priority label (no "AI" claims)
- [ ] Light/dark, font scale 200%, TalkBack pass
- [ ] WhatsApp button hidden when ward number unconfigured

## iOS

Not in release scope. Skip until Xcode environment, signing, and
Info.plist usage descriptions are verified on a Mac.

## Documentation

- [ ] `docs/README.md`, `ARCHITECTURE.md`, `SETUP.md`
- [ ] `docs/API-and-DATA-MODEL.md`, `SECURITY.md`, `RELEASE-CHECKLIST.md`
- [ ] `docs/RUNBOOK.md`, `docs/DEPENDENCIES.md`
- [ ] `docs/security/threat-model.md`, `docs/security/masvs-checklist.md`
- [ ] `docs/user-guide/en/USER-GUIDE.md` + `OFFICER-GUIDE.md`
- [ ] `docs/user-guide/ne/USER-GUIDE.md` + `OFFICER-GUIDE.md`
- [ ] `docs/STE-REPORT.md` numbers match a fresh `ste_check.py` run
