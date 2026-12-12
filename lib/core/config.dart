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

/// Whether running in demo mode (no Firebase, seeded data only).
/// Defaults to demo when no Firebase config present (dev builds).
bool get isDemoMode {
  const defined = String.fromEnvironment('DEMO_MODE');
  if (defined.isNotEmpty) return defined == 'true';
  return !hasFirebaseConfig;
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

/// Map tile URL template. Production MUST set TILE_URL_TEMPLATE to a
/// provider whose terms allow production use (e.g. Mapbox/MapTiler key).
/// Default points at tile.openstreetmap.org for dev only — do not ship.
/// Prod flavor without the define throws at map build time (fail loud,
/// never silently hammer the OSM tile server in production).
String get tileUrlTemplate {
  const defined = String.fromEnvironment('TILE_URL_TEMPLATE');
  if (defined.isNotEmpty) return defined;
  if (isProdFlavor) {
    throw StateError(
      'TILE_URL_TEMPLATE is required in prod flavor. '
      'Set it via --dart-define-from-file with a provider whose terms '
      'allow production use.',
    );
  }
  return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
}

/// True when the OSM dev fallback would be used. Used by the map view to
/// show a non-fatal banner in dev/staging instead of crashing.
bool get usesDevTileFallback =>
    const String.fromEnvironment('TILE_URL_TEMPLATE').isEmpty;

/// Non-throwing variant for UI: null when prod config is missing.
/// The map view renders a config-error placeholder instead of a map.
String? get tileUrlTemplateOrNull {
  try {
    return tileUrlTemplate;
  } on StateError {
    return null;
  }
}

String get tileAttribution {
  const defined = String.fromEnvironment('TILE_ATTRIBUTION');
  return defined.isNotEmpty ? defined : '© OpenStreetMap contributors';
}

/// Flavor: dev | staging | prod (via --dart-define=FLAVOR=prod).
String get appFlavor {
  const defined = String.fromEnvironment('FLAVOR', defaultValue: 'dev');
  return defined;
}

bool get isProdFlavor => appFlavor == 'prod';
