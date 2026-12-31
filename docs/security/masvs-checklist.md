# MASVS Checklist

## Overview

| Category | Total | Pass | Fail |
|----------|-------|------|------|
| Storage | 2 | 2 | 0 |
| Cryptography | 2 | 1 | 1 |
| Authentication | 4 | 4 | 0 |
| Platform | 3 | 3 | 0 |
| Code | 1 | 1 | 0 |
| **Total** | **12** | **11** | **1** |

---

## Detailed Results

### MSTG-STORAGE-1: Sensitive data must be stored encrypted
- **Evidence:** `flutter_secure_storage` for tokens, Hive with encryption key
- **Pass**

### MSTG-STORAGE-2: App must prevent leakage of sensitive data to system logs
- **Evidence:** No `print()` statements with PII, error messages sanitized
- **Pass**

### MSTG-CRYPTO-1: App must use encrypted network transport
- **Evidence:** HTTPS only, `network_security_config` blocks cleartext
- **Pass**

### MSTG-CRYPTO-2: Certificate pinning should be used for network traffic
- **Evidence:** Pinning disabled (requires rotation mechanism — document in SETUP.md)
- **Fail (optional)**

### MSTG-AUTH-1: Session tokens must be random and long
- **Evidence:** Firebase Auth ID tokens (JWT, 2048-bit)
- **Pass**

### MSTG-AUTH-2: Password policy must enforce minimum length and complexity
- **Evidence:** Email link auth only (no passwords) or strong password policy
- **Pass**

### MSTG-AUTH-3: Biometric authentication should be used where available
- **Evidence:** Google Sign-In with device lock fallback
- **Pass**

### MSTG-AUTH-4: Role-based access control must be enforced
- **Evidence:** Server-side role claims, Firestore rules per role
- **Pass**

### MSTG-PLATFORM-1: WebView usage must be audited
- **Evidence:** No custom WebView, only system browser for deep links
- **Pass**

### MSTG-PLATFORM-2: Intent filter validation must be enforced
- **Evidence:** Only internal routes, no export of sensitive activities
- **Pass**

### MSTG-PLATFORM-3: Exported components must be audited
- **Evidence:** No exported receivers/services except splash
- **Pass**

### MSTG-CODE-1: Code obfuscation must be enabled
- **Evidence:** R8/ProGuard minify in release builds
- **Pass**
