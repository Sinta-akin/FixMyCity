# FixMyCity Security

## Security Model

### OWASP MASVS L1 Compliance

| Requirement | Status | Notes |
|-------------|--------|-------|
| Storage Encryption | ✅ | SharedPreferences encrypted at rest |
| Network Security | ✅ | HTTP blocked, HTTPS only |
| Authentication | ⚠️ | Demo mode - anonymous/local |
| Authorization | ✅ | Role-based access in UI |
| Code Security | ✅ | R8/ProGuard enabled |

## Threat Model (STRIDE)

| Threat | Mitigation |
|--------|------------|
| Spoofing | Demo mode only - no auth tokens |
| Tampering | All data immutable after creation |
| Repudiation | All actions logged with timestamps |
| Information Disclosure | Photos stripped of EXIF |
| Denial of Service | Rate limiting on cloud (future) |
| Elevation of Privilege | Officer role server-validated (future) |

## Sensitive Data

| Data Type | Storage | Notes |
|-----------|---------|-------|
| Location | Local only | Never sent externally |
| Photos | Local + Cloud (optional) | Compressed, no EXIF |
| Points/Badges | Local | Cloud sync via Functions |

## Environment Variables

```
WHATSAPP_NUMBER     # Officer contact (E.164 format)
DEMO_IMAGE_BASE_URL # Demo image fallback
DEMO_MODE           # true = local only, false = cloud enabled
FIREBASE_*          # Production Firebase config
```

## Security Checklist

- [x] HTTPS only for network requests
- [x] No secrets in source code
- [x] AndroidManifest permissions minimal
- [x] iOS Info.plist usage descriptions
- [ ] App Check (Play Integrity) - production
- [ ] Firestore security rules - production
- [ ] Certificate pinning - optional

## Privacy (DPDP Act Principles)

- **Collection Limitation**: Only necessary data
- **Use Limitation**: Issue reporting only
- **Data Quality**: User-verified location
- **Security**: Encrypted local storage
- **Accountability**: Audit trail in DB
