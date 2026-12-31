# FixMyCity Setup Guide

## Prerequisites

- Flutter SDK >= 3.22.0
- Dart SDK >= 3.10.0
- Android Studio or VS Code with Flutter extension
- Xcode 14+ (for iOS development)

## Environment Setup

### 1. Clone Repository

```bash
git clone <repo-url>
cd FixMyCity
flutter pub get
```

### 2. Configure Environment Variables

Create `lib/core/env.dart` with:

```dart
class Env {
  static const String whatsAppNumber = String.fromEnvironment(
    'WHATSAPP_NUMBER',
    defaultValue: '',
  );
  static const String demoImageBaseUrl = String.fromEnvironment(
    'DEMO_IMAGE_BASE_URL',
    defaultValue: '',
  );
  static const bool isDemoMode = String.fromEnvironment(
    'DEMO_MODE',
    defaultValue: 'true',
  ) == 'true';
}
```

### 3. Android Setup

Update `android/app/src/main/AndroidManifest.xml`:
- Add camera permission (already present)
- Add location permissions (already present)

Update `android/app/build.gradle`:

```gradle
android {
    compileSdkVersion 34
    defaultConfig {
        applicationId "com.fixmystreet.app"
        minSdkVersion 21
        targetSdkVersion 34
        versionCode 1
        versionName "1.0.0"
    }
}
```

### 4. iOS Setup

Update `ios/Runner/Info.plist`:
- Add camera usage description (already present)
- Add location usage descriptions (already present)

Update `ios/Podfile`:

```ruby
platform :ios, '14.0'
use_frameworks!
```

Run `pod install` in `ios/` directory.

### 5. Firebase Setup (Optional for P2)

Create `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
in `android/app/` and `ios/Runner/` respectively.

## Running the App

### Development Build

```bash
# Android emulator
flutter run

# iOS simulator
flutter run -d ios

# Physical device
flutter run --device-id=<device-id>
```

### Release Build

```bash
# Android AAB
flutter build appbundle --release

# iOS IPA
flutter build ios --release
```

## Troubleshooting

### iOS build fails with "No such module"
```bash
cd ios && pod install && cd ..
```

### Android build fails with SDK issues
```bash
flutter doctor --android-licenses
```

### Hot reload doesn't update code
```bash
flutter clean && flutter pub get && flutter run
```
