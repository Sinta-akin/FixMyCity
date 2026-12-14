// FixMyStreet — Core Config (environment via --dart-define)
// ponytail: no flutter_dotenv, no runtime .env parsing

/// WhatsApp number in E.164 format (no +, no spaces).
/// REQUIRED for WhatsApp ticketing; empty disables the send button.
String get whatsappNumber {
  const defined = String.fromEnvironment('WHATSAPP_NUMBER');
  return defined;
}

/// Base URL for demo images. Empty = use bundled assets.
String get demoImageBaseUrl {
  const defined = String.fromEnvironment('DEMO_IMAGE_BASE_URL');
  return defined;
}

/// Firebase is "configured" only after `initFirebaseIfConfigured()`
/// succeeds at startup (sets [firebaseInitialized]). Before that — and
/// in demo builds — [hasFirebaseConfig] is false and the app runs offline.
/// Single project, single app (flavors removed 2026-12 — see docs/SETUP.md).
/// The `--dart-define=DEMO_MODE=true` escape hatch forces offline demo mode
/// for tests and local development without a Firebase project.
bool get isDemoMode {
  const defined = String.fromEnvironment('DEMO_MODE');
  if (defined.isNotEmpty) return defined == 'true';
  return !firebaseInitialized;
}

/// Set by `initFirebaseIfConfigured()` after a successful
/// `Firebase.initializeApp`. False in tests / demo builds.
bool firebaseInitialized = false;

bool get hasFirebaseConfig => firebaseInitialized;

/// True when `--dart-define=USE_EMULATOR=true` (local Firebase emulators).
bool get useEmulator => const String.fromEnvironment('USE_EMULATOR') == 'true';

/// Map tile URL template. Production MUST set TILE_URL_TEMPLATE to a
/// provider whose terms allow production use (e.g. Mapbox/MapTiler key).
/// Default points at tile.openstreetmap.org for dev only — do not ship.
String get tileUrlTemplate {
  const defined = String.fromEnvironment('TILE_URL_TEMPLATE');
  if (defined.isNotEmpty) return defined;
  return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
}

/// True when the OSM dev fallback would be used.
bool get usesDevTileFallback =>
    const String.fromEnvironment('TILE_URL_TEMPLATE').isEmpty;

/// Non-throwing variant for UI.
String? get tileUrlTemplateOrNull => tileUrlTemplate;

String get tileAttribution {
  const defined = String.fromEnvironment('TILE_ATTRIBUTION');
  return defined.isNotEmpty ? defined : '© OpenStreetMap contributors';
}
