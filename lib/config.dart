// FixMyStreet — Environment configuration (compile-time via --dart-define)
// ponytail: no flutter_dotenv, no runtime .env parsing — uses String.fromEnvironment

const String kDefaultWhatsAppNumber = '919876543210'; // demo fallback

/// WhatsApp number in E.164 format (no +, no spaces).
/// Set via: `flutter run --dart-define=WHATSAPP_NUMBER=919876543210`
/// or in CI/CD pipeline.
String get whatsappNumber {
  const defined = String.fromEnvironment('WHATSAPP_NUMBER');
  return defined.isNotEmpty ? defined : kDefaultWhatsAppNumber;
}

/// Base URL for demo images. Empty = use bundled assets.
/// Set via: `flutter run --dart-define=DEMO_IMAGE_BASE_URL=https://cdn.example.com/fixmystreet/demo`
String get demoImageBaseUrl {
  const defined = String.fromEnvironment('DEMO_IMAGE_BASE_URL');
  return defined;
}

/// Whether running in demo mode (no Firebase, seeded data only).
/// Set via: `flutter run --dart-define=DEMO_MODE=true`
bool get isDemoMode {
  const defined = String.fromEnvironment('DEMO_MODE');
  return defined == 'true';
}

/// Firebase config (production only). All empty in demo mode.
String get firebaseApiKey => const String.fromEnvironment('FIREBASE_API_KEY');
String get firebaseAuthDomain =>
    const String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
String get firebaseProjectId =>
    const String.fromEnvironment('FIREBASE_PROJECT_ID');
String get firebaseStorageBucket =>
    const String.fromEnvironment('FIREBASE_STORAGE_BUCKET');
String get firebaseMessagingSenderId =>
    const String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
String get firebaseAppId => const String.fromEnvironment('FIREBASE_APP_ID');

bool get hasFirebaseConfig =>
    firebaseApiKey.isNotEmpty &&
    firebaseAuthDomain.isNotEmpty &&
    firebaseProjectId.isNotEmpty;
