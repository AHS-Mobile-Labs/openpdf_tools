---
name: OpenPDF Tools
description: Apple-style Graphite and Paper design system with OpenPDF Vermilion Red as the single primary accent across mobile, tablet, desktop, and web.
colors:
  primary: "#E1251B"
  primary-hover: "#C71A11"
  primary-dark: "#FF453A"
  light-bg: "#F5F5F7"
  light-chrome: "#F9F9FB"
  light-surface: "#FFFFFF"
  light-surface-secondary: "#EEEEF2"
  light-text: "#1D1D1F"
  light-text-secondary: "#52525B"
  light-text-tertiary: "#6E6E73"
  dark-bg: "#141416"
  dark-chrome: "#18181A"
  dark-surface: "#1C1C1E"
  dark-surface-secondary: "#2C2C2E"
  dark-text: "#F5F5F7"
  dark-text-secondary: "#A1A1A6"
  dark-text-tertiary: "#8E8E93"
  success-light: "#16A34A"
  success-dark: "#30D158"
  warning-light: "#D97706"
  warning-dark: "#FF9F0A"
  error-light: "#DC2626"
  error-dark: "#FF453A"
typography:
  display:
    fontFamily: "System Sans (.AppleSystemUIFont / Segoe UI / Roboto)"
    fontSize: "28px"
    fontWeight: 600
    lineHeight: 1.18
    letterSpacing: "-0.5px"
  headline:
    fontFamily: "System Sans"
    fontSize: "20px"
    fontWeight: 600
    lineHeight: 1.25
    letterSpacing: "-0.3px"
  title:
    fontFamily: "System Sans"
    fontSize: "15px"
    fontWeight: 600
    lineHeight: 1.35
    letterSpacing: "-0.1px"
  body:
    fontFamily: "System Sans"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.45
    letterSpacing: "0px"
  label:
    fontFamily: "System Sans"
    fontSize: "12.5px"
    fontWeight: 500
    lineHeight: 1.3
    letterSpacing: "0.05px"
rounded:
  xs: "6px"
  sm: "8px"
  md: "10px"
  lg: "14px"
  xl: "16px"
  pill: "999px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "16px"
  xl: "24px"
  xxl: "32px"
components:
  button-primary:
    backgroundColor: "{colors.primary}"
    textColor: "#FFFFFF"
    rounded: "{rounded.md}"
    height: "44px"
    padding: "10px 18px"
  button-secondary:
    backgroundColor: "{colors.light-surface}"
    textColor: "{colors.light-text}"
    rounded: "{rounded.md}"
    height: "44px"
    padding: "10px 16px"
  card:
    backgroundColor: "{colors.light-surface}"
    rounded: "{rounded.lg}"
    padding: "16px"
---

## Overview
OpenPDF Tools uses an Apple-inspired Paper & Graphite workspace design system defined in `lib/config/premium_theme.dart`. Chrome stays quiet and neutral so PDFs, document lists, and focused tool workflows lead on every viewport (`Android`, `iOS`, `Web mobile/tablet/desktop`, `Windows`, `Linux`, `macOS`).

## Colors
- **Neutral Ramp (Light)**: `#F5F5F7` page canvas, `#F9F9FB` frosted chrome, `#FFFFFF` grouped surfaces, `#EEEEF2` inset controls, `#1D1D1F` primary text, `#52525B` secondary text, `#6E6E73` tertiary text, and `rgba(0,0,0,0.08)` hairlines.
- **Neutral Ramp (Dark)**: `#141416` page canvas (with Pure Black `#000000` OLED option), `#18181A` chrome, `#1C1C1E` grouped surfaces, `#2C2C2E` inset controls, `#F5F5F7` primary text, `#A1A1A6` secondary text, `#8E8E93` tertiary text, and `rgba(255,255,255,0.08)` hairlines.
- **Single Accent**: OpenPDF Vermilion Red (`#E1251B` light / `#FF453A` dark text accent) reserved for primary actions, active selections, and the brand mark.

## Typography
- Uses platform-native sans (`Cupertino` / Material) with weights `400`, `500`, and `600` (no `700`–`900` headings or italics).
- Sentence case across all headings, navigation section headers, and buttons.
- `FontFeature.tabularFigures()` applied to version labels, file sizes, page counts, timestamps, and keyboard shortcut keycaps.

## Layout
- **Viewport-driven breakpoints** (`lib/utils/responsive_helper.dart`):
  - Compact (`< 600px`): bottom frosted tab bar (`ModernBottomNavigation`), single-column or 2-column tool grid, `16px` horizontal padding.
  - Tablet (`600px–1023px`): collapsible `68px`/`248px` navigation rail + `52px` frosted top bar, `24px` padding.
  - Desktop (`>= 1024px`): expanded `248px` sidebar + `52px` frosted top bar, `32px` padding, content centered inside `1120px` max width (`720px` for focused forms).

## Elevation & Depth
- **Dark mode**: zero drop shadows; depth comes strictly from surface steps and `1px` hairlines.
- **Light mode**: `1px` hairlines paired with at most a subtle `0 1px 2px rgba(0,0,0,0.04)` card shadow and `0 8px 24px rgba(0,0,0,0.07)` on floating dialogs/toolbars.
- Frosted `BackdropFilter` translucency is used on navigation bars and bottom tab bars.

## Shapes
- Nested radius scale: `6px` tags/keycaps, `8px` nav rows/icon boxes, `10px` buttons/inputs, `14px` grouped cards, `16px` modals/hero panels, `22px` launch icon squircle.

## Components
- **Navigation (`ModernNavigationRail` & `ModernBottomNavigation`)**: aligned `20px` icon column, `36px` row height, sentence-case section titles.
- **Grouped Cards & Lists**: inset `1px` dividers (`indent: 56`–`60`) for settings, recent documents, and tool directories.
- **Segmented Controls**: recessed `surfaceSecondary` pill track (`3px` padding) with raised active tab (`8px` radius) for theme, text scale, view mode, compression presets, and history tabs.

## Do's and Don'ts
- **Do** center tool forms at `720px` and dashboards at `1120px` on wide viewports.
- **Do** honor `ThemeService` preferences (`trueBlack`, `highContrast`, `textScaleFactor`, `reduceMotion`).
- **Don't** add multi-hue gradients, colored box-shadow halos, uppercase tracked section headers, or emojis in UI labels.
- **Don't** branch layout behavior on `PlatformHelper.isMobile` instead of viewport width.
