# Threat Model — FixMyCity

## STRIDE Analysis

### Spoofing

| Asset | Threat | Mitigation |
|-------|--------|------------|
| User account | Fake user identity | Firebase Auth (Google/Email) |
| Officer account | Fake officer identity | Server-side role claim validation |
| Device | Emulator/root detection bypass | Play Integrity App Check |

### Tampering

| Asset | Threat | Mitigation |
|-------|--------|------------|
| Issue report | Malicious GPS coordinates | Client + server validation |
| Status update | Unauthorized status change | Role-based Firestore rules |
| Points/badges | Client-side manipulation | Server-enforced Cloud Functions |
| Media upload | Malicious image content | Content-type + size limits |

### Repudiation

| Asset | Threat | Mitigation |
|-------|--------|------------|
| Issue submission | User denies report | Signed JWT timestamp |
| Officer action | Officer denies action | Audit log in Firestore |

### Information Disclosure

| Asset | Threat | Mitigation |
|-------|--------|------------|
| User location | GPS tracking | Only during reporting, encrypted in transit |
| User profile | PII exposure | Minimum collection, encryption at rest |
| Report photos | EXIF metadata leak | Strip device metadata, keep only GPS |

### Denial of Service

| Asset | Threat | Mitigation |
|-------|--------|------------|
| Firestore | Excessive writes | `dailyReportCount` exposes 20/day; write-path enforcement is a documented follow-up (SECURITY.md) |
| Storage | Large media uploads | Size limits, compression |
| Maps | Tile request flooding | Tile provider key, caching |

### Elevation of Privilege

| Asset | Threat | Mitigation |
|-------|--------|------------|
| Citizen → Officer | Role toggle exploit | Server-side role claim only |
| Officer → Admin | Escalation via API | No admin API exposed to clients |

---

## MASVS L1 Checklist

| ID | Requirement | Status |
|----|-------------|--------|
| MSTG-STORAGE-1 | Data storage encryption | ✅ |
| MSTG-STORAGE-2 | Sensitive data in memory | ✅ |
| MSTG-CRYPTO-1 | Network traffic encryption | ✅ |
| MSTG-CRYPTO-2 | Certificate pinning | ⚠️ Optional (see SETUP.md) |
| MSTG-AUTH-1 | Session management | ✅ |
| MSTG-AUTH-2 | Password policy | ✅ |
| MSTG-AUTH-3 | Biometric auth | ⚠️ Not implemented; no custom biometric gate (see masvs-checklist) |
| MSTG-AUTH-4 | Role-based access | ✅ |
| MSTG-PLATFORM-1 | WebView security | ✅ |
| MSTG-PLATFORM-2 | Intent filter validation | ✅ |
| MSTG-PLATFORM-3 | Exported component audit | ✅ |
| MSTG-CODE-1 | Obfuscation | ✅ |

**Status Legend:**
- ✅ Pass
- ⚠️ Optional (documented trade-off)
- ❌ Not implemented (planned P2)
