# FixMyCity API and Data Model

## Data Models

### IssueReport

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| ticketId | String | Yes | Unique ticket ID (FMS-XXXX) |
| category | IssueCategory | Yes | Issue category enum |
| location | Location | Yes | GPS coordinates + address |
| description | String | No | User description |
| status | ReportStatus | Yes | Current status |
| severityLevel | SeverityLevel | Yes | Critical/High/Medium/Low |
| severityScore | int | Yes | 0-100 computed score |
| confirmations | int | Yes | Duplicate confirmations |
| photoPath | String? | Yes | Local file path |
| resolutionPhotoPath | String? | No | Officer proof photo |
| ward | Ward? | Yes | Associated ward |
| createdAt | DateTime | Yes | Report timestamp |
| updatedAt | DateTime? | No | Last status change |
| syncedAt | DateTime? | No | Cloud sync timestamp |

### UserProfile

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| id | String | Yes | User identifier |
| name | String | No | Display name |
| points | int | Yes | Gamification points |
| badges | List<String> | Yes | Earned badge IDs |
| language | String | Yes | en or ne |
| ward | Ward? | Yes | Home ward |
| isDarkMode | bool | No | UI preference |

### Ward

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| wardNumber | int | Yes | 1-33 (Kathmandu) |
| name | String | Yes | Ward name |
| province | String | Yes | Province name |
| district | String | Yes | District name |
| municipality | String | Yes | Municipality name |
| municipalityType | MunicipalityType | Yes | enum value |
| typicalIssues | List<String> | No | Common issue types |

## Enums

### IssueCategory

```
roadFootpath, waste, drainage, water, electricity, safetyParks, other
```

### ReportStatus

```
submitted, verified, assigned, inProgress, resolved
```

### SeverityLevel

```
critical (>=80), high (60-79), medium (40-59), low (<40)
```

### MunicipalityType

```
metropolitan, subMetropolitan, municipality, ruralMunicipality
```

## Severity Scoring

```
score = category.baseScore + landmarkBonus + confirmationBonus

baseScore:
- roadFootpath: 80
- water: 75
- drainage: 70
- electricity: 65
- waste: 60
- safetyParks: 55
- other: 40

landmarkBonus: +15 if near school/hospital/market/signal
confirmationBonus: +5 per confirmation (max +20)
```

## Local Storage Keys

| Key | Value |
|-----|-------|
| reports_v1 | JSON array of IssueReport |
| profile_v1 | JSON UserProfile |
| language_v1 | String (en/ne) |
| draft_report_v1 | JSON draft report |
| ward_v1 | JSON Ward |

## Sync Status

- `syncedAt == null` → Pending sync
- `syncedAt != null` → Synced to cloud
- Failed sync → Retries with exponential backoff
