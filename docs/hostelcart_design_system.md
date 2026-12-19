---
name: "HostelCart — Collaborative Student Commerce Design System"
description: "A high-trust, fintech-inspired Material Design 3 mobile design system for HostelCart, built for university and hostel group shopping in India."
---

## Overview

HostelCart is a collaborative group shopping utility for university students, hostel residents, and shared apartments in India. Its interface combines the financial clarity of modern fintech products, the crisp scannability of consumer commerce, and native Android Material Design 3 ergonomics.

- **Brand Personality:** Trustworthy, friendly, smart, youthful, modern, efficient, collaborative, and transparent.
- **Visual Direction:** Clean light-first surfaces (`#F5F7FA` canvas, `#FFFFFF` cards) paired with deep Navy (`#102B46`) authority, vibrant Cobalt Blue (`#246BFD`) primary actions, and Mint (`#19B887`) financial progress indicators. A complete, deliberate dark theme is included using deep navy-slate neutrals (`#0F1722`) rather than pure black.
- **Do's and Don'ts:**
  - **Do** use tabular numerals (`tabular-nums`) for all INR (`₹`) amounts, contribution totals, and percentages.
  - **Do** visually distinguish estimated contributions from reconciled final bills.
  - **Do** pair every status color with an icon or explicit text label — never communicate status by color alone.
  - **Do** keep Private Cart Mode items strictly hidden from other participants and group creators unless explicit consent is granted.
  - **Don't** use excessive gradients, glassmorphism (`backdrop-blur`), heavy drop shadows, or decorative chrome that reduces information density.
  - **Don't** imply automatic retailer cart transfer, in-app wallet custody, or verified payments for self-reported settlements.

## Colors

HostelCart preserves its core brand palette (`primary-navy`, `primary-blue`, `secondary-blue`, `success-mint`, `warning-amber`, `error-red`) alongside WCAG AA-compliant `light` and `dark` semantic surface and `on-*` role pairs.

- **Primary Blue (`#246BFD`):** Main CTAs ("Create a Group", "Add My Items"), active navigation indicators, and progress fills.
- **Primary Navy (`#102B46`):** Brand authority, header emphasis, and high-trust financial anchors.
- **Success Mint (`#19B887`):** Target-reached progress bars and verified completion accents; paired with deeper `#006C4D` for accessible text and filled badges in light mode.
- **Warning Amber (`#F2A93B`) & Error Red (`#D94A4A`):** Expiring group timers, pending reconciliation notices, and validation/error states.

```yaml
colors:
  primary-navy: "#102B46"
  primary-blue: "#246BFD"
  secondary-blue: "#5A8DFF"
  success-mint: "#19B887"
  warning-amber: "#F2A93B"
  error-red: "#D94A4A"
  border-subtle: "#E6EAF0"
  secondary-text: "#697586"
  light:
    primary: "#246BFD"
    on-primary: "#FFFFFF"
    primary-container: "#DBE1FF"
    on-primary-container: "#00174A"
    secondary: "#102B46"
    on-secondary: "#FFFFFF"
    secondary-container: "#D2E4FF"
    on-secondary-container: "#001D36"
    surface: "#F5F7FA"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#FFFFFF"
    surface-container: "#EFF3F9"
    surface-container-high: "#E6EAF0"
    on-surface: "#17212F"
    on-surface-variant: "#535F70"
    outline: "#697586"
    outline-variant: "#E6EAF0"
    success: "#006C4D"
    on-success: "#FFFFFF"
    success-container: "#D9F7EC"
    on-success-container: "#003826"
    warning: "#835400"
    on-warning: "#FFFFFF"
    warning-container: "#FFEEDD"
    on-warning-container: "#452B00"
    error: "#C83737"
    on-error: "#FFFFFF"
    error-container: "#FFDAD7"
    on-error-container: "#410005"
  dark:
    primary: "#608BFF"
    on-primary: "#00174A"
    primary-container: "#003EA6"
    on-primary-container: "#DBE1FF"
    secondary: "#B0C8EB"
    on-secondary: "#001D36"
    secondary-container: "#18324D"
    on-secondary-container: "#D2E4FF"
    surface: "#0F1722"
    surface-container-lowest: "#0B111A"
    surface-container-low: "#151F2E"
    surface-container: "#1C283B"
    surface-container-high: "#24334A"
    on-surface: "#F0F4FA"
    on-surface-variant: "#A0ACBF"
    outline: "#6C7889"
    outline-variant: "#2A394F"
    success: "#52DEAA"
    on-success: "#002115"
    success-container: "#005139"
    on-success-container: "#BDFFDF"
    warning: "#FFB956"
    on-warning: "#2A1800"
    warning-container: "#633F00"
    on-warning-container: "#FFEEDD"
    error: "#FF8984"
    on-error: "#410005"
    error-container: "#8E111B"
    on-error-container: "#FFDAD7"
```

## Typography

**Inter** is used across all display, headline, body, label, and price roles for crisp Android legibility, paired with **JetBrains Mono** for invite codes and order reference IDs. All monetary values (`price-lg`, `price-md`) use `tabular-nums` so columns of `₹` amounts align vertically.

```yaml
typography:
  display-lg:
    fontFamily: "Inter"
    fontSize: 36px
    fontWeight: 700
    lineHeight: 44px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Inter"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: -0.4px
  headline-lg:
    fontFamily: "Inter"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 32px
    letterSpacing: -0.3px
  headline-md:
    fontFamily: "Inter"
    fontSize: 20px
    fontWeight: 700
    lineHeight: 28px
    letterSpacing: -0.2px
  title-lg:
    fontFamily: "Inter"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: -0.1px
  title-md:
    fontFamily: "Inter"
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
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.2px
  label-sm:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 14px
    letterSpacing: 0.2px
  price-lg:
    fontFamily: "Inter"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 30px
    letterSpacing: -0.3px
    fontFeature: "tnum"
  price-md:
    fontFamily: "Inter"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
    fontFeature: "tnum"
  mono-md:
    fontFamily: "JetBrains Mono"
    fontSize: 13px
    fontWeight: 500
    lineHeight: 18px
    letterSpacing: 0.3px
```

## Layout & Spacing

HostelCart uses an Android-first **Fluid Grid** layout designed for 360 dp–412 dp viewports (390 px baseline) with safe-area padding for system status bars and gesture navigation bars. All spacing follows an **8-point spacing system** with a 4 px micro-step. Touch targets are a minimum of `48px` (`48 dp`) in height.

```yaml
spacing:
  xs: 4px
  sm: 8px
  md: 12px
  lg: 16px
  xl: 24px
  2xl: 32px
  section: 24px
  page-margin: 16px
```

## Elevation & Depth

Hierarchy is established primarily through **tonal surface layering** (`surface` `#F5F7FA` canvas beneath `surface-container-lowest` `#FFFFFF` cards) and **1 px crisp hairline borders** (`outline-variant` `#E6EAF0`). Shadows are restrained to subtle, low-opacity elevation on sticky bottom navigation bars and primary floating action containers—never heavy drop shadows or frosted-glass blurs.

## Shapes

HostelCart uses a consistent **12–20 dp corner radius system**: `12px` for inputs and buttons, `16px` for standard cards and list containers, `20px` for hero summary cards and bottom sheets, and `9999px` (`full`) for pills, avatars, and progress bars.

```yaml
rounded:
  sm: 8px
  DEFAULT: 12px
  md: 12px
  lg: 16px
  xl: 20px
  full: 9999px
```

## Motion & Micro-interaction

Motion is crisp, purposeful, and restrained to `transform`, `opacity`, and color transitions. Interactive button presses and chip toggles respond within `100ms`, while bottom sheets and progress fills animate smoothly without decorative loops.

```yaml
motion:
  state-change:
    duration: 100ms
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
  progress-fill:
    duration: 350ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
```

## Voice & Content Strategy

- **Tone of Voice:** Clear, friendly, trustworthy, and practical. Write like a helpful hostel mate—never robotic, never using backend terms like `TARGET_REACHED` or `RECONCILED`.
- **Capitalisation:** Sentence case for body copy, descriptions, and empty states; concise Title Case for screen titles and primary button labels (`Create a Group`, `Join a Group`, `Add My Items`).
- **Terminology:** Always say **Group** (not Room/Session), **Target** (not Threshold/MOV), **Your Contribution** (not Your Balance), **Private Cart Mode** (not Incognito), and **Checkout Coordinator** (not Admin/Buyer).
- **Financial & Privacy Clarity:** Always format currency with `₹` and Indian numbering (`₹1,240`). Clearly label estimates (`Estimated`) vs. actuals (`Final Bill`). Never imply in-app wallet custody or automatic retailer checkout.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Avatar** → `@components/avatar.html` — `avatar-image`, `avatar-editable`
- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
