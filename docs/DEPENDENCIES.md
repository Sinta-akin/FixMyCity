# FixMyCity Dependencies

| Package | Version | License | Purpose |
|---------|---------|---------|---------|
| flutter | sdk: flutter | BSD-3-Clause | Core framework |
| flutter_riverpod | ^2.5.0 | MIT | State management |
| shared_preferences | ^2.3.0 | BSD-3-Clause | Offline storage |
| url_launcher | ^6.3.0 | BSD-3-Clause | WhatsApp deep links |
| image_picker | ^1.1.0 | BSD-3-Clause | Camera/gallery photos |
| geolocator | ^14.2.0 | MIT | GPS location |
| flutter_map | ^7.0.1 | MIT | OpenStreetMap rendering |
| latlong2 | ^0.9.0 | MIT | Latitude/longitude types |
| hive | ^2.2.3 | BSD-3-Clause | Local database (pending) |
| hive_flutter | ^1.1.0 | BSD-3-Clause | Flutter Hive integration |
| path_provider | ^2.1.1 | BSD-3-Clause | File system paths |

## Dev Dependencies

| Package | Version | License | Purpose |
|---------|---------|---------|---------|
| flutter_test | sdk: flutter | BSD-3-Clause | Unit tests |
| flutter_lints | ^6.0.0 | MIT | Lint rules |
| hive_generator | ^2.0.1 | BSD-3-Clause | Hive codegen |
| build_runner | ^2.4.8 | MIT | Code generation runner |

## Unused Imports Removed

- No firebase packages (P2 cloud sync)
- No geocoding (replaced with hardcoded demo data)

## Future Dependencies

| Package | Reason |
|---------|--------|
| firebase_core, firebase_auth, cloud_firestore | P2 cloud sync |
| flutter_map_tile_caching | OSM tile caching |
| geocoding | Reverse geocoding |
| flutter_localizations | Intl-based localization |
