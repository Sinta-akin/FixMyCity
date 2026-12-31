# FixMyCity Runbook

## Incident Response

### App Crashes on Launch

1. Open Firebase Crashlytics and read the top fatal stack trace.
2. Check App Check (Play Integrity) enforcement in the console.
3. Check the tile provider quota. The prod build fails loud without
   `TILE_URL_TEMPLATE`; confirm the define shipped in the build.
4. Roll back to the previous Play track if crashes persist.

### Authentication Failures

1. Check Firebase Auth providers (Google / email link) per flavor project.
2. Confirm the flavor `applicationId` matches the registered Android app.
3. Review Cloud Functions logs for `setUserRole` / `confirmIssue` errors.
4. Verify App Check tokens reach Firestore (enforcement on, debug provider
   off in release).

### Sync Queue Backlog

1. Check `firestore.rules` deployments (`firebase deploy --only firestore:rules`).
2. Check Storage rules and the 5 MB limit — oversize photos dead-letter
   after 5 retries and surface in My Reports → Pending Sync.
3. Confirm device connectivity logs; the queue uses exponential backoff
   (1s→16s, max 5) with persisted `nextRetryAt`.
4. Never clear the Drift queue remotely; users retry from the app.

### Wrong Ward Assignment

1. Check the versioned ward data (`assets/data/kathmandu_wards.json` dev;
   Firestore `wards` collection in prod).
2. Verify the citizen confirmed the location; GPS alone never overrides.
3. Correct the ward data, not individual reports.

---

## Rollback

1. Halt rollout in Play Console (or promote the previous bundle).
2. Re-deploy the previous signed AAB from the tagged CI build.
3. Verify report submission, officer resolve-with-photo, confirm-once.
4. Functions: `firebase deploy --only functions` at the previous tag.
   Rules and functions are independent — roll back the failing layer only.

---

## Key Rotation

### Firebase API key

1. Create a new key in Google Cloud Console; restrict it to the
   flavor project and Android app.
2. Update CI dart-defines / flavor `google-services.json`.
3. Ship a new build. Old key stays valid until revoked — revoke after
   rollout percentage is complete.

### App Check (Play Integrity)

1. Rotate the Play Integrity key pair in the console.
2. Deploy a build with the new client config.
3. Monitor auth failure rate before enforcing in the console.

### Release signing key

Never rotate casually: Play App Signing holds the final key; the upload
key can be reset in Play Console. Back up `release.jks` and
`../android/key.properties` offline. Leaked upload key → reset via Play Console,
not a new app.

---

## Maintenance

### Weekly

- Crashlytics: top new fatals, deobfuscate with the split debug info.
- gitleaks findings in CI (blocking; triage same day).
- Play Console reviewers' notes and ratings.

### Monthly

- `flutter pub outdated` — record output in `docs/DEPENDENCIES.md`.
- Rules tests: emulator run (`npm --prefix test/rules test`).
- STE check: `python3 tools/ste_check.py` after any guide edit.
- Storage quota and tile provider usage vs plan.
