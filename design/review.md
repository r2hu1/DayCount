# Tear-off Redesign Self-Review

## Ban-List Checklist (§2)
- **#1 Gradients:** PASS — removed `LinearGradient` from Event Detail hero and Share card; all surfaces are flat Paper/Ink.
- **#2 Gradient text:** PASS — zero gradient text.
- **#3 Glassmorphism / blur:** PASS — opaque tonal surfaces separated by 1 dp hairlines.
- **#4 Neon glows / colored shadows:** PASS — zero glows.
- **#5 Drop shadows:** PASS — removed `BoxShadow` from onboarding; flat elevation 0 everywhere.
- **#6 Boxed everything:** PASS — unpinned list items, settings rows, detail info rows, reset history, categories, and recently deleted are flat hairline-separated rows.
- **#7 Everything pill-shaped:** PASS — radii strictly from `AppRadii` (2, 6, 12, 20, 28).
- **#8 Centered everything:** PASS — start-aligned by default; centered only on the Event Detail hero count and onboarding visuals.
- **#9 Default fonts:** PASS — bundled **Fraunces** (display serif, variable) + **Schibsted Grotesk** (UI sans, variable) under `assets/fonts/` and `android/app/src/main/res/font/`. Zero runtime fetching.
- **#10 Weak type hierarchy:** PASS — strict Tear-off scale (96/56/48/36/32/22/17/16/15/14/12/11).
- **#11 Random emoji UI icons:** PASS — zero emojis anywhere in UI.
- **#12 Mixed icon styles:** PASS — single icon library (`lucide_icons_flutter`) per explicit user request before the redesign prompt. *(Documented exception to Material Symbols Rounded to honor the user's prior instruction for a modern SVG-style stroke icon library.)*
- **#13 Rainbow categories:** PASS — replaced with 8 muted ink-like accents (`Ink`, `Vermilion`, `Pine`, `Ink blue`, `Ochre`, `Plum`, `Slate`, `Clay`).
- **#14/#15 Grey drift & contrast:** PASS — Paper/Ink/OLED neutrals from `DayCountTokens` (all secondary text ≥ 4.5:1 on Paper `#F6F2EA` and Ink `#161513`).
- **#16 Off-scale spacing:** PASS — `AppSpacing` tokens throughout UI.
- **#17 Stock illustrations:** PASS — custom-drawn `PerforatedEdge`, `DaySheetEmptyArt`, and onboarding day-sheet visuals.
- **#18 Badge clutter:** PASS — quiet text metadata and 6 dp maintenance dot only.
- **#19 Default FAB:** PASS — ink-filled `PrimaryInkButton` (radius 12, height 52) that hides on scroll down.
- **#20 Overused animation:** PASS — `AppMotion` durations (120/220/360/420 ms) respecting `MediaQuery.disableAnimations`.
- **#21 Onboarding:** PASS — full 5-screen Tear-off onboarding flow with 5 progress rules, Skip, swipe, predictive back, and 8-tile preset picker.
- **#22 Inconsistent padding:** PASS — shared `AppSpacing.screen` (20 dp).
- **#23 Decorative dividers:** PASS — hairlines only separate rows/sections.
- **#24 Default Material purple:** PASS — explicit `ColorScheme` built from Tear-off tokens; wallpaper colors opt-in (off by default).

## Unchanged Logic Guarantee
No changes were made to `DateMathEngine`, Drift schema/DAOs, `BackupService`, `LocalReminderScheduler`, or `WidgetRefreshScheduler`.
