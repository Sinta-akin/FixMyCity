# FixMyCity Architecture

## System Overview

FixMyCity is an offline-first Flutter mobile app with a two-role system:
- **Citizen**: Report issues, track status, earn points
- **Officer**: Triage queue, assign work, resolve issues

### Architecture Pattern

```
Feature-First Clean Architecture
lib/
├── core/           # Cross-cutting concerns (theme, routes, DI)
├── data/           # Data sources (repositories, models, providers)
├── services/       # Domain services (pure Dart, testable)
├── viewmodels/     # Business logic per screen
├── views/          # UI layer (thin, reactive to VMs)
└── widgets/        # Reusable widgets
```

## Data Flow

```
User Action → ViewModel → Service → Repository → LocalStorage
                                         ↓
                                    Cloud (Firestore)
```

### State Management

- **Riverpod** for dependency injection and state
- **ChangeNotifier** in ViewModels for UI reactivity
- **SharedPreferences** for local persistence (Hive planned for P1)

### Navigation

- Named routes with `RouteGenerator`
- Role-based route guards
- Deep linking support for issue detail

## Core Components

### Models (`lib/data/models/`)
- **IssueReport**: Civic issue entity with severity, status, location
- **UserProfile**: Citizen profile with points, badges, language
- **Ward**: Administrative division (Province → District → Municipality → Ward)
- **Location**: GPS coordinates + address + landmark

### Repositories (`lib/data/repositories/`)
- **LocalStorage**: SharedPreferences wrapper for offline cache
- **IssueRepository**: CRUD operations for issues
- **AuthRepository**: Profile, points, language, badges
- **LocationRepository**: GPS, ward resolution

### Services (`lib/services/`)
- **SeverityService**: Deterministic scoring (base + landmark bonus + confirmations)
- **TicketService**: FMS-XXXX ticket ID generation
- **SeedService**: Demo data seeding (Kathmandu Ward 12)

## Offline-First Design

1. **LocalStorage** is the source of truth
2. Reports saved immediately to Hive (SharedPreferences for MVP)
3. Sync service listens for connectivity changes
4. Outbox pattern for unsynced reports

## Security

- OWASP MASVS L1 minimum
- App Check (Play Integrity) for production
- Firestore security rules with role-based access
- No secrets in code (dart-define)
- Network security config (HTTP blocked)

## Internationalization

- EN (English) + NE (नेपाली)
- ARB-style string maps
- Locale detected from device or user preference
