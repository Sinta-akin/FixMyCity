# FixMyCity

Flutter civic issue reporting app (FixMyStreet) — offline-first reports, OSM-style map demo, WhatsApp ticketing, officer dashboard.

## Run locally

```sh
flutter pub get
flutter run --dart-define=WHATSAPP_NUMBER=91XXXXXXXXXX
```

See `.env.example` for compile-time env vars. Never commit `.env`.

## Tests

```sh
flutter test
flutter analyze
```
