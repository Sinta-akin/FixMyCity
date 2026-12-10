# FixMyStreet — Product Requirements Document

**Version:** 1.0
**Date:** 2026-12-09
**Author:** PRD Generator
**Status:** Draft

---

## 1. Executive Summary

FixMyStreet is an offline-first civic issue reporting mobile app built with Flutter and Dart that turns every citizen into a sensor for potholes, garbage piles, broken streetlights, and water leaks. It targets urban commuters, residents, and municipal ward officers in India who currently have no trusted, transparent way to get civic issues resolved. A citizen captures a photo with GPS, the app auto-scores severity, stores the report offline in Hive, syncs it to a public OpenStreetMap heatmap, and generates a one-tap WhatsApp ticket to the ward officer with a trackable status lifecycle and photo-proof closure. The expected outcome is measurable accountability: every complaint becomes public, time-stamped, SLA-tracked, and impossible to silently close.

---

## 2. Problem Statement

**Current state:** Citizens report civic issues by calling municipal offices, visiting ward offices, or using fragmented government portals. Reports enter paper registers or inboxes with no public ticket number, no live status, and no visible closure proof. Officers have no public SLA pressure, duplicate complaints for the same pothole are filed 50 times with no clustering, and residents in low-network areas cannot submit reports at all.

**Pain points:**
1. No tracking — citizen cannot see if complaint was received, assigned, or ignored.
2. No accountability — officer can claim an issue is fixed with no photo evidence.
3. No prioritization — critical safety hazards (deep pothole near school) queue behind cosmetic complaints.
4. Offline exclusion — villages, basements, and low-signal areas are digitally invisible.
5. Language/literacy barrier — English-only web portals exclude the majority of affected residents.

**Impact:** Potholes and garbage piles persist for weeks to months, causing road accidents, disease spread, and public frustration. Municipal budgets are allocated without ward-level evidence. Trust in local government erodes because grievance systems appear decorative.

---

## 3. Goals & Success Metrics

| Goal | Metric | Target | Measurement Method |
|------|--------|--------|-------------------|
| Make every report trackable | % of reports with ticket ID + status timeline visible to reporter | 100% | Local DB audit |
| Speed up resolution | Median time Submit → Resolved for Critical issues | < 48 hours (demo ward) | Dashboard SLA timer |
| Offline reliability | % reports submitted offline that sync successfully on reconnect | ≥ 99% | Sync queue log |
| Reporting friction | Median time to submit a report (photo → ticket) | < 60 seconds | In-app timing |
| Citizen engagement | Reports per active user per month | ≥ 3 | Hive/Firestore count |
| Public accountability | % resolved issues with resolution photo proof | 100% | Status-change audit |

**Hackathon success criteria:** Live demo completes offline → sync → map → WhatsApp → officer update → resolved with badge in under 2 minutes without venue Wi-Fi or paid API keys.

---

## 4. User Personas

### Citizen Reporter
- **Role:** Resident / commuter / two-wheeler rider aged 18–55
- **Goals:** Report a hazard in under a minute, see it fixed, earn recognition
- **Pain points:** Government portals are slow, English-only, and give no status; fears complaint will vanish
- **Technical proficiency:** Low–Medium (smartphone-only, WhatsApp-fluent)
- **Usage context:** On the street, mid-commute, possibly low network, one-handed, Hindi or English

### Ward Officer / Contractor
- **Role:** Municipal ward officer or assigned field contractor
- **Goals:** See ward priorities sorted by severity and age, assign work, prove completion
- **Pain points:** Hundreds of untriaged complaints, no SLA visibility, blamed for unresolved issues they never saw
- **Technical proficiency:** Medium
- **Usage context:** Office desktop/phone during work hours, needs WhatsApp alerts and a clean priority queue

### Ward Champion (power citizen)
- **Role:** Active resident, RWAs member, student volunteer
- **Goals:** Climb ward leaderboard, confirm duplicates, keep locality clean
- **Pain points:** Existing civic apps offer no motivation or recognition
- **Technical proficiency:** Medium–High
- **Usage context:** Evening rounds in locality, checks leaderboard and nearby unresolved pins

---

## 5. Functional Requirements

### FR-001: Report Submission with Photo + GPS
**Description:** Citizen creates a civic report from a photo (camera/gallery), auto-captured GPS coordinates, reverse-geocoded address, category, and optional description/voice note.

**User story:** As a Citizen Reporter, I want to report a pothole with a photo in under 60 seconds so that it enters the public system immediately.

**Acceptance criteria:**
- [ ] Camera and gallery both supported via image_picker
- [ ] GPS coordinates captured automatically within 3 seconds; manual pin-drop fallback if GPS denied/unavailable
- [ ] Address auto-filled via geocoding; editable text field
- [ ] Category is required from fixed list: Pothole, Garbage, Streetlight, Water Leakage, Damaged Road, Public Toilet, Stray Animal Zone, Other
- [ ] Photo is required; submission blocked with inline error if missing
- [ ] Ticket ID generated in format `FMS-XXXX` (sequential + random suffix, unique per report)
- [ ] Submission completes in < 1s when online; saves to Hive < 200ms when offline

**Priority:** P0
**Dependencies:** FR-003 (offline storage), FR-006 (map)

### FR-002: Automatic Severity Scoring
**Description:** App computes a severity score (0–100) and level (Critical/High/Medium/Low) from category base weight, landmark proximity, duplicate confirmations, and photo presence.

**User story:** As a Ward Officer, I want reports auto-prioritized so that dangerous hazards surface before cosmetic issues.

**Acceptance criteria:**
- [ ] Category base weights: Pothole 80, Water Leakage 70, Streetlight 60, Garbage 50, Damaged Road 65, Others 40
- [ ] +15 if within 200m of school/hospital/market/signal landmark (seeded landmark list)
- [ ] +5 per duplicate confirmation, capped at +20
- [ ] Critical ≥ 80, High 60–79, Medium 40–59, Low < 40
- [ ] Score and level displayed on report card and map pin; recomputed on each new confirmation

**Priority:** P0
**Dependencies:** FR-001, FR-009 (duplicates)

### FR-003: Offline-First Storage and Sync Queue
**Description:** All reports, user profile, and points are stored locally in Hive; unsynced reports sit in a pending queue and auto-sync when connectivity returns.

**User story:** As a Citizen Reporter in a low-signal area, I want my report saved on my phone and uploaded automatically when network returns so that I never lose it.

**Acceptance criteria:**
- [ ] Reports, profile, badges stored in Hive boxes; app fully functional in Airplane Mode
- [ ] Pending Sync screen lists queued reports with ticket IDs and timestamps
- [ ] connectivity_plus listener triggers sync attempt within 2s of reconnect
- [ ] Sync marks each report Synced/Sync Failed; failed items retry on next reconnect (max 5 retries, exponential backoff)
- [ ] No data loss on app kill while queued (verified by force-stop test)

**Priority:** P0
**Dependencies:** FR-001

### FR-004: Public Live Map (OpenStreetMap)
**Description:** All reports appear as clustered pins on an OpenStreetMap-based map; pin color encodes status, size encodes severity.

**User story:** As a Citizen Reporter, I want to see nearby unresolved hazards before riding through them so that I can avoid or upvote them.

**Acceptance criteria:**
- [ ] flutter_map with OSM tile layer — no Google Maps API key required
- [ ] Pin color: Red = Submitted/Pending, Yellow = In Progress, Green = Resolved, Grey = Synced-pending
- [ ] Pin area scales with severity score
- [ ] Tapping pin opens detail sheet: photo, category, ticket ID, address, time ago, status timeline, upvote count
- [ ] Map centers on user location; "My Reports" filter toggle
- [ ] Renders ≥ 200 seeded pins without jank (< 16ms frame budget on mid-range Android)

**Priority:** P0
**Dependencies:** FR-001, FR-003

### FR-005: WhatsApp Ticket Generation
**Description:** On submission (and on demand from detail view), app generates a pre-formatted WhatsApp message to the ward officer containing ticket ID, category, severity, location link, and report summary.

**User story:** As a Citizen Reporter, I want one tap to send a ready-made ticket to my ward officer on WhatsApp so that the complaint reaches the person who can fix it.

**Acceptance criteria:**
- [ ] Message template includes ticket ID, category, severity level, Google Maps query link (lat,lng), and timestamp
- [ ] url_launcher opens `https://wa.me/<officerNumber>?text=<encoded>` in WhatsApp/browser
- [ ] Officer number configurable per ward (seeded demo ward number in settings)
- [ ] Share fallback via share_plus if WhatsApp not installed
- [ ] Works offline: message composed and queued, launched on reconnect or copied to clipboard

**Priority:** P0
**Dependencies:** FR-001

### FR-006: Status Lifecycle with Photo-Proof Closure
**Description:** Every report moves through Submitted → Verified → Assigned → In Progress → Resolved, with timestamps; Resolved requires an officer-uploaded resolution photo.

**User story:** As a Citizen Reporter, I want to watch my complaint move through visible stages so that I trust it is actually being worked on.

**Acceptance criteria:**
- [ ] Status timeline visible on report detail with per-stage timestamps
- [ ] Only Officer Mode can advance status; Citizen Mode is read-only for status
- [ ] Transition to Resolved blocked until resolution photo attached; before/after photos shown side-by-side
- [ ] Every transition notifies reporter via in-app badge counter (push optional P2)
- [ ] Invalid transitions (e.g., Resolved → Submitted) rejected by state machine

**Priority:** P0
**Dependencies:** FR-001, FR-010 (officer mode)

### FR-007: Gamification — Points and Badges
**Description:** Reporters earn points for valid reports, confirmations, and resolutions; badges unlock at thresholds; ward leaderboard ranks citizens.

**User story:** As a Ward Champion, I want points and badges for fixing my locality so that reporting becomes a habit worth competing in.

**Acceptance criteria:**
- [ ] +10 per submitted report, +5 per duplicate confirmation, +20 when own report resolves
- [ ] Badges: First Reporter (1 report), Pothole Hunter (5 pothole reports), Ward Champion (500 pts), Garbage Warrior (5 garbage reports)
- [ ] Badge assets in `assets/badges/`; profile screen shows earned/locked badges
- [ ] Leaderboard lists top citizens by ward with points; seeded demo leaderboard offline-capable
- [ ] Points stored in Hive, survive restart

**Priority:** P1
**Dependencies:** FR-001, FR-006

### FR-008: Multilingual Interface (English / Hindi)
**Description:** Full UI available in English and Hindi with in-app language toggle; category labels and severity levels translated.

**User story:** As a Citizen Reporter with low English literacy, I want the app in Hindi so that I can report issues without language barriers.

**Acceptance criteria:**
- [ ] flutter_localizations + intl ARB files: `app_en.arb`, `app_hi.arb`
- [ ] Language toggle on Home/Settings, persists across restarts
- [ ] All P0 screens (Home, Report, Map, Detail, Officer) fully translated; no hardcoded user-facing strings
- [ ] Large touch targets (≥ 48dp) and icon-first category picker for low-literacy users

**Priority:** P1
**Dependencies:** All UI screens

### FR-009: Duplicate Detection and Confirmation
**Description:** New report within 50m of an existing open report is flagged as likely duplicate; user can confirm the existing report instead of creating a new one, boosting its severity.

**User story:** As a Citizen Reporter, I want to upvote an existing pothole report so that its urgency rises instead of scattering duplicate tickets.

**Acceptance criteria:**
- [ ] On GPS capture, app queries reports within 50m radius (haversine)
- [ ] If match found, dialog offers "Confirm existing report" or "Create new"
- [ ] Confirmation increments confirmations count, recomputes severity (FR-002), awards +5 pts
- [ ] Resolved reports excluded from duplicate matching

**Priority:** P1
**Dependencies:** FR-001, FR-002, FR-004

### FR-010: Officer Dashboard (Ward Admin)
**Description:** Officer Mode shows ward heatmap stats, priority queue sorted by severity × age, SLA breach highlighting, assignment, and resolution upload.

**User story:** As a Ward Officer, I want a single priority queue with SLA timers so that I never miss a critical complaint.

**Acceptance criteria:**
- [ ] Role switch (Citizen/Officer) in settings; demo build uses toggle, production would use verified accounts
- [ ] Queue sorted by severity score descending, then age ascending
- [ ] SLA: Critical > 48h unverified, High > 72h unresolved → row turns red with breach badge
- [ ] Stats header: total received, resolved %, avg resolution time, worst ward
- [ ] Officer can advance status (FR-006) and upload resolution photo from queue row

**Priority:** P0
**Dependencies:** FR-002, FR-006

### FR-011: My Reports and Tracking
**Description:** Citizen sees personal report history with status, points earned, and pending-sync state.

**User story:** As a Citizen Reporter, I want one screen showing all my reports and their statuses so that I can follow up without searching.

**Acceptance criteria:**
- [ ] List sorted newest-first; each row shows ticket ID, category icon, status chip, sync state
- [ ] Tap row → FR-006 detail timeline
- [ ] Empty state with illustration + "Report your first issue" CTA
- [ ] Pending-sync items visibly badged with hourglass icon

**Priority:** P1
**Dependencies:** FR-003

### FR-012: On-Device Image Classification (Stretch)
**Description:** TensorFlow Lite model auto-suggests category from report photo (pothole vs garbage vs streetlight), user confirms or overrides.

**User story:** As a Citizen Reporter, I want the app to recognize the issue from my photo so that I only confirm, not hunt through menus.

**Acceptance criteria:**
- [ ] TFLite model runs fully on-device (< 500ms inference on mid-range Android)
- [ ] Suggestion shown with confidence %; one-tap confirm, manual override always available
- [ ] Works offline; model packaged in assets, app size increase < 15MB
- [ ] Falls back silently to manual picker if model fails to load

**Priority:** P2
**Dependencies:** FR-001

### FR-013: Cloud Sync via Firestore (Post-MVP)
**Description:** When online, Hive data syncs to Cloud Firestore so reports appear across citizens' devices and the officer dashboard in real time.

**User story:** As a Ward Officer, I want citizen reports to appear on my dashboard in real time so that I can act without waiting for WhatsApp messages.

**Acceptance criteria:**
- [ ] Firestore collections mirror Hive models (reports, users, wards)
- [ ] Last-write-wins conflict resolution by updated_at timestamp
- [ ] Offline queue (FR-003) is the outbox; sync drains queue in order
- [ ] Demo mode works with seeded mock data when Firebase not configured

**Priority:** P2
**Dependencies:** FR-003; requires Firebase project credentials (configurable, not blocking MVP)

**Priority split:** P0 = FR-001–006, FR-010 (7/13 ≈ 54% of features but core loop); P1 = FR-007, 008, 009, 011; P2 = FR-012, FR-013. MVP scope for 24h hackathon = P0 + FR-007/008 if time permits.

---

## 6. Non-Functional Requirements

#### Performance
- Cold start to interactive: < 3s on mid-range Android (Pixel 6a class)
- Report submission (local save): < 200ms
- Map pan/zoom: 60fps with 200 pins
- Severity computation: < 10ms per report

#### Security
- No credentials stored in app; ward officer number is public directory data
- Firestore (when enabled): security rules restrict writes to authenticated app users in production; demo uses anonymous/local mode
- Photos stored locally / Firebase Storage; no EXIF location leakage beyond captured GPS fields
- Compliance: DPDP Act (India) principles — collect only report-necessary data, no phone-number harvesting in MVP

#### Scalability
- MVP: single ward, seeded data, ≤ 10k reports
- Growth: 1 city (≈ 200 wards, ≈ 1M reports/yr) — Firestore compound indexes on (wardId, status, severityScore)
- Scaling approach: stateless app tier, Firestore auto-scales reads; map tile caching by OSM CDN

#### Availability
- Offline-first: core flows available with zero connectivity indefinitely
- Uptime target for cloud sync: 99.9% (Firestore SLA)
- Backup: Hive boxes exportable as JSON from settings (share_plus); Firestore PITR in production

---

## 7. Technical Architecture

#### System Overview
FixMyStreet is a single Flutter mobile app with two role modes (Citizen, Officer) over one shared local data layer. Hive is the source of truth on-device. A connectivity listener drains a pending-sync outbox to Cloud Firestore when online (mock/seeded adapter in hackathon demo). The map layer renders OpenStreetMap tiles via flutter_map — no paid keys. WhatsApp handoff uses url_launcher deep links. Gamification and severity scoring are pure Dart services over the local store, fully testable offline.

#### Technology Stack
- **Frontend:** Flutter 3.x, Dart 3.x (single codebase, Android + iOS)
- **State management:** Provider (ChangeNotifier services)
- **Local database:** Hive + hive_flutter (boxes: reports, profile, settings, landmarks)
- **Maps:** flutter_map 6.x + latlong2, OpenStreetMap tile server
- **Location:** geolocator (GPS), geocoding (reverse address)
- **Connectivity:** connectivity_plus
- **Sharing:** share_plus, url_launcher (WhatsApp wa.me deep link)
- **Media:** image_picker
- **Localization:** flutter_localizations, intl (EN/HI ARB)
- **Cloud (P2):** Firebase Core + Cloud Firestore
- **Dev:** flutter_lints, build_runner + hive_generator (adapters)

#### Architecture Diagram (Description)
User actions in Flutter UI call Provider services (ReportService, SeverityService, SyncService, GamificationService). ReportService writes to Hive immediately. SyncService listens to connectivity_plus; when online it pushes queued reports through a SyncAdapter (FirestoreAdapter in production, MockAdapter with seeded data for the demo) and pulls remote updates back into Hive. MapScreen reads the report box and renders flutter_map pins colored by status. OfficerDashboard reads the same box sorted by severity × age. WhatsApp handoff composes a message string and opens wa.me via url_launcher.

---

## 8. API Specifications

MVP is local-first; the sync boundary is the only API surface. Firestore-shaped payloads defined here so the P2 adapter drops in without model changes.

#### POST /reports (Firestore createReport — sync adapter)
**Purpose:** Push one queued offline report to the cloud store.

**Authentication:** Optional in demo; App Check / anonymous auth in production

**Request:**
```json
{
  "ticketId": "FMS-2841",
  "category": "pothole",
  "description": "Deep pothole near signal",
  "latitude": 28.6139,
  "longitude": 77.2090,
  "address": "Connaught Place, New Delhi",
  "photoPath": "reports/FMS-2841.jpg",
  "severityScore": 92,
  "severityLevel": "critical",
  "status": "submitted",
  "confirmations": 3,
  "wardId": "ward-12",
  "createdAt": "2026-12-09T10:30:00Z",
  "syncedAt": null
}
```
**Response (200):**
```json
{
  "ticketId": "FMS-2841",
  "serverId": "aB3xK9...",
  "syncedAt": "2026-12-09T10:30:05Z"
}
```
**Error responses:**
- 400: validation failed (missing category/photo/coords)
- 401: unauthenticated (production only)
- 503: store unavailable → keep in outbox, retry with backoff

#### PATCH /reports/{ticketId}/status (officer update)
**Purpose:** Advance status lifecycle; Resolved requires resolutionPhotoUrl.

**Authentication:** Required (Officer role, production)

**Request:**
```json
{
  "status": "inProgress",
  "resolutionPhotoUrl": null,
  "officerNote": "Crew dispatched"
}
```
**Response (200):**
```json
{
  "ticketId": "FMS-2841",
  "status": "inProgress",
  "updatedAt": "2026-12-09T11:00:00Z"
}
```
**Error responses:**
- 400: invalid transition or Resolved without photo
- 403: citizen role attempting officer transition
- 404: unknown ticketId

#### GET /wards/{wardId}/stats
**Purpose:** Officer dashboard aggregates.

**Authentication:** Required (Officer role, production)

**Response (200):**
```json
{
  "wardId": "ward-12",
  "totalReceived": 148,
  "resolvedPct": 62.5,
  "avgResolutionHours": 31.2,
  "criticalOpen": 4,
  "slaBreaches": 2
}
```

---

## 9. UI/UX Requirements

#### Home (Citizen)
**Purpose:** One-glance status: pending sync count, nearby issues, quick Report CTA.
**Key elements:** Greeting + language toggle, Pending Sync chip (count), big Report Issue button (48dp+), recent reports list, leaderboard teaser.
**User flow:** 1. Opens app → sees sync chip + recent issues. 2. Taps Report → FR-001 flow. 3. Returns → report appears with status chip.
**States:** Empty — illustration + CTA; Loading — shimmer skeleton; Error — snackbar with Retry.

#### Report Issue
**Purpose:** Capture photo, location, category in < 60s.
**Key elements:** Photo picker card, GPS/address card (auto-filled, editable), icon category grid, description field, severity preview chip, Submit button.
**User flow:** 1. Photo → 2. GPS spins then fills → 3. Category tap → 4. Submit → success sheet with ticket ID + WhatsApp button.
**States:** GPS denied — manual pin-drop map; No photo — inline error; Offline — "Saved on phone, will sync" banner.

#### Map (Issue Heatmap)
**Purpose:** Discover nearby hazards and their statuses.
**Key elements:** flutter_map full-screen, status-colored clustered pins, center-on-me button, filter chips (All / Mine / Critical), pin detail bottom sheet.
**User flow:** 1. Map loads at user location. 2. Pin tap → detail sheet. 3. Upvote/WhatsApp actions in sheet.
**States:** Location off — city-center default with banner; No issues — empty overlay message.

#### Issue Detail
**Purpose:** Full ticket view: before photo, timeline, confirmations, WhatsApp re-share.
**Key elements:** Photo hero, ticket ID + severity badge, status timeline (5 stages with timestamps), address + maps link, Confirm button, Share to WhatsApp button.
**States:** Resolved — green banner + after-photo; Pending sync — grey banner.

#### Officer Dashboard
**Purpose:** Triage queue + SLA + ward stats.
**Key elements:** Stats row (received/resolved%/avg time/breaches), priority queue list (severity-sorted), SLA red badges, per-row Assign/Advance/Resolve actions, resolution photo picker on Resolve.
**User flow:** 1. Queue sorted. 2. Tap row → detail. 3. Assign → In Progress → Resolve with photo → citizen timeline updates.
**States:** Empty ward — "All clear" state; SLA breach — red row + pulsing badge.

#### Profile & Badges
**Purpose:** Points, badges, leaderboard, language + role switch.
**Key elements:** Points total, badge grid (earned/locked), ward leaderboard list, EN/HI toggle, Citizen/Officer mode switch, Pending Sync entry.
**States:** New user — zero points, first-badge hint.

---

## 10. Data Models

#### CivicReport
| Field | Type | Required | Description |
|-------|------|----------|-------------|
| ticketId | String | Yes | `FMS-XXXX`, unique |
| category | enum | Yes | pothole/garbage/streetlight/waterLeakage/damagedRoad/publicToilet/strayAnimal/other |
| description | String | No | Free text, max 280 chars |
| latitude | double | Yes | GPS captured at submit |
| longitude | double | Yes | GPS captured at submit |
| address | String | Yes | Reverse-geocoded or manual |
| photoPath | String | Yes | Local path / storage URL |
| resolutionPhotoPath | String | No | Required before Resolved |
| severityScore | int | Yes | 0–100 computed (FR-002) |
| severityLevel | enum | Yes | critical/high/medium/low |
| status | enum | Yes | submitted/verified/assigned/inProgress/resolved |
| confirmations | int | Yes | Duplicate-confirm count |
| wardId | String | Yes | Ward key for officer queue |
| has landmark | bool | No | Near school/hospital/market/signal |
| createdAt | DateTime | Yes | Device time at capture |
| updatedAt | DateTime | Yes | Last status change |
| syncedAt | DateTime | No | Null = pending sync |

**Indexes:** (wardId, status), (severityScore) desc, (latitude, longitude) for 50m duplicate query.

#### UserProfile
| Field | Type | Required | Description |
|-------|------|----------|-------------|
| id | String | Yes | Local UUID |
| name | String | No | Display name |
| points | int | Yes | Gamification balance |
| badges | List<String> | Yes | Earned badge keys |
| language | enum | Yes | en/hi |
| role | enum | Yes | citizen/officer |
| wardId | String | Yes | Home ward |

#### Landmark (seeded)
| Field | Type | Required | Description |
|-------|------|----------|-------------|
| name | String | Yes | e.g. "City Hospital" |
| latitude/longitude | double | Yes | For +15 severity bonus within 200m |
| type | enum | Yes | school/hospital/market/signal |

**Relationships:** Many CivicReports → one Ward (by wardId); one UserProfile earns many badges; CivicReport confirmations increment severity.

---

## 11. Integration Points

#### OpenStreetMap Tile Server
**Purpose:** Base map rendering without API key/cost.
**Integration type:** REST tile endpoint via flutter_map TileLayer.
**Authentication:** None (respect tile usage policy; cache enabled).
**Fallback:** Grey placeholder grid + pin list still usable offline from cached tiles.

#### WhatsApp (wa.me deep link)
**Purpose:** Deliver ticket to ward officer on the channel officers actually monitor.
**Integration type:** URL scheme via url_launcher; share_plus fallback.
**Data exchanged:** Outbound only — formatted text + maps link.
**Fallback:** Copy-to-clipboard + share sheet if WhatsApp absent.

#### Device GPS + Geocoder
**Purpose:** Coordinates and human-readable address.
**Integration type:** Platform plugins (geolocator, geocoding).
**Fallback:** Manual pin-drop + manual address entry.

#### Cloud Firestore (P2)
**Purpose:** Cross-device sync and real officer dashboard.
**Integration type:** SDK streams (snapshots) mirroring Hive models.
**Authentication:** Anonymous auth demo / verified roles production.
**Rate limits:** Spark quotas sufficient for MVP; monitor reads.
**Fallback:** MockAdapter seeded data — demo never blocks on Firebase config.

---

## 12. Edge Cases & Error Handling

#### Edge Cases
| Scenario | Expected Behavior |
|----------|-------------------|
| GPS permission denied | Manual pin-drop on map; banner explains; report still submittable |
| No network at submit | Save to Hive outbox; Pending Sync chip +1; success sheet says "Will sync automatically" |
| Duplicate within 50m | Confirm-existing dialog (FR-009); severity recomputed |
| Photo missing | Submit disabled; inline error on photo card |
| Officer resolves without photo | Transition rejected with message "Resolution photo required" |
| App killed mid-report | Draft photo/coords restored on relaunch (Hive draft box) |
| Clock skew offline | createdAt uses device time; server reconciles on sync, flagged if > 5min drift |
| 200+ pins on map | Clustering on; list view alternative in detail sheet |
| Hindi locale missing string | Fallback to English string + debug assert in dev |

#### Error Handling Strategy
- **User-facing errors:** Snackbar/banner with plain-language reason + recovery action (Retry / Open Settings / Copy ticket)
- **System errors:** Log to console in demo; Crashlytics hook in production
- **Retry logic:** Sync retries max 5× with exponential backoff (2s→32s), then waits for next reconnect
- **Graceful degradation:** Map tiles fail → list mode; WhatsApp missing → share sheet; GPS fail → manual pin; Firestore absent → MockAdapter

---

## 13. Testing Requirements

#### Unit Tests
- SeverityService — base weights, landmark bonus cap, duplicate bonus cap, level thresholds
- TicketId generator — uniqueness across 10k generations
- Sync queue — enqueue/drain order, retry cap, backoff sequence
- Gamification rules — points awards, badge thresholds
- Status state machine — valid/invalid transitions, Resolved-requires-photo guard

#### Integration Tests
- Offline submit → Hive persisted → airplane-mode relaunch → sync drains on reconnect (mock adapter)
- Duplicate detection — report within 50m surfaces confirm dialog
- WhatsApp intent — wa.me URL contains ticket ID + encoded coords

#### E2E Tests
- Golden demo path: Report (photo+GPS+category) → offline save → online sync → map pin → officer In Progress → Resolve with photo → citizen +20 pts + badge
- Language switch EN→HI→EN persists and re-renders report flow

#### Performance Tests
- Cold start < 3s; submit save < 200ms; map with 200 pins ≥ 55fps on Pixel 6a emulator profile

---

## 14. Implementation Notes for AI

#### Build Order
1. `pubspec.yaml` deps + Hive init in `main.dart` (boxes: reports, profile, settings); seed data service (demo ward, landmarks, 12 sample reports, leaderboard users)
2. Data models (`lib/models/civic_report.dart`, `user_profile.dart`) with Hive TypeAdapters via build_runner
3. Services: `SeverityService`, `TicketService`, `GamificationService`, `SyncService` (MockSyncAdapter now, FirestoreAdapter stub) — pure Dart, unit-tested first
4. Providers: `ReportProvider`, `ProfileProvider`, `SettingsProvider` (locale + role)
5. Citizen screens: Home → ReportIssue → IssueDetail → MyReports; then MapScreen (flutter_map)
6. OfficerDashboard (queue, SLA sort, status advance + resolution photo)
7. WhatsApp composer (`WatsAppService`): wa.me URL build + share fallback
8. Gamification UI: Profile/Badges/Leaderboard; EN/HI ARB wiring; polish + demo seed reset button

#### File Structure Suggestion
```
lib/
  main.dart
  app.dart
  models/
    civic_report.dart        (HiveType 0)
    user_profile.dart        (HiveType 1)
    enums.dart               (Category, Status, SeverityLevel)
  services/
    severity_service.dart
    sync_service.dart        (outbox drain + connectivity listener)
    gamification_service.dart
    whatsapp_service.dart
    seed_service.dart        (demo ward, landmarks, samples)
  providers/
    report_provider.dart
    profile_provider.dart
    settings_provider.dart
  screens/
    home_screen.dart
    report_screen.dart
    map_screen.dart
    issue_detail_screen.dart
    officer_dashboard_screen.dart
    profile_screen.dart
    pending_sync_screen.dart
  widgets/
    severity_chip.dart
    status_timeline.dart
    category_picker.dart
    pin_marker.dart
  l10n/
    app_en.arb
    app_hi.arb
assets/
  badges/
test/
  severity_service_test.dart
  sync_service_test.dart
  gamification_test.dart
```

#### Critical Implementation Details
- Hive is source of truth; UI reads only from providers backed by Hive — never network directly.
- All dates stored UTC ISO-8601 in models, formatted to user locale on display; `syncedAt == null` means pending.
- Severity recompute is idempotent pure function: `score(category, landmarkNear, confirmations, hasPhoto)` — call on create and on each confirmation.
- Status transitions guarded by a single `canTransition(from, to, hasResolutionPhoto)` function; UI and service both consult it.
- Map pins colored by status enum via switch; clustering via flutter_map's built-in MarkerCluster equivalent or manual grid bucketing (keep deps minimal for hackathon).
- Seed reset: Settings → "Reset demo data" clears boxes and reseeds — judges can replay the demo.
- Officer WhatsApp number and demo ward live in `seed_service.dart` constants, trivially changed per-city.

#### Code Style Preferences
- Dart 3 null-safe; `flutter_lints` clean; camelCase identifiers, snake_case files
- One screen = one file; services contain zero Flutter widget imports (pure Dart where possible)
- No hardcoded user-facing strings — ARB keys only; constants in `lib/core/constants.dart`

#### Libraries to Use
- `provider` for state — minimal boilerplate, intimidation-free for teammates
- `hive` + `hive_flutter` for offline DB — fast, no native setup, perfect outbox semantics
- `flutter_map` + `latlong2` for OSM maps — zero API key, hackathon-proof
- `connectivity_plus` for sync trigger; `geolocator`/`geocoding` for location; `image_picker` for evidence photos
- `share_plus` + `url_launcher` for WhatsApp/share handoff

#### Libraries to Avoid
- Google Maps Flutter plugin — requires API key + billing setup; kills demo day
- Firebase as MVP dependency — keep P2 behind adapter interface so demo runs with zero config

#### Common Pitfalls
- Forgetting `Hive.initFlutter()` before `openBox` — crash on first launch
- flutter_map v6 API: use `TileLayer(urlTemplate: ...)` and `MarkerLayer(markers: ...)`; v5 tutorials mislead
- Geolocator on web/emulator: request permission + handle denied gracefully; test GPS path on real device for demo
- WhatsApp number format: wa.me requires country code, digits only (e.g. `91...`), URL-encode the text param
- Image_picker returning null on cancel — guard every call site

#### Testing Approach
- Write unit tests first for SeverityService, SyncService queue, GamificationService, status guard
- Widget-test Report flow happy path + offline banner; skip pixel-perfect golden tests under time pressure
- Manual demo rehearsal checklist: airplane-mode submit, sync drain, map pin, officer resolve, badge unlock

---

## 15. Assumptions & Open Questions

**Assumptions (MVP):** Single demo ward seeded; officer auth replaced by role toggle; landmark list hand-seeded (5–10 per ward); Firestore behind adapter, mock in demo; WhatsApp number is a demo handset; English + Hindi only.

**Open questions for production:** Verified officer onboarding with municipal directory; photo moderation/defamation safeguards; multi-ward routing when GPS sits on ward boundary; PII retention policy under DPDP Act; TFLite model accuracy budget (FR-012).

**Business model (context):** Citizens free; municipalities pay per-ward SaaS for dashboard/SLA/analytics; NGOs/CSR fund citizen side in adopted wards.
