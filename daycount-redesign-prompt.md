# Redesign Prompt: DayCount — Days Until & Since (Android, Flutter)

> Paste this whole document into the coding agent that has the DayCount codebase. It is a **UI/UX redesign only**. Do not change app logic, data, date math, storage, notifications scheduling, or widget behavior.

---

## 0. Context

The current DayCount build works but looks like generic AI output: "weirdly ugly", odd styling, and only one onboarding screen. Your job is to redesign it so it looks **hand-crafted and distinctive, like a top indie Android app**: calm, confident, typographic, and consistent down to the last pixel.

Hard constraints carried over from the product:
- Android only, Flutter, Material 3.
- Everything free. No paid tier, no upsells.
- 100% offline. **No runtime font fetching** (no `google_fonts` network loading). Bundle every font as an asset. Do not add any network permission.
- No accounts, no sign-in.
- Keep all existing features and behavior: Until and Since events, unit cycling, repeats, reset history, categories, reminders, backup/export, widgets, deep links.

---

## 1. Mandatory First Step: Audit, Then Confirm the Plan

**Do not edit any UI code before finishing this step and stating the plan.**

1. **Inventory every screen and surface:** onboarding, home (list/grid), event detail, add/edit sheet, presets, reset sheet, reset history, categories, settings, backup/export, recently deleted, widget gallery, widget configuration activity, home-screen widgets, dialogs, snackbars, empty states, splash.
2. **Inventory the current styling:**
   - Theme files and `ThemeData` / `ThemeExtension` definitions.
   - Every hardcoded `Color(0x`...), `Colors.*` usage, font family, font size, font weight, spacing value (padding, margin, gap), border radius, shadow/elevation, gradient, border, and icon source (Material Icons, Cupertino, emoji, SVG).
   - Use searches such as `Color(0x`, Colors., `fontSize:`, FontWeight., `EdgeInsets`, BorderRadius, BoxShadow, elevation:, Gradient, and emoji characters.
3. **Capture "before" screenshots** of every screen on an emulator in light and dark mode (and the widgets if possible). Save them to `design/before/`.
4. **Write `design/audit.md`** containing:
   - The screen list.
   - A table of every distinct color, font, size, spacing, radius, shadow and gradient found, with file locations and counts.
   - A **slop inventory**: each ban-list item from §2 that appears, where, and how often.
   - Anything that is actually good and should be kept.
5. **State the plan:** which files will change, the order, and confirmation that logic, data, date math and widget behavior stay untouched.
6. **Then proceed.** If you are running unattended, continue after writing the plan; do not wait indefinitely. If Rahul is present, show him the audit summary first.

---

## 2. AI Slop Ban List (and What to Do Instead)

Remove every instance of these. If one is genuinely needed, justify it in the final report.

| # | Banned | Do this instead |
|---|---|---|
| 1 | Purple/blue/pink gradients, gradient backgrounds, gradient buttons | Flat paper and ink surfaces. Color comes from ink, one accent, and restrained event accents. |
| 2 | Gradient text | Solid ink. Emphasis comes from size, weight and the display face. |
| 3 | Glassmorphism, blur panels, frosted cards | Opaque tonal surfaces separated by hairlines. |
| 4 | Neon glows, colored shadows | No glows. Mostly no shadows at all (see elevation rules). |
| 5 | Drop shadows on everything | Flat design with tonal steps and 1 dp hairlines. At most one soft shadow, on modal sheets if needed. |
| 6 | Every container the same rounded rectangle; cards inside cards | Use layout, spacing and hairline dividers to group. Cards only where an item is genuinely a tappable object. Vary structure by role: hero, row, section. |
| 7 | Everything fully rounded / pill-shaped | Radii from the token scale. Pills only for small filter chips and the unit label. |
| 8 | Centered everything | Left-aligned (start-aligned) content by default. Center only the big count on the detail screen and onboarding hero visuals. |
| 9 | Default Inter/Roboto with no hierarchy | The committed font pairing and type scale in §3. |
| 10 | Text sizes that nearly match (13, 14, 15, 16, 17) | Only sizes from the type scale. Strong contrast between the count and everything else. |
| 11 | Random emoji as UI icons (rockets, sparkles, 🎉 in headers) | One icon set: Material Symbols Rounded. User-chosen emoji are allowed only as an event's own icon, if the user picks one. |
| 12 | Mixed icon styles (filled + outlined + rounded, different weights) | One family, one weight, fixed sizes. |
| 13 | Rainbow category colors | The restrained accent palette in §3: muted, ink-like hues that work on paper and black. |
| 14 | A new grey per element | Only the neutral tokens in §3. |
| 15 | Low-contrast grey text | Secondary text meets 4.5:1 against its background. |
| 16 | Off-scale spacing (13, 15, 18, 22) | Only the 4/8 dp spacing scale. |
| 17 | Generic stock illustrations, 3D blobs, undraw-style people | Custom visuals drawn in Flutter (`CustomPainter`) from the DayCount motif: big numerals, calendar-page rules, tick marks. |
| 18 | Excessive badges, chips, tags, "NEW" labels | Show metadata as quiet text. Chips only for the home filter row. |
| 19 | Default FAB clutter, multiple floating buttons | One clear primary action, styled per §4. |
| 20 | Overused animation (bouncy everything, constant pulsing, long transitions) | Short, purposeful motion from the motion tokens. |
| 21 | Lorem ipsum, "Welcome to our app!", "Oops! Something went wrong 😢", Title Case Headings Everywhere | The exact copy in this document, sentence case, plain and warm. |
| 22 | Inconsistent padding between screens | Shared screen margin and section spacing tokens. |
| 23 | Decorative dividers, borders and boxes with no purpose | Hairlines only to separate list rows or sections. |
| 24 | Default Material purple seed color showing through | Explicit ColorScheme built from the tokens. |

---

## 3. Visual Direction: "Tear-off" (committed)

**Name:** Tear-off.

**Idea:** DayCount should feel like a beautifully printed tear-off desk calendar and a well-set editorial page. **The number is the hero.** Each event is a "day sheet": a huge tabular count, a small label saying what it counts (days left / days since), the title, and the date, separated by fine rules like printed stationery. Until and Since are told apart by typography and a small directional mark, not by loud colors.

**Why this direction:**
- Countdown apps are about one number. Premium examples win by making that number beautiful and unmistakable; Pretty Progress, for instance, is known for typographic widget templates such as "Swiss Style" and "Minimal", and reviewers praise how it looks.
- Nothing's apps show that a committed, restrained visual identity (dot-matrix type, mostly monochrome) makes an Android app instantly recognizable.
- Material 3 Expressive encourages stronger hierarchy and expressive type and shape, while staying usable. Tear-off takes the hierarchy lesson and keeps decoration minimal.
- It directly avoids the slop tells: no gradients, no glass, no rainbow, no stock art.

**Signature details (use consistently, sparingly):**
1. **The big count** in the display serif with tabular figures.
2. **Hairline rules** (1 dp) above and below key blocks, like printed calendar lines.
3. **Small caps-style labels** in the sans, uppercase, tracked out (e.g. DAYS LEFT, DAYS SINCE), used only for unit and section labels.
4. **A directional mark:** a small downward tick "↓" style glyph drawn as an icon for Until, and an upward one for Since, placed before the unit label. Draw them with Material Symbols Rounded (south / north arrows) at 14–16 dp.
5. **A torn-edge motif** used only once per context at most: a subtle perforated line (a row of tiny dots) at the top of the detail hero and on onboarding visuals. Never on every card.

### 3.1 Fonts (bundled offline)
Download the font files once during development and commit them under `assets/fonts/`. Declare them in `pubspec.yaml`. Do not use runtime fetching.

- **Display (counts, big headlines):** **Fraunces** (variable, Google Fonts). Use optical size large, weight 500–600, and tabular figures. It gives the editorial, printed feel.
- **UI and body:** **Schibsted Grotesk** (Google Fonts). Weights 400, 500, 600, 700.
- Fallback: system sans-serif if an asset fails to load.
- If Fraunces lacks tabular figures on the bundled version, keep digit widths stable by rendering each digit in a fixed-width slot sized to the widest digit, so live ticking never jitters.

### 3.2 Type Scale
Sizes in sp, line height as a multiplier.

| Token | Font | Size | Weight | Line height | Letter spacing | Use |
|---|---|---|---|---|---|---|
| displayCount | Fraunces | 96 | 560 | 0.95 | -2.0 | Detail screen hero count |
| heroCount | Fraunces | 56 | 560 | 0.95 | -1.2 | Pinned hero card count |
| rowCount | Fraunces | 36 | 560 | 1.0 | -0.6 | List row count |
| gridCount | Fraunces | 48 | 560 | 1.0 | -0.8 | Grid tile count |
| headlineLarge | Fraunces | 32 | 520 | 1.1 | -0.4 | Screen titles (Home "DayCount", onboarding headlines) |
| headlineSmall | Schibsted Grotesk | 22 | 600 | 1.2 | -0.2 | Sheet titles, section headers |
| titleMedium | Schibsted Grotesk | 17 | 600 | 1.3 | 0 | Event titles in rows |
| bodyLarge | Schibsted Grotesk | 16 | 400 | 1.45 | 0 | Body copy |
| bodyMedium | Schibsted Grotesk | 14 | 400 | 1.4 | 0 | Secondary copy, dates |
| labelLarge | Schibsted Grotesk | 15 | 600 | 1.2 | 0.1 | Buttons |
| labelCaps | Schibsted Grotesk | 11 | 600 | 1.2 | 1.4 | Uppercase unit and section labels |
| caption | Schibsted Grotesk | 12 | 500 | 1.3 | 0.2 | Metadata |

All counts use `FontFeature.tabularFigures()`. Numbers never use italics.

### 3.3 Color Palette

**Light ("Paper")**
| Role | Hex |
|---|---|
| background (paper) | #F6F2EA |
| surface | #FBF8F2 |
| surfaceAlt (grouped areas) | #EFEAE0 |
| ink (primary text) | #1B1916 |
| inkSecondary | #5C564C |
| inkTertiary (only for non-essential, still ≥ 4.5:1 on paper: check) | #6E675C |
| hairline | #DDD6C8 |
| accent (vermilion, used sparingly: today state, primary action, selection) | #C8412B |
| onAccent | #FFF8F0 |
| sinceTone (deep pine, for Since marks) | #2F5D50 |
| untilTone (ink blue, for Until marks) | #2B4C7E |
| warning / overdue (maintenance gap passed) | #A35A12 |
| error | #A3301F |

**Dark ("Ink")**
| Role | Hex |
|---|---|
| background | #161513 |
| surface | #1E1C19 |
| surfaceAlt | #26231F |
| ink | #F1ECE2 |
| inkSecondary | #B3AB9E |
| inkTertiary | #9A9286 |
| hairline | #34302A |
| accent | #F0704F |
| onAccent | #1B1916 |
| sinceTone | #8DBFAE |
| untilTone | #9DB6DE |
| warning | #E0A45A |
| error | #F08A78 |

**True-black OLED (optional setting "True black", default off)**
Same as Dark, except background #000000, surface #0C0B0A, surfaceAlt #161412, hairline #2A2723.

**Event accent palette (restrained, user-selectable per event; used as a small mark, a thin rule, or a tinted hero background at low strength, never as full-bleed saturated cards in lists)**
| Name | Light | Dark |
|---|---|---|
| Ink (default) | #1B1916 | #F1ECE2 |
| Vermilion | #C8412B | #F0704F |
| Pine | #2F5D50 | #8DBFAE |
| Ink blue | #2B4C7E | #9DB6DE |
| Ochre | #A8761E | #E0B25E |
| Plum | #6E3B5E | #C79AB8 |
| Slate | #4A5560 | #A7B1BB |
| Clay | #8C5A3C | #D2A184 |

Verify every text/background pair meets WCAG AA (4.5:1 for normal text, 3:1 for large text and icons). Adjust lightness if a pair fails, and record the change.

### 3.4 Dynamic Color (Material You) Policy
- **Opt-in, off by default.** Settings -> Appearance -> "Use wallpaper colors".
- When on: map Material You roles onto Tear-off roles. primary -> accent, surface/background -> the dynamic neutral surfaces, onSurface -> ink, outlineVariant -> hairline. Keep the typography, layout, radii and spacing exactly the same.
- Event accent palette stays available; "Ink" becomes the dynamic onSurface.
- Widgets follow the same setting, using Android 12+ dynamic colors when enabled.

### 3.5 Spacing, Radii, Elevation, Borders
- **Spacing scale (dp):** 2, 4, 8, 12, 16, 20, 24, 32, 40, 48, 64. Screen horizontal margin 20. Section gap 32. Row vertical padding 16.
- **Radii (dp):** 0 for full-bleed sections, 6 for small controls and inputs, 12 for sheets' inner elements and buttons, 20 for bottom sheets' top corners and hero blocks, 28 for widget outer corners (match launcher rounding where possible). No arbitrary radii.
- **Elevation:** flat. elevation 0 everywhere except modal bottom sheets and dialogs, which may use a very soft shadow (black at 8% opacity, blur 24, y 8) in light mode only; in dark mode use tonal surfaceAlt instead.
- **Borders:** hairline 1 dp in the hairline color. Selected states use a 1.5 dp ink outline, not a glow.
- **Buttons:** primary = filled ink (light: #1B1916 background, paper text; dark: #F1ECE2 background, ink text), radius 12, height 52. Accent fill only for the single most important action on onboarding's last step if needed. Secondary = text button in ink. Destructive = error-colored text, not a red filled button.

### 3.6 Icons
- **Material Symbols Rounded**, one weight: 400, grade 0, optical size 24. Fill 0 by default; Fill 1 only for selected states.
- Sizes: 16 (inline marks), 20 (row actions), 24 (standard), 28 (empty states accent).
- Bundle the font or use a package that ships the font as an asset; no network.
- No emoji as UI icons.

### 3.7 Motion
| Token | Duration | Curve | Use |
|---|---|---|---|
| fast | 120 ms | Curves.easeOutCubic | Press states, chip selection |
| standard | 220 ms | Curves.easeOutCubic | Unit cycling, list changes, snackbars |
| emphasized | 360 ms | Cubic(0.2, 0, 0, 1) | Sheet open, screen transitions, number roll |
| numberRoll | 420 ms | Cubic(0.2, 0, 0, 1) | Digits rolling to a new value |
| celebrate | 900 ms | Curves.easeOutQuart | Milestone moment |

Respect `MediaQuery.disableAnimations`: replace movement with instant changes or simple fades ≤ 120 ms.

### 3.8 Haptics
- Selection tick (`HapticFeedback.selectionClick`): unit cycling, filter chips, preset selection.
- Light impact: save, pin.
- Medium impact: reset a Since counter.
- No haptics on scrolling or passive updates.

### 3.9 Token Delivery
- Put **all** tokens in one place: `lib/core/design_system/` with AppColors, AppTypography, AppSpacing, AppRadii, AppMotion, exposed through `ThemeData` and a `DayCountTheme` `ThemeExtension` (light, dark, OLED variants).
- Widgets read tokens only from `Theme.of(context)`. **No hardcoded colors, sizes, radii, spacing or durations in widgets.** Add a lint-style check: search the UI code for `Color(0x`, `fontSize:`, `BorderRadius.circular(` with literal numbers, and `EdgeInsets` with literal numbers outside the token files; report zero hits (except 0 and values inside painters that scale proportionally).

---

## 4. Screen-by-Screen Redesign

General rules: start-aligned content, 20 dp screen margins, edge-to-edge with correct insets, sentence case, no decorative clutter. Keep every existing action reachable.

### 4.1 Home — List
- **Top area:** large title "DayCount" in headlineLarge (Fraunces), left aligned. Right side: search icon, widget icon, settings icon (24 dp, ink). On scroll, the title shrinks to a compact 22 dp title with a hairline under the bar.
- **Date line:** under the title, a caption in inkSecondary with today's date, e.g. "Friday, 1 January". Quiet, editorial.
- **Filter row:** text tabs rather than chunky chips: All · Until · Since · categories. Selected tab is ink with a 2 dp underline in accent; unselected are inkSecondary. Horizontally scrollable.
- **Pinned section (if any pinned):** one hero "day sheet" per pinned event, full width, surfaceAlt background, radius 20, no shadow. Layout: top line with icon + title (titleMedium) and a small pin mark; below, the heroCount number on the left and the unit label (labelCaps, with direction mark) on the right baseline; bottom hairline; footer line with the date and, if applicable, a thin progress rule.
- **List rows (unpinned):** no card boxes. Each row is 88 dp tall, separated by hairlines inset to the text start.
  - Left: event icon (24 dp) in the event accent, or a small accent square mark if no icon.
  - Middle: title (titleMedium, max 2 lines), below it the date in bodyMedium inkSecondary, plus "↻" repeat mark if repeating (use the Material Symbols repeat icon at 14 dp).
  - Right: rowCount number, and beneath it the unit label in labelCaps with the direction mark.
- **Until vs Since distinction:**
  - Until: unit label "DAYS LEFT" (or the active unit), direction mark pointing down/forward, label color untilTone.
  - Since: unit label "DAYS SINCE", direction mark pointing up/back, label color sinceTone.
  - The number itself stays ink for both, so the list reads as one calm column of numbers.
- **Primary action:** a single extended button at the bottom end, "New date" with a plus icon, filled ink, radius 12, height 52. Not a round Material FAB. It hides on scroll down and returns on scroll up.
- **Sort:** in an overflow or the search row; opens a small bottom sheet with radio options.

### 4.2 Home — Grid (optional layout)
- Two columns, 12 dp gap. Each tile: surfaceAlt, radius 20, aspect ratio about 1:1.1. Top: icon + title (max 2 lines). Bottom: gridCount number with unit label beneath. Same Until/Since label treatment.

### 4.3 Event Card Anatomy (list row)
```text
[icon 24]  Japan trip                         14
           15 Jan 2027 · ↻                  ↓ DAYS LEFT
---------------------------------------------------------
```
- Number right-aligned in a fixed-width column so all numbers line up vertically down the list.
- Long titles wrap to 2 lines on word boundaries, then ellipsis. Never break mid-word.
- Maintenance Since with a usual gap: a small 6 dp dot before the date in sinceTone, warning color when the gap has passed. No badges.

### 4.4 Event Detail
- **Top bar:** back arrow, overflow menu (Edit, Pin, Add widget for this event, Share card, Archive, Delete). Transparent, edge-to-edge.
- **Hero:** a "day sheet" block. Perforated dotted line at top (signature, once). labelCaps unit with direction mark. The displayCount number, centered horizontally within the sheet (the one place centering is right). Tap the number to cycle units; a small caption under it shows the unit name and "Tap to change" only the first three times the user opens a detail screen.
- **Title:** headlineSmall under the number, start aligned, with the date in bodyMedium inkSecondary: "Friday, 15 January 2027".
- **Progress (Until with start date):** a thin 4 dp rule that fills in the event accent, with "62%" in caption at the end.
- **Since block:** "Reset counter" secondary button with outline; stats as a row of four small columns separated by vertical hairlines: Current · Longest · Average · Resets, numbers in rowCount scaled to 28, labels in labelCaps. Reset history as a timeline list with hairlines, each entry: date, streak length, note.
- **Details section:** reminders, repeat, category, notes as label/value rows separated by hairlines. No boxes.
- **Share:** "Share as image" text button.

### 4.5 Add / Edit Sheet
- Full-height modal bottom sheet, top radius 20, drag handle 32×4 dp in hairline color.
- Header row: "Cancel" text button left, title "New date" / "Edit date" (headlineSmall) center-left, "Save" text button right in ink (disabled in inkTertiary).
- **Presets row (new only):** horizontal row of small outlined tiles (radius 12, hairline), each with a 20 dp icon and a label: Exam, Trip, Birthday, Anniversary, New job, Quit habit, Bike service, Bill due.
- **Mode:** two text tabs "Days until" / "Days since" with underline indicator.
- **Title field:** large, borderless, underline hairline, 22 sp text, placeholder "What are you counting?".
- **Date:** a row showing the chosen date in titleMedium with a calendar icon; tapping opens the Material 3 date picker restyled with tokens. "Include time" switch row.
- **More options:** grouped rows with hairlines: Appearance (icon + accent swatches), Repeat, Reminders, Category, Notes, Advanced. Each row shows its current value on the right in inkSecondary.
- Keyboard never covers Save; the sheet scrolls.

### 4.6 Presets Picker
- If presets open as their own view: a list of preset rows with icon, name and a one-line hint ("Birthday · repeats every year"), hairline separated. Selecting one fills the form and returns.

### 4.7 Categories
- List of categories: color mark (10 dp square, radius 2), name, event count in inkSecondary. Reorder handles. "New category" row at the bottom with a plus icon.
- Edit category: name field + accent swatches from the event accent palette.

### 4.8 Settings
- Grouped by section labels in labelCaps: APPEARANCE, COUNTING, NOTIFICATIONS, WIDGETS, BACKUP & DATA, ABOUT.
- Rows: title (bodyLarge), optional subtitle (bodyMedium inkSecondary), trailing value or switch. Hairlines between rows, 32 dp gap between sections.
- Appearance: Theme (System / Light / Dark), True black (only when dark), Use wallpaper colors (opt-in), Layout (List / Grid).
- About: "Free forever. No ads. No tracking. Works offline." in bodyMedium.

### 4.9 Backup / Export
- A section or screen with three rows: Export backup (JSON), Export spreadsheet (CSV), Import backup. Each row has a 24 dp icon, title and one-line explanation: "Save all your dates to a file you choose."
- Import preview dialog: "Found 18 dates and 42 resets." with Merge / Replace / Cancel.
- Recently deleted: list with days remaining ("Deletes in 12 days") and Restore.

### 4.10 Widget Gallery
- Horizontal pager of widget previews rendered to match the native widgets exactly, using the user's own events. Size label under each: Small · Wide · Large.
- "Add to home screen" primary button (pin request where supported), plus a short 3-step guide as numbered rows.

### 4.11 Empty States
- **Home empty:** a drawn "day sheet" outline (`CustomPainter`: rectangle with hairline border, perforated dots at top, a large "0" in Fraunces at low contrast), headline "Nothing to count yet", body "Add a date you're looking forward to, or one you want to remember.", and three text rows: Add an exam · Plan a trip · Track days since.
- **Search empty:** "No dates match "trip"." with Clear search.
- **Archive / Recently deleted empty:** one line of inkSecondary text, no illustration.

### 4.12 The "Today!" State
- When an Until event is today: the number area shows "Today" in Fraunces (displayCount scaled to fit), with labelCaps "IT'S THE DAY" in accent. In lists, the row shows "Today" instead of 0.
- Tomorrow / Yesterday: show "Tomorrow" / "Yesterday" in the number position at a smaller size that fits.
- Since events at 0: "Today" with "DAYS SINCE" label.

### 4.13 Home-Screen Widgets (match the app)
Keep widget behavior, refresh and configuration logic; restyle only.
- **Background:** paper / ink / true black following system or widget setting; radius matching launcher (about 24–28 dp).
- **Small (2×2):** icon + title at top (Schibsted Grotesk 13, max 2 lines), big count in Fraunces (~48), unit labelCaps with direction mark at bottom. Hairline optional.
- **Wide (4×2):** left: title, date, thin progress rule; right: big count and unit label. Or Next up list: three rows with hairlines, each title left, count right.
- **Large (4×4):** header "DayCount" + date, up to 6 rows, hairlines, counts right-aligned in a column.
- **Since reset button:** small outlined icon button, 32 dp, no fill color.
- Bundle Fraunces and Schibsted Grotesk in the Android widget resources (res/font) so widgets use the same type.
- Support dynamic colors only if the user enabled wallpaper colors.

---

## 5. Onboarding: 5 Screens, Under ~30 Seconds

Replace the single onboarding screen. Show only on first launch. No permission prompts during onboarding. No sign-up, no paywall.

**Shared layout:** progress indicator at top: five short horizontal rules (24×3 dp), filled ink for completed/current, hairline for upcoming. "Skip" text button top right on screens 1–4 (goes straight to screen 5). Bottom: primary button full width minus margins, height 52. Swipe between screens allowed. Predictive back goes to the previous screen.

All visuals are drawn in Flutter with `CustomPainter` and simple animations. No stock illustrations.

1. **Every date that matters**
   - Visual: three stacked "day sheets" drawn with hairlines and perforated tops, slightly offset, each with a big Fraunces number: 14, 42, 3. They settle into place with a 360 ms emphasized animation.
   - Headline (Fraunces 32): "Every date that matters, in one place."
   - Body: "Count down to what's coming, and keep track of how long it's been."
   - Button: "Continue"
2. **Days until**
   - Visual: one day sheet with "14" rolling down to "13" to "12" slowly, label "↓ DAYS LEFT", title "Japan trip".
   - Headline: "See how soon it is."
   - Body: "Exams, trips, birthdays, weddings. Watch the days tick down."
   - Button: "Continue"
3. **Days since**
   - Visual: a day sheet with "42", label "↑ DAYS SINCE", title "Bike serviced", and a short reset-history list drawn beneath with hairlines.
   - Headline: "See how long it's been."
   - Body: "A new job, a habit you quit, the last bike service. Reset anytime and keep the history."
   - Button: "Continue"
4. **Right on your home screen**
   - Visual: a drawn phone outline with two DayCount widgets (small and wide) in the Tear-off style; the widget counts update once.
   - Headline: "Your dates, on your home screen."
   - Body: "Add a free widget and see your countdowns without opening the app. Every widget is free."
   - Button: "Continue"
5. **Add your first date**
   - Headline: "What do you want to count?"
   - Preset tiles in a 2-column grid: Exam, Trip, Birthday, Anniversary, New job, Quit habit, Bike service, Something else.
   - Tapping a preset opens the add sheet prefilled (title placeholder, icon, mode, repeat). Saving lands on Home with the new event.
   - Secondary text button: "Skip for now" -> Home empty state.
   - Footer caption: "Free forever · Offline · No account"

Rules: total reading + tapping under ~30 seconds; animations respect reduce motion; copy exactly as above; sentence case.

**Notification permission:** never during onboarding. Ask only the first time the user turns on a reminder, with the inline line: "We'll only notify you for reminders you turn on."

---

## 6. Micro-interactions

- **Number roll:** when a count changes (day rollover, reset, unit change), digits roll vertically like a mechanical counter, 420 ms, staggered 30 ms per digit from the right. Reduce motion: crossfade.
- **Tap-to-cycle units:** on detail (and on rows via long-press menu), the number rolls to the new representation; the unit label crossfades; selection haptic.
- **Swipe actions (list):** swipe right reveals Pin (or Reset for Since) on surfaceAlt; swipe left reveals Archive and Delete. Actions are icon + label, ink colored, Delete in error color. No bright colored swipe backgrounds.
- **Long-press:** opens a bottom sheet with the event preview on top and actions as hairline-separated rows.
- **Undo snackbar:** after delete, archive or reset: surface ink-colored snackbar with paper text, "Date deleted" + "Undo", 5 seconds, radius 12, above the "New date" button.
- **Milestones (tasteful):** when a Since counter reaches 100, 365, 500, 1000 days, or an Until event reaches today, show a one-time small moment on the detail screen: a perforated line animates across and a caption appears, e.g. "100 days since". No confetti explosions, no emoji rain. Reduce motion: caption only.
- **Press states:** rows darken slightly to surfaceAlt on press (fast).

---

## 7. Accessibility & Quality Bar

- Contrast AA: 4.5:1 normal text, 3:1 large text and meaningful icons, in light, dark, OLED and dynamic color.
- Font scaling up to 200%: no clipping or overlap; rows grow in height; the right-aligned count column may move below the title at very large scales; buttons wrap text.
- TalkBack: each row reads as one element, e.g. "Japan trip, 14 days left, 15 January 2027". Custom actions for Pin, Reset, Delete. Decorative marks excluded from semantics.
- Touch targets at least 48×48 dp.
- Edge-to-edge with correct system bar insets; system bar icons adapt to theme.
- Predictive back works on sheets and screens; unsaved edits ask "Discard changes?".
- RTL: use directional padding and alignment.
- Works on small phones (360 dp wide), large phones, tablets and landscape.

---

## 8. Implementation Order

1. Audit (§1), before screenshots, `design/audit.md`, plan.
2. Tokens: fonts bundled, `DayCountTheme`, `ThemeData`, light/dark/OLED, dynamic color mapping.
3. Core components: buttons, rows, hairlines, day sheet, unit label with direction mark, snackbar, sheets, text tabs.
4. Home list + grid + empty states + today state.
5. Event detail + reset history + milestones.
6. Add/edit sheet + presets + reset sheet.
7. Categories, settings, backup/export, recently deleted, widget gallery.
8. Onboarding (5 screens).
9. Home-screen widgets restyle + widget configuration activity restyle.
10. Micro-interactions, accessibility pass, verification.

---

## 9. Verification Checklist

- [ ] `design/audit.md` exists and lists screens, tokens found, and slop inventory.
- [ ] Before screenshots in `design/before/` for every screen, light and dark.
- [ ] After screenshots in `design/after/` for every screen, light, dark and OLED; widgets too.
- [ ] Golden tests for: home list, home grid, home empty, detail Until, detail Since, add sheet, onboarding screens 1–5, settings, today state; each in light and dark.
- [ ] Golden tests at 200% font scale for home and detail.
- [ ] Self-review against every ban-list item in §2, written into `design/review.md` with pass/fail and notes.
- [ ] Hardcoded-value search in UI code returns zero hits outside token files.
- [ ] Contrast checks recorded for all text roles.
- [ ] TalkBack labels checked on home, detail and add sheet.
- [ ] All existing unit, widget and integration tests still pass; no logic, data, date math or widget behavior changed (show git diff limited to UI/theme/assets).
- [ ] Merged manifest still has no network permission; fonts load offline (test in airplane mode).
- [ ] Final report: what changed, before/after screenshots side by side, any ban-list exceptions and why.
