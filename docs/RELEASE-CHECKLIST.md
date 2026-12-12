# FixMyCity Release Checklist

## Pre-Build

- [ ] `flutter pub get` - dependencies installed
- [ ] `flutter analyze` - zero errors, zero warnings
- [ ] `dart format lib/` - code formatted
- [ ] Test on physical device (not just emulator)

## Android

- [ ] `android/app/src/main/AndroidManifest.xml` permissions correct
- [ ] `android/app/build.gradle`:
  - `compileSdkVersion 34`
  - `minSdkVersion 21`
  - `targetSdkVersion 34`
- [ ] `android/app/google-services.json` present (Firebase)
- [ ] `android/app/src/main/res/mipmap/ic_launcher.png` adaptive icon

### Build & Test

```bash
flutter build appbundle --release --obfuscate --split-debug-info=debug_info
```

### Google Play Console

- [ ] App signature (App Signing by Google Play)
- [ ] Data safety form completed
- [ ] Content rating completed
- [ ] Privacy policy URL configured
- [ ] Store listing (EN + NE)
- [ ] Screenshots (EN + NE, light + dark)

## iOS

- [ ] `ios/Runner/Info.plist`:
  - Camera usage description
  - Location usage descriptions
- [ ] `ios/Podfile`:
  - `platform :ios, '14.0'`
- [ ] `ios/Runner/GoogleService-Info.plist` (Firebase)
- [ ] Xcode signing certificate configured

### Build & Test

```bash
flutter build ios --release --no-codesign
```

### App Store Connect

- [ ] App version (CFBundleShortVersionString)
- [ ] Build number (CFBundleVersion)
- [ ] Privacy policy URL
- [ ] Screenshots (EN + NE)

## Localization

- [ ] All strings in `strings_en.dart`
- [ ] All strings in `strings_ne.dart`
- [ ] No hardcoded English in UI
- [ ] Test language toggle flow

## Final QA

- [ ] Offline report submission → sync on reconnect
- [ ] Officer status transitions
- [ ] Severity scoring accuracy
- [ ] Badge unlock thresholds
- [ ] Light/dark mode switching
- [ ] Font scaling up to 200%
- [ ] TalkBack accessibility

## Documentation

- [ ] `docs/README.md`
- [ ] `docs/ARCHITECTURE.md`
- [ ] `docs/SETUP.md`
- [ ] `docs/API-and-DATA-MODEL.md`
- [ ] `docs/SECURITY.md`
- [ ] `docs/RELEASE-CHECKLIST.md`
- [ ] `docs/DEPENDENCIES.md`
- [ ] `user-guide/en/USER-GUIDE.md`
- [ ] `user-guide/ne/USER-GUIDE.md`
- [ ] `user-guide/en/OFFICER-GUIDE.md`
