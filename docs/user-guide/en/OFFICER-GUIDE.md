# FixMyCity — Officer Guide

## Access

The server grants the officer role.
Sign in with the officer account that an administrator provisioned.
The app shows the **Ward Console** only for an officer account.
The app hides the officer functions for a citizen account.

## Dashboard

Open the **Ward Console** to see the queue.
The dashboard shows these values:

- **Total Received** shows all reports for your wards.
- **Resolved** percentage shows completed reports divided by all reports.
- **Avg. Fix Time** shows the mean resolution time in hours.

Service Level Agreement (SLA) defines the maximum fix time per priority.
The dashboard shows **SLA BREACH** for reports past the target.
The dashboard shows **SLA at risk** for reports near the target:

| Priority | Maximum fix time |
|----------|------------------|
| Critical | 24 hours |
| High | 72 hours |
| Medium | 7 days |
| Low | 14 days |

## Triage a Report

1. Open **Priority Queue**.
2. Tap a report card.
3. Confirm the category and the Global Positioning System (GPS) location.
4. Tap **Assign to Crew**.

**Estimated priority** uses category, confirmations, and waiting time.
The priority value is an estimate. Confirm the report before action.

## Assign a Crew

1. Open the issue detail screen.
2. Tap **Assign to Crew**.
3. Enter the crew name.
4. Tap **Save**.

The report status changes to **Assigned**.

## Mark Work In Progress

1. Open the issue detail screen.
2. Tap **Mark In Progress**.

The report status changes to **In Progress**.

## Upload Resolution Proof

### Warning

You cannot resolve an issue without a resolution photo.

1. Open the issue detail screen.
2. Tap **Upload Resolution Photo**.
3. Take a photo of the fixed problem.
4. Tap **Save**.

The app stores the photo as the **After** image.
Citizens see the **Before & After Resolution Proof** section.

## Mark Resolved

1. Upload the resolution photo.
2. Tap **Mark Resolved**.
3. Read the confirmation message.

The server rejects a resolve request without a photo.
The citizen sees the status **Resolved** in the timeline.

## Contact Tools

### Warning

Mobile charges can apply for calls.

1. Open the issue detail screen.
2. Tap **Call Ward Office** to open the dialer.
3. Tap **Share on WhatsApp** only if the ward number exists.

The app hides WhatsApp actions if the ward number does not exist.

## Troubleshooting

### Session Expired

1. Sign in again with the officer account.
2. Open the **Ward Console** again.

### No New Reports

1. Check the ward filter.
2. Confirm that citizens in your wards submitted reports.
3. Refresh the **Priority Queue**.

## Privacy

Citizen photos contain no device metadata after processing.
The app uploads only the GPS location that the citizen confirmed.
Do not request private information from citizens in call notes.
