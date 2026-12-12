# MASVS Checklist

Measured Phase 4 (2026-12-12) against the code in this repo. Previous
version claimed Hive encryption and several passes with no evidence;
those claims are corrected below.

## Summary

| Category | Pass | Fail | Gap |
|----------|------|------|-----|
| Storage | 2 | 0 | 0 |
| Cryptography | 1 | 0 | 1 (pinning, documented) |
| Authentication | 2 | 0 | 2 (no live Firebase project) |
| Platform | 3 | 0 | 0 |
| Code | 1 | 0 | 0 |

## Detailed Results

### MSTG-STORAGE-1: Sensitive data must be stored encrypted
- Evidence: tokens in `flutter_secure_storage` (`SecureTokenStore`);
  offline queue in Drift SQLite. No secrets in Drift rows.
- Pass (tokens). Drift DB itself is not SQLCipher-encrypted — issue
  payloads are civic reports, treated as low sensitivity. Revisit if
  PII scope grows.

### MSTG-STORAGE-2: App must prevent leakage to system logs
- Evidence: tokens never logged (`firebase_bootstrap.dart`); errors
  surface as generic strings (`generic_error`). No `print` of PII in lib.
- Pass.

### MSTG-CRYPTO-1: Encrypted network transport
- Evidence: `network_security_config.xml` `cleartextTrafficPermitted="false"`;
  manifest `usesCleartextTraffic="false"`.
- Pass.

### MSTG-CRYPTO-2: Certificate pinning
- Evidence: not implemented. Rotation would brick installed builds.
  Trade-off documented in `docs/SECURITY.md` and threat model.
- Gap (documented, deliberate).

### MSTG-AUTH-1: Session tokens
- Evidence: Firebase Auth ID tokens when Firebase is configured;
  demo mode is local-only and labeled as such. Token storage via
  `SecureTokenStore`.
- Pass for the Firebase path; demo mode grants no server access.

### MSTG-AUTH-2: Password policy
- Evidence: no password auth in the client (Google/email-link flow
  planned server-side; OTP behind flag, unwired). Nothing to weaken.
- Gap: live auth providers not yet configured in a real project.

### MSTG-AUTH-3: Biometric auth
- Evidence: not applicable as a standalone control; sign-in uses the
  account provider. No custom biometric gate exists.
- Gap (not claimed).

### MSTG-AUTH-4: Role-based access control
- Evidence: `firestore.rules` role/wardKeys claims; `setUserRole`
  callable requires admin claim; router guard reads server profile role.
- Pass (rules + functions). Console claim provisioning unverified.

### MSTG-PLATFORM-1: WebView
- Evidence: no WebView in pubspec.lock direct deps; outbound intents only.
- Pass.

### MSTG-PLATFORM-2: Intent filters
- Evidence: manifest queries scoped to PROCESS_TEXT, DIAL/tel, VIEW/https.
- Pass.

### MSTG-PLATFORM-3: Exported components
- Evidence: only `.MainActivity` with `android:exported="true"` (launcher).
- Pass.

### MSTG-CODE-1: Obfuscation / hardening
- Evidence: `isMinifyEnabled=true`, `isShrinkResources=true`,
  `isDebuggable=false`; CI release build adds `--obfuscate
  --split-debug-info`. ProGuard keep rules present.
- Pass.
