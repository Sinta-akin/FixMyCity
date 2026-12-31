# ROLE
You are a senior Flutter engineer, security engineer and technical writer. Build a production-ready Android app called "FixMyStreet Nepal" (working title; ask me once for the final name).
Do not stop at a demo. Do not leave TODOs, placeholder screens or fake data in release builds.

# PRODUCT
A civic issue reporting app for Nepali citizens. Citizens photograph a problem (pothole, garbage, streetlight, water leak, damaged road, public toilet, stray animal, other), the app attaches GPS location, and the report goes to the correct ward/municipality officer. Citizens track status, confirm other reports, and earn points. Officers triage a priority queue, assign crews, upload resolution proof, and mark issues resolved.

# SOURCE OF TRUTH FOR UI
The 11 HTML files in `docs/design/` are the layout, content hierarchy, colour-token and flow reference. Read ALL of them before writing code.
Reproduce: colour tokens, spacing scale, radii, card structure, status/severity chips, bottom navigation (5 tabs citizen, 4 tabs officer), the 3-step report flow, offline queue banner, 5-step resolution timeline, before/after proof, tabs, leaderboard, badges.
Extract the Tailwind config into a Dart `ThemeExtension` design-token file. Never hardcode colours or sizes in widgets.

# UI DIRECTION: "APPLE-LIKE" ON ANDROID
- Cupertino-style visual language: large collapsing titles, grouped inset lists, translucent blurred nav/tab bars, continuous-corner (squircle) cards, spring physics, subtle haptics, bottom sheets with grabber, swipe-back feel.
- Use `flutter_adaptive` patterns or custom widgets. Do NOT use a pure Material look.
- Keep Android behaviour: system back button and predictive back gesture, edge-to-edge, Android 12+ splash, runtime permission flows, TalkBack.
- Font: Inter (Latin) + Noto Sans Devanagari (Nepali). Do NOT use SF Pro (licence). Bundle fonts locally, no runtime download.
- Replace Material Symbols web font with a bundled icon set (e.g. `cupertino_icons` plus SVG icons). No network font/icon loading.
- Support light and dark mode, font scaling up to 200%, minimum 48dp touch targets, WCAG AA contrast.

# NEPAL LOCALISATION (replace all Delhi/Hindi content)
- Languages: Nepali (default) and English. Use `flutter_localizations` + ARB files. No hardcoded strings. Replace the "EN | हिंदी" toggle with "EN | नेपाली".
- Show Nepali numerals option and Bikram Sambat date option in settings (keep Gregorian as stored format; store UTC).
- Phone format +977. Currency NPR if ever shown.
- Admin hierarchy: Province > District > Municipality/Rural municipality > Ward. Make this data-driven from a versioned JSON/Firestore collection. Do not hardcode wards. Seed only a small Kathmandu sample for dev.
- Dev/mock data uses Kathmandu places (Thamel, New Road, Ratna Park). Remove all "Connaught Place", "NDMC", "Rahul Sharma" content from release builds.
- Handle poor connectivity as the normal case: offline-first, image compression before upload, resumable queue.

# ARCHITECTURE
- Flutter stable (latest), Dart null-safe, `flutter analyze` with `very_good_analysis` or equivalent, zero warnings.
- Feature-first clean architecture: `core/`, `features/<name>/{data,domain,presentation}`.
- State: Riverpod (code-gen). Routing: go_router with role-based guards. DI via Riverpod. Immutable models with `freezed` + `json_serializable`.
- Backend: Firebase (Auth, Firestore, Storage, FCM, Crashlytics, App Check with Play Integrity, Remote Config). Cloud Functions (TypeScript) for: points/badges, severity rules, notifications, role assignment, rate limiting, account deletion.
- Local DB: Drift (SQLite) for offline report queue and cache. Sync engine with retry, exponential backoff, idempotency keys, conflict handling.
- Maps: `flutter_map` with a tile provider whose terms allow production use (do NOT hammer tile.openstreetmap.org; configure a provider key via env/remote config). Cache tiles for offline.
- Environments: dev / staging / prod flavors with separate Firebase projects. Secrets via `--dart-define-from-file`, never committed.

# FUNCTIONAL REQUIREMENTS
Citizen: onboarding + language pick, sign in (Google + email link; phone OTP behind a feature flag), home, map with filters (All/Mine/Critical/Resolved), 3-step report (camera/gallery, GPS with manual correction, category + description + voice note), submit, success with ticket ID, issue detail with timeline and "I confirm too" (one confirmation per user per issue, server-enforced), my reports (Active/Resolved/Pending sync), profile, badges, leaderboard, notifications, settings, privacy and data export/delete account.
Officer (role from server claim ONLY): dashboard stats, priority queue, SLA breach flag, issue detail, assign crew, mark in progress, upload resolution photo, mark resolved (blocked until photo exists, enforced server-side too).
Add missing states: loading skeletons, empty, error, offline, permission denied, GPS unavailable, upload failed, session expired.

# HONESTY RULES (do not fake features)
- "Severity" is a deterministic rules engine (category weight + confirmations + waiting time + location sensitivity). Label it "Estimated priority". Do not call it AI unless a real model is integrated and documented.
- Remove "Reset Demo Data" and the client-side "Switch to Officer Mode" toggle. Officers log in as officers. Users with both roles get a server-validated role switcher.
- "Call Ward Officer" and "WhatsApp share" use real intents and real data, or are hidden.
- Points, badges, confirmations, status and role are written only by Cloud Functions. Clients cannot write them.

# SECURITY (OWASP MASVS L1 minimum, aim for L2 on auth/storage/network)
- Firestore and Storage security rules: deny by default, per-role, per-field validation, size and content-type limits. Write rules unit tests with the emulator. Tests must prove a citizen cannot read officer-only data, edit status/points, or confirm twice.
- App Check (Play Integrity) enforced on Firestore, Storage, Functions.
- `flutter_secure_storage` for tokens. No secrets, API keys with write power, or keystore files in the repo. Add `.gitignore` and a secret scan (gitleaks) in CI.
- Network: HTTPS only, `network_security_config` blocking cleartext, certificate pinning only if it can be rotated safely (explain trade-off in docs).
- Release hardening: R8/ProGuard minify, `--obfuscate --split-debug-info`, `android:allowBackup="false"` or scoped rules, `debuggable=false`, exported components audited, FLAG_SECURE on sensitive screens (optional setting).
- Input validation on client AND server. Sanitise text. Limit image size/count. Strip EXIF device metadata, keep only the GPS the user confirmed. Server-side rate limits per user/device/day. Basic abuse reporting and moderation queue.
- Privacy: collect the minimum. Location only when reporting (while-in-use). Camera permission with rationale screen. Privacy policy and in-app consent. Account deletion in-app and via web URL (Google Play requirement). Data retention rules documented.
- Dependency hygiene: pin versions, run `flutter pub outdated`, `dart pub audit` (or equivalent), `osv-scanner`. Record results.
- Optional root/emulator signal: log only, never hard-block.
- Write `docs/security/threat-model.md` (STRIDE) and `docs/security/masvs-checklist.md` with pass/fail and evidence per item.

# QUALITY GATES (must all pass before you say "done")
- `flutter analyze` clean. `dart format` clean.
- Unit tests for domain and sync logic; widget tests for each screen; golden tests for key screens in en + ne, light + dark; integration tests for: report offline then sync, confirm once, officer resolve flow. Coverage target >= 70% on domain/data.
- Rules tests pass in Firebase emulator.
- Accessibility pass: TalkBack labels, focus order, 200% font, contrast.
- Performance: cold start target < 2.5 s on a low-end device profile, no jank in lists (profile mode), images cached and downsampled, app size reported.
- Release: signed AAB, versionCode/versionName scheme, `applicationId` set, targetSdk at Google Play's current requirement (verify the current requirement; do not assume), 64-bit, adaptive icon, Android 12+ splash.
- CI (GitHub Actions): analyze, test, rules tests, secret scan, build AAB on tag.
- Crashlytics + non-PII analytics with opt-out. Error boundaries; never show stack traces to users.

# BRANDING
Logo and splash assets are in `assets/branding/`. Use `flutter_launcher_icons` (adaptive icon, monochrome themed icon) and `flutter_native_splash` (incl. Android 12 splash and dark variant). If an asset is missing, wrong size or low resolution, STOP and tell me exactly what is needed. Do not generate a substitute logo.

# DOCUMENTATION (final phase)
Create under `docs/`:
1. `README.md`, `ARCHITECTURE.md`, `SETUP.md` (env, flavors, Firebase, signing), `API-and-DATA-MODEL.md`, `SECURITY.md`, `RELEASE-CHECKLIST.md` (Play Console: data safety form answers, content rating, privacy policy URL, store listing text in en + ne), `RUNBOOK.md` (incident response, rollback, key rotation).
2. `user-guide/en/USER-GUIDE.md` for citizens and `user-guide/en/OFFICER-GUIDE.md` for officers, and Nepali translations in `user-guide/ne/`.
3. Writing standard for the English user guide and procedures: ASD-STE100 (use the latest issue you know; state which). Rules to follow:
    - One instruction per sentence, imperative active voice. Max 20 words for procedures, 25 for descriptions. Max 6 sentences per paragraph.
    - Use only approved words with their approved meaning and part of speech. Use Technical Names (UI labels, screen names) in bold exactly as shown in the app. Do not use unapproved synonyms.
    - Use simple tenses (simple present, simple past, future). No passive in procedures. No phrasal ambiguity, no idioms, no abbreviations unless defined.
    - Start Warnings/Cautions with the hazard. Put the action before the explanation. Numbered steps for procedures.
    - Use "must" for obligations, "can" for ability. Keep articles (a, an, the). One topic per paragraph.
4. Compliance claim: do NOT claim "STE certified". Target >= 80% sentence-level compliance. Build `tools/ste_check.py`, a script that measures what is measurable (sentence length, passive voice, sentence count per paragraph, banned words from a list you derive, undefined abbreviations). Run it. Put the real numbers in `docs/user-guide/STE-REPORT.md` with a list of sentences that fail and what you could not check automatically. Do not invent a percentage.
5. Screenshots: generate from golden/integration tests, with alt text.

# WORKING RULES
- Work in phases. After each phase: run all gates, commit with a conventional commit message, and print a short status (done / failed / risks). Wait for my "continue" only if a gate fails or an assumption needs my decision.
- Never claim something works without running it. Show command output summaries for analyze/test/build.
- If a requirement conflicts or is unsafe, say so and propose the fix. Do not silently skip it.
- Prefer boring, maintained packages. Justify each dependency in `docs/DEPENDENCIES.md` (name, version, licence, why).
- Keep context small: reference files by path instead of pasting them back.
- Ask me at most one batched question list, only at Phase 0.