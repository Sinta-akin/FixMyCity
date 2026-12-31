# FixMyCity Runbook

## Incident Response

### Critical: App Crashes on Launch

1. Check Firebase Crashlytics for stack trace
2. Verify Play Integrity App Check token is valid
3. Check `flutter_map` tile provider quota
4. Roll back to previous version if needed

### High: Authentication Failures

1. Check Firebase Auth configuration
2. Verify Google Sign-In credentials
3. Check email link configuration
4. Review rate limits in Cloud Functions

### Medium: Sync Queue Backlog

1. Check Firestore security rules
2. Verify device storage capacity
3. Check network connectivity logs
4. Clear local Drift queue if stale

### Low: Wrong Ward Assignment

1. Verify location permissions granted
2. Check demo ward fallback logic
3. Review ward JSON/Firestore data

---

## Rollback Procedure

1. Tag current version as `rollback-source`
2. Deploy previous version from CI/CD
3. Verify issue reporting and officer dashboard
4. Notify users via in-app message

---

## Key Rotation

### Firebase API Key Rotation

1. Generate new API key in Firebase Console
2. Update `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
3. Deploy new build
4. Validate authentication flow

### App Check Secret Rotation

1. Generate new secret in Firebase Console
2. Update Play Integrity configuration
3. Deploy updated app
4. Monitor for auth failures

---

## Maintenance Tasks

### Weekly

- Check Crashlytics for new crash patterns
- Review user feedback in Play Console
- Verify backup status

### Monthly

- Update dependencies (`flutter pub outdated`)
- Run security audit (`dart pub audit`)
- Review storage quota
