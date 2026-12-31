---
name: "FixMyStreet — Civic-Tech Mobile"
description: "Modern, friendly Material 3 civic-tech design system for Indian citizens and municipal officers, built for high legibility, large touch targets, and clear severity hierarchy."
---

## Overview

FixMyStreet is a civic issue reporting and municipal resolution platform designed for Indian citizens and ward officers. The interface feels approachable, trustworthy, and action-oriented—avoiding sterile bureaucratic templates in favor of warm, high-contrast Material 3 cards, generous touch targets for low-literacy accessibility, and unmistakable status/severity coding. Every interactive action pairs a clear Material Symbols icon with a concise text label so no control relies on icon-only guesswork.

## Colors

The palette anchors trust in **Deep Civic Green** (`#137547`) and **Header Navy** (`#0B2C4A`), balanced against a soft **Off-White Surface** (`#F6F8F7`) and crisp **White Cards** (`#FFFFFF`). **Action Orange** (`#FF6B35`) drives primary reporting CTAs, while **WhatsApp Green** (`#25D366`) supports instant officer sharing. Semantic severity tokens map directly to issue urgency: Critical (`#E53935`), High (`#FB8C00`), Medium (`#F5C400`), and Resolved/Low (`#43A047`).

- **Primary & Header:** `#137547` for active navigation, selected categories, and civic trust; `#0B2C4A` for top app bars and authoritative headers.
- **Action & Communication:** `#FF6B35` for the primary "+ Report Issue" and "Submit Report" CTAs; `#25D366` for WhatsApp sharing actions.
- **Severity & Status:** `#E53935` (Critical), `#FB8C00` (High), `#F5C400` (Medium), and `#43A047` (Resolved/Low), paired with soft tonal containers for accessible chip backgrounds.

```yaml
colors:
  primary: "#137547"
  on-primary: "#FFFFFF"
  primary-container: "#C1FFD4"
  on-primary-container: "#002110"
  header-navy: "#0B2C4A"
  on-header-navy: "#FFFFFF"
  secondary: "#456081"
  on-secondary: "#FFFFFF"
  secondary-container: "#EAF1FF"
  on-secondary-container: "#001D36"
  cta-orange: "#FF6B35"
  on-cta-orange: "#0B2C4A"
  cta-orange-container: "#FFEDE8"
  on-cta-orange-container: "#390C00"
  whatsapp: "#25D366"
  on-whatsapp: "#002109"
  whatsapp-container: "#C5FFC9"
  on-whatsapp-container: "#002109"
  background: "#F6F8F7"
  on-background: "#181D19"
  surface: "#F6F8F7"
  on-surface: "#181D19"
  surface-card: "#FFFFFF"
  on-surface-card: "#181D19"
  surface-container-low: "#F1F5EE"
  surface-container: "#EBEFE8"
  surface-container-high: "#E5E9E3"
  surface-variant: "#DAE5DA"
  on-surface-variant: "#3F4941"
  outline: "#6F7A70"
  outline-variant: "#BEC9BF"
  severity-critical: "#E53935"
  on-severity-critical: "#101010"
  severity-critical-container: "#FFDAD6"
  on-severity-critical-container: "#690006"
  severity-high: "#FB8C00"
  on-severity-high: "#2E1500"
  severity-high-container: "#FFEDE2"
  on-severity-high-container: "#4C2700"
  severity-medium: "#F5C400"
  on-severity-medium: "#241A00"
  severity-medium-container: "#FFEFCD"
  on-severity-medium-container: "#3D2F00"
  severity-low: "#43A047"
  on-severity-low: "#002204"
  severity-low-container: "#C8FFC0"
  on-severity-low-container: "#00390A"
  error: "#BB171C"
  on-error: "#FFFFFF"
  error-container: "#FFDAD6"
  on-error-container: "#690006"
```

## Typography

**Poppins** gives headings, ticket IDs, and primary CTAs a friendly, geometric civic presence, while **Inter** ensures crisp legibility for addresses, timestamps, and status descriptions on mobile screens. All numeric metrics, ticket IDs, and timers use `tabular-nums` for clean vertical alignment.

```yaml
typography:
  display-lg:
    fontFamily: "Poppins"
    fontSize: 36px
    fontWeight: 700
    lineHeight: 44px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Poppins"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 34px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Poppins"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 32px
    letterSpacing: -0.2px
  headline-md:
    fontFamily: "Poppins"
    fontSize: 20px
    fontWeight: 600
    lineHeight: 28px
    letterSpacing: 0px
  title-lg:
    fontFamily: "Poppins"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: 0px
  title-md:
    fontFamily: "Poppins"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Inter"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 16px
    letterSpacing: 0.1px
  label-lg:
    fontFamily: "Poppins"
    fontSize: 15px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Inter"
    fontSize: 13px
    fontWeight: 600
    lineHeight: 18px
    letterSpacing: 0.2px
  label-sm:
    fontFamily: "Inter"
    fontSize: 11px
    fontWeight: 600
    lineHeight: 14px
    letterSpacing: 0.3px
```

## Layout & Spacing

Mobile-first portrait layout (`390px` viewport) using a single-column CSS Grid with generous `16px` page margins and `12px` to `16px` vertical rhythm between cards. All touch targets (buttons, category tiles, bottom navigation items, list rows) maintain a minimum height of `48px` for effortless one-handed tapping.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  section: 24px
  page-margin: 16px
```

## Elevation & Depth

Cards sit on `#FFFFFF` (`surface-card`) over `#F6F8F7` (`background`) with soft ambient elevation (`shadow-sm` / `shadow-md`) and subtle `1px` `outline-variant` borders only when separating dense list items or map overlays. Sticky top headers and bottom navigation bars use crisp separation without backdrop blur.

## Shapes

Generous Material 3 rounded corners (`16px` to `24px`) create an approachable, tactile mobile feel. Cards and hero CTAs use `16px` (`lg`) or `20px` (`xl`), bottom sheets and modal cards use `24px` (`2xl`), and status chips, language toggles, and badges use `full` (`9999px`).

```yaml
rounded:
  sm: 8px
  DEFAULT: 12px
  md: 16px
  lg: 20px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Interactions feel immediate and tactile. Button presses and tab switches respond in `120ms` with subtle scale or background transitions, while bottom sheets and status banners enter smoothly over `220ms` using an ease-out decelerating curve.

```yaml
motion:
  state-change:
    duration: 120ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 220ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone of voice:** Helpful, encouraging, and clear—written in plain English with familiar Indian civic terms ("Ward 12", "Connaught Place", "Ward Officer").
- **Capitalisation:** Sentence case for body copy and descriptions; Title Case for screen titles, navigation tabs, and primary action buttons.
- **Action labels:** Always pair an icon with a descriptive verb or noun phrase ("+ Report Issue", "Send to Officer on WhatsApp", "View on Map", "I confirm too (+5 pts)").
- **Numbers & time:** Use `tabular-nums` for ticket IDs (`FMS-2841`), points (`340 pts`), and relative times (`3 hours ago`, `waiting 52 hrs`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Tabs** → `@components/tabs.html` — `tabs-horizontal`, `tabs-with-icon`
