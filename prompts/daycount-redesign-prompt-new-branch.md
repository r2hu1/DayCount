# Redesign Prompt: DayCount — Days Until & Since (Android, Flutter) — Reference UI on a New Branch

> Paste this whole document into the coding agent that has the DayCount codebase, and attach the reference image with it. It is a **UI/UX redesign only**. Do not change app logic, data, date math, notifications, backup, or widget behavior.

---

## 0. Git Workflow (Do This First, Before Touching Any Code)

1. Check the state of the repository:
```bash
   git status
   git branch --show-current
```
2. If the working tree is not clean, commit the pending work on its current branch or stash it (`git stash push -u -m "before redesign"`). Do not discard anything.
3. Switch to the default branch (main or master) and make sure it is up to date with the local work.
4. Create and switch to the redesign branch:
```bash
   git checkout -b redesign/reference-ui
```
5. Do **all** redesign work on `redesign/reference-ui`, with small, logical commits (one per milestone in §10, or smaller). Use clear messages, e.g. design: add reference tokens and theme.
6. **Never commit to, merge into, or rebase main.** Leave it exactly as it is. Do not push unless Rahul asks.
7. At the end, report the branch name and the commit list:
```bash
   git branch --show-current
   git log --oneline main..redesign/reference-ui
```
   so Rahul can review and merge.

---

## 1. Context and Goal

The current DayCount build works but looks generic. Rahul wants the app to look like **the attached reference image**: a money-goal app with four screens, **Pockets**, **Cash flow**, **Split a bill** and **Wealth**. The reference is a finance app, but its visual language is what DayCount should adopt. Rahul also said: **"no material ui"**.

Hard constraints carried over from the product:
- Android only, Flutter.
- Everything free. No paid tier, no upsells.
- 100% offline. **No runtime font fetching.** Bundle every font and icon as an asset. Do not add any network permission.
- No accounts, no sign-in.
- Keep all existing features and behavior: Until and Since events, unit cycling, repeats, reset history, categories, reminders, backup/export, widgets, deep links.

---

## 2. Mandatory Audit, Then Plan

**Do not edit UI code before finishing this step and writing the plan.**

1. **Inventory every screen and surface:** onboarding, home (list/grid), event detail, add/edit, presets, reset sheet, reset history, categories, settings, backup/export, recently deleted, widget gallery, widget configuration activity, home-screen widgets, dialogs, snackbars, empty states, splash.
2. **Inventory current styling:** theme files, every hardcoded color, font, size, weight, spacing, radius, shadow, gradient, border and icon source. Search for `Color(0x`, `Colors.`, `fontSize:`, `EdgeInsets`, `BorderRadius`, `BoxShadow`, `elevation:`, `Gradient`, `Icons.`, and emoji.
3. **Inventory Material usage in visible UI:** AppBar, `FloatingActionButton`, Chip, Switch, Slider, TextField/InputDecoration, Card, `ElevatedButton`/`FilledButton`/`TextButton`/`OutlinedButton`, NavigationBar, TabBar, ListTile, AlertDialog, BottomSheet defaults, Material Icons, ink splash/highlight, dynamic color.
4. **Capture "before" screenshots** of every screen on an emulator in light and dark mode, plus widgets. Save to `design/before/`.
5. **Write `design/audit.md`:** screen list; table of distinct style values with locations and counts; slop inventory against §4; Material usage inventory; anything worth keeping.
6. **Write the plan:** files to change, order, and confirmation that logic, data, date math, notifications, backup and widget behavior stay untouched. If Rahul is present, show him the audit summary first; if unattended, continue.

---

## 3. Study the Reference

Open the attached reference image and look closely at all four screens before designing. Key observations, with colors sampled from the image file using Python/PIL (median or dominant pixel in each region):

| Element in reference | Sampled value | Notes |
|---|---|---|
| Outer canvas around the phones (presentation background) | #E4E3E8 | Not part of the app UI. |
| App screen background (all four screens) | **#F5F4F7** | Very light grey with a slight cool/lilac tint. |
| Cards (Pockets grid cards, Cash flow rows, Wealth rows) | **#FFFFFF** | Pure white, large radius, no visible shadow. |
| Black cards, black pills, black avatar (Holiday card, "Request $63..." button, "You" avatar) | **#141316** | Near-black, not pure black. |
| Large titles and big numbers ("Pockets", "64", "$1,284") | **#000000** to #010103 | Near-black. |
| Secondary text (subtitle "3 growing · $14,920 put aside", captions "Left to spend") | **#7A7A7C** to #7D7C81 | Medium grey. |
| Lighter grey fraction/secondary part (".60" in "$1,284.60", ".00" in "$84.00") | **#AEB0B4** | Light grey, same size as the number. |
| Hero card mesh, top-left | **#C3E9DE** | Soft mint. |
| Hero card mesh, top-right | **#D3DFF9** | Soft lavender-blue. |
| Hero card mesh, bottom area | **#E8EDDE** to #F2EDBC | Soft pale yellow. |
| Hero tick segments, filled | #0E100D to #25262A | Near-black ticks. |
| Hero tick segments, unfilled | #CDD3C6 to #D2D5BF | Muted grey-green ticks. |
| Avatar fills (Split a bill) | TA #C9E2EE (pale blue), BK #E9EEC5 (pale yellow), JO #CAD1FA (lavender); some avatars shift toward mint #C9EDE3 or pink-lavender at their edges | Pastel circles with dark initials. |
| Positive change pill (Wealth "+7.8%") | pale green fill with green text (~#5CAB87 text) | Small pill. |
| Bar chart bars (Cash flow) | #D7D7DB / #D9D8DD, "Today" bar near-black | Thin rounded bars. |
| Allocation bar remainder (Wealth) | #E5E5E7 / #E7E6E9 | Light grey track. |

Visual traits to reproduce:
- Light grey canvas, white cards with large corner radii, no shadows, at most hairline separation.
- Very large, tight, semi-bold grotesk numerals; the secondary part of a number is lighter grey.
- Solid near-black pills for primary actions; near-black filled cards for completed/achieved states, with a white circle check badge.
- Small grey captions above or beside big numbers.
- Discrete tick progress bars, thin ring progress indicators, minimalist bar charts with one highlighted bar, thin sparklines with an end dot and a black tooltip pill.
- Text tabs (Week · Month · Quarter) and pill segmented filters (1W 1M 6M 1Y 5Y).
- A row of circular avatars with pastel fills and small black check badges.
- Thin-line icons.
- A soft pastel mesh gradient used on only one hero card.

---

## 4. Ban List (Updated for This Direction)

| # | Banned | Do this instead |
|---|---|---|
| 1 | Visible Material components: AppBar look, `FloatingActionButton`, Chips, default Switch/Slider/TextField, Card with elevation, Material buttons, ListTile, default dialogs/sheets, NavigationBar, TabBar | Custom-built components from the tokens (§5.10). |
| 2 | Material ripple / ink splash / highlight | `NoSplash.splashFactory`, transparent highlight/splash colors, custom press state (scale to 0.97 and/or opacity 0.85, 120 ms). |
| 3 | Material You dynamic color | Fixed palette from the reference. |
| 4 | Material Icons font | Lucide thin-line icons (§5.8). |
| 5 | Elevation shadows, drop shadows on cards | Flat white cards on grey canvas; separation by contrast and spacing. |
| 6 | Purple/blue gradients, gradient buttons, gradient text | Flat fills. |
| 7 | Any gradient except the hero mesh | The pastel mesh is allowed **only** on the Home hero card (and its matching widget/onboarding preview). Nowhere else. |
| 8 | Glassmorphism, blur panels | Opaque white or near-black surfaces. |
| 9 | Emoji as UI icons | Lucide icons. A user-chosen emoji may appear only as that event's own icon if the existing feature allows it; default event icons are Lucide. |
| 10 | Rainbow category colors | Pastel avatar fills only (§5.4); otherwise near-black, greys and white. |
| 11 | Pastel color spread across the UI | Pastels only in the hero mesh and avatar/category circle fills. |
| 12 | Centered everything | Start-aligned content. Center only the big preview number on the add/edit screen, onboarding hero visuals, and keypad digits, as in the reference. |
| 13 | Default fonts with no hierarchy | The chosen grotesk and type scale (§5.1–5.2). |
| 14 | Near-identical text sizes | Only sizes from the type scale; strong contrast between big numbers and captions. |
| 15 | Every container the same rounded rectangle; cards inside cards | Use the reference's structure: hero card, grid cards, rows on white cards, tiles. No nested cards. |
| 16 | Off-scale spacing | Only the 4/8 spacing scale. |
| 17 | Low-contrast grey text | Secondary text meets 4.5:1 where it conveys information; the light grey #AEB0B4 is used only for the secondary part of large numbers (≥ 3:1 large-text threshold) — check and darken if needed. |
| 18 | Generic stock illustrations | Custom visuals drawn in Flutter from the reference motifs (big numerals, ticks, rings). |
| 19 | Excessive badges and chips | Small pills only where the reference uses them (positive change, tooltip, date chip). |
| 20 | Overused or bouncy animation | Short, calm motion (§5.11). |
| 21 | Placeholder or filler copy, Title Case Everywhere | The exact copy in this document, sentence case (titles like "DayCount" keep their name casing). |
| 22 | Inconsistent padding | Shared screen margin and gaps. |

---

## 5. Visual Direction: Reference UI (committed)

**Name:** Reference UI — soft grey canvas, white cards, huge numerals, black pills.

**Rationale:** The reference feels premium because it is restrained: a quiet grey background, white cards, near-black type, one black accent for actions and completion, and very large numerals. Color appears only as soft pastels in one hero card and small avatar circles. DayCount is also about one big number per item, so this language maps directly.

### 5.1 Font
- **Geist** (Vercel, SIL Open Font License), a neutral grotesk close to the reference's clean, tight numerals and titles. Alternative if Geist is unavailable: **Inter Display** for large sizes plus Inter for text (also OFL).
- Bundle the font files under `assets/fonts/` and declare them in `pubspec.yaml`. No runtime fetching.
- Enable tabular figures for all numbers: `FontFeature.tabularFigures()`.

### 5.2 Type Scale (sp; line height as multiplier)
| Token | Size | Weight | Line height | Letter spacing | Use |
|---|---|---|---|---|---|
| displayXL | 72 | 600 | 1.0 | -2.0 | Add/edit live preview count; onboarding hero number |
| displayL | 64 | 600 | 1.0 | -1.8 | Detail screen hero count |
| displayM | 56 | 600 | 1.0 | -1.5 | Home hero card count |
| numberL | 40 | 600 | 1.0 | -1.0 | Grid card count |
| numberM | 28 | 600 | 1.05 | -0.6 | Stat tile numbers, row values |
| titleScreen | 44 | 600 | 1.05 | -1.2 | Home large title "DayCount" |
| titleBar | 17 | 600 | 1.2 | -0.2 | Centered top bar titles on detail/add screens |
| titleCard | 22 | 500 | 1.2 | -0.3 | Hero card event title |
| titleRow | 16 | 500 | 1.3 | -0.1 | Grid card titles, row labels |
| body | 15 | 400 | 1.4 | 0 | Body copy |
| subtitle | 15 | 400 | 1.3 | 0 | Home subtitle under title |
| caption | 13 | 400 | 1.3 | 0 | Captions above numbers, metadata |
| unitLarge | 24 | 500 | 1.0 | -0.3 | Unit next to display counts ("days", ".60"-style secondary part) |
| unitSmall | 14 | 500 | 1.0 | 0 | Unit next to grid counts, percent sign |
| tab | 15 | 500 | 1.2 | 0 | Text tabs and segmented filters |
| button | 16 | 600 | 1.2 | 0 | Pill buttons |

Secondary parts of numbers (units, fractional parts) use the same baseline alignment as in the reference: the unit sits on the number's baseline, smaller and lighter grey.

### 5.3 Colors — Light Mode
| Role | Hex |
|---|---|
| canvas (screen background) | #F5F4F7 |
| card | #FFFFFF |
| cardMuted (stat tiles, inactive segments) | #F1F0F3 |
| ink (primary text, filled ticks, progress) | #0A0A0B |
| black (pills, black cards, selected avatar) | #141316 |
| onBlack | #FFFFFF |
| textSecondary | #7A7A7C |
| textTertiary (secondary number part) | #AEB0B4 |
| track (rings, bars, unfilled progress on white) | #E7E6E9 |
| tickUnfilledOnHero | #CDD3C6 |
| hairline (only where needed) | #ECEBEF |
| positive (small pill) | fill #E3F3EA, text #2E8B62 |
| warning (maintenance overdue) | #B8741A |
| destructive | #C8402F |

### 5.4 Pastel Accents (only hero mesh and avatar/category circles)
| Name | Hex |
|---|---|
| meshMint | #C3E9DE |
| meshLavender | #D3DFF9 |
| meshYellow | #F2EDBC |
| avatarBlue | #C9E2EE |
| avatarYellow | #E9EEC5 |
| avatarLavender | #CAD1FA |
| avatarMint | #C9EDE3 |

### 5.5 Colors — Dark Mode (true-dark, same restraint)
| Role | Hex |
|---|---|
| canvas | #0E0E10 |
| card | #1A1A1D |
| cardMuted | #222226 |
| ink | #F5F4F7 |
| primary pill / "black" card | #F5F4F7 (inverted: light pill with dark text) |
| onBlack (text on the light pill) | #0E0E10 |
| "achieved" card | #F5F4F7 with dark text, check badge dark circle with light check |
| textSecondary | #A1A1A6 |
| textTertiary | #6E6E73 |
| track | #2C2C30 |
| tickUnfilledOnHero | #3A3F3C |
| hairline | #26262A |
| hero mesh | mint #1F3B34, lavender #232A45, yellow #3A3A22 (muted, low-light versions) |
| avatar pastels | darkened: blue #2A3B47, yellow #3D3F2A, lavender #2F3150, mint #243F39, with light initials |

Check every text/background pair for WCAG AA and adjust if needed; record adjustments.

### 5.6 Spacing (dp)
4, 8, 12, 16, 20, 24, 32, 40, 48. Screen horizontal margin 20. Gap between cards 12. Card inner padding 20. Gap between sections 24–32.

### 5.7 Radii (dp)
| Element | Radius |
|---|---|
| Hero card | 28 |
| Grid cards, row cards | 24 |
| Stat tiles | 20 |
| Bottom sheets (top corners) | 32 |
| Pills, primary buttons, segmented filters | fully rounded (height / 2) |
| Tick segments | 4 (rounded ends) |
| Small tooltip pill | fully rounded |
| Icon circles / avatars | circle |

### 5.8 Icons
- **Lucide**, via the `lucide_icons_flutter` package (version 4.0.5 on pub.dev on 1 Jan 2027). It ships the icon font as a package asset, so it works offline. Use the regular stroke (or the 300 weight library `lucide_icons_300.dart` for a thinner line if it matches better).
- Alternative: bundled Lucide SVGs with `flutter_svg` (2.6.0 on pub.dev), also offline.
- Sizes: 16 inline, 20 in rows and circles, 24 in top bars. Color ink, or textSecondary for inactive.
- Suggested mapping: plus (new), user (profile/placeholder), chevron-left (back), x (close), sliders-horizontal (sort/filter), arrow-up-from-line or share (share), calendar (date), repeat (repeating), bell (reminders), check (achieved), rotate-ccw (reset), pin, archive, trash-2, download/upload (backup), layout-grid (widgets), settings.

### 5.9 Elevation and Borders
- No shadows anywhere, including sheets and dialogs. Sheets separate from content by a dimmed scrim (black at 30%).
- Borders: none by default. Hairline #ECEBEF only for the dashed "Add" avatar circle and subtle separators inside sheets.

### 5.10 Component Kit (all custom)
- **Primary pill button:** full width minus margins, height 60, radius 30, fill black #141316, label button in white. Press: scale 0.98.
- **Secondary button:** text only in ink, or a white pill on grey canvas.
- **Icon button:** 40 dp circle, no fill (or white circle on grey), Lucide icon 20–24.
- **Top bar (detail/add):** back or close icon left, centered titleBar title, optional icon right. No Material AppBar.
- **Text tabs:** Week · Month · Quarter style; selected ink and 600 weight, others textSecondary; no underline, no indicator bar.
- **Pill segmented filter:** 1W 1M 6M 1Y 5Y style; selected label ink 600, others textSecondary; optional very subtle white pill behind the selected item.
- **Toggle:** custom track 48×28, off track #E7E6E9, on track #141316, white thumb 24 dp circle. Animated 180 ms.
- **Text input:** borderless, large text, placeholder in textTertiary, a hairline underline only when focused. No Material underline styling or floating labels.
- **Number/date keypad:** 4 rows × 3 columns of digits in numberM-like 28 sp, no key backgrounds, pressed state opacity.
- **Cards:** white, radius per §5.7, no shadow.
- **Tick progress:** row of vertical rounded ticks (about 10 dp wide × 28 dp tall, 6 dp gap), filled near-black up to progress, unfilled muted.
- **Ring progress:** 36–40 dp circle, 3 dp stroke, track color, progress ink, rounded caps, starts at 12 o'clock.
- **Thin progress bar:** 4 dp tall, rounded, track + ink fill.
- **Bar chart:** thin rounded vertical bars in #D7D7DB, highlighted bar near-black, dashed horizontal reference line, small axis labels in caption grey.
- **Sparkline:** 2 dp ink line, light grey gradient fill under the line fading to transparent (allowed only inside charts), end dot 8 dp ink with light ring, black tooltip pill with white caption.
- **Avatar circle:** 56 dp circle, pastel fill, initials in 600; small black check badge 18 dp at bottom-right when selected; dashed circle with plus for "Add".
- **Snackbar:** black pill, white text, "Undo" in white 600.

### 5.11 Motion
| Token | Duration | Curve | Use |
|---|---|---|---|
| press | 120 ms | Curves.easeOut | Press scale/opacity |
| fast | 160 ms | Curves.easeOutCubic | Toggle, tab selection |
| standard | 240 ms | Curves.easeOutCubic | Sheet open, list changes |
| number | 400 ms | Cubic(0.2, 0, 0, 1) | Number change / roll |
| progress | 600 ms | Curves.easeOutQuart | Ticks, rings, bars filling on first appear |

Respect `MediaQuery.disableAnimations`: no movement, instant changes or fades ≤ 120 ms.

### 5.12 Haptics
- Selection tick: tabs, filters, preset/avatar selection, unit change, keypad taps.
- Light impact: save, pin.
- Medium impact: reset a Since counter.
- None on scrolling.

### 5.13 Token Delivery and No-Material Plumbing
- Put all tokens in `lib/core/design_system/` and expose them through one `DayCountTheme` `ThemeExtension` (light and dark). Widgets read tokens only from there.
- `MaterialApp` and `Scaffold` may remain only as plumbing (routing, overlays, text direction). Set theme splashFactory: `NoSplash.splashFactory`, `highlightColor: Colors.transparent`, `splashColor: Colors.transparent`, `hoverColor: Colors.transparent`. Do not enable dynamic color.
- Every visible widget is custom-built: use GestureDetector/InkWell-free pressables, CustomPaint for ticks, rings and charts, and custom sheets (`showModalBottomSheet` is fine as plumbing if its background, shape and shadow are fully overridden to match tokens).
- No hardcoded colors, sizes, radii, spacing or durations in widgets outside token files.

---

## 6. Screen-by-Screen Specs

### 6.1 Home — modeled on "Pockets"
- **Top row:** left, a 40 dp icon (user or calendar) in ink; right, a 40 dp plus icon for "New date". No app bar background.
- **Title:** "DayCount" in titleScreen, start aligned.
- **Subtitle:** caption/subtitle in textSecondary, e.g. "7 upcoming · 3 since". If archived exist, they are not counted.
- **Hero card (pinned event, otherwise the nearest upcoming Until event):** full width, radius 28, pastel mesh background (the only gradient): mint top-left, lavender top-right, pale yellow bottom, soft blurred blends.
  - Top-left: white circle 44 dp with the event's Lucide icon.
  - Top-right: caption "in 14 days" or the target date, e.g. "by 15 Jan 2027".
  - Title: titleCard, e.g. "Japan trip".
  - Count: displayM, e.g. "14", followed by unitLarge in a darker grey that remains legible on the mesh (e.g. #4A4F52), e.g. "days".
  - Right of the count, baseline aligned: caption with the date or "Today".
  - Bottom: tick progress showing progress from the start date (creation or custom start) to the target date. Since events show progress toward the usual gap if set; otherwise no ticks.
- **Section label (optional):** none; the grid follows directly.
- **2-column grid of event cards:** white, radius 24, aspect ratio about 0.95.
  - Top-left: ring progress (progress toward date for Until; toward usual gap for Since if set; otherwise a ring showing position in the current repeat cycle; if nothing applies, a thin empty ring).
  - Below: title in titleRow.
  - Bottom-left: numberL count, with unitSmall beside it in textTertiary ("days", "d", or "w"/"d" parts).
  - Bottom-right: caption in textSecondary with the date, e.g. "15 Jan".
  - Since cards: the unit reads "days since" in unitSmall; Until cards read "days".
- **Today / milestone card:** when an Until event is today, or a Since event reaches a milestone (100, 365, 500, 1000 days), render that card as the **black card** (#141316) like "Holiday": white circle with black check at top-left, title in white, bottom text "Today" or "100 days since" in white 600. Tapping opens detail.
- **Layout toggle:** keep list view if it exists, restyled as rows on white cards (icon circle, title, caption date, right-aligned numberM count with small unit).
- **Filters:** text tabs under the subtitle: All · Until · Since · categories.
- **Sort:** sliders-horizontal icon in the top row or next to tabs, opens a custom sheet.
- **No FAB.** The plus icon in the top row is the primary entry point.

### 6.2 Event Detail — modeled on "Cash flow" and "Wealth"
- **Top bar:** chevron-left, centered title = event title, right icon for share (share card).
- **Caption:** "Days left" / "Days since" in caption grey.
- **Huge count:** displayL, e.g. "128", followed by unitLarge in textTertiary "days". For compound units, e.g. "3 w 2 d", the numbers are ink and the unit letters are textTertiary.
- **Subline:** bold small text + grey text, e.g. "15 Jan 2027 · Friday" or "Started 3 Mar 2026 · 42 days ago".
- **Unit tabs:** text tabs under the subline: Days · Weeks · Months · Y/M/D · Workdays · Live. Selecting one changes the count (same behavior as tap-to-cycle; tapping the number also cycles).
- **Progress visual:**
  - Until: minimalist bar chart or tick row showing elapsed vs remaining over the period, with "Today" highlighted in near-black; or a thin progress bar with percentage.
  - Since: sparkline/step chart of streak lengths across reset history, end dot, black tooltip pill showing the selected reset ("12 Mar · 84 days"). Below it, pill segmented filters for range if useful (3M 6M 1Y All).
- **Three stat tiles:** white/cardMuted rounded tiles (radius 20) in a row:
  - Until: "Started on" (date), "Progress" (percent), "Next milestone" (e.g. "100 days left" or "Halfway").
  - Since: "Current" (days), "Longest" (days), "Average gap" (days).
- **Rows:** white cards, radius 24, each with a 40 dp circle containing a Lucide icon, label in caption grey, value in 600, and on the right a thin progress bar or value: Repeat, Reminders, Category, Notes, Time zone. Tapping a row opens its editor.
- **Since actions:** "Reset counter" black pill button; reset history list below as rows with date, streak and note; swipe or tap to edit/delete a reset.
- **Overflow:** long-press on the title or a "more" icon opens a custom action sheet: Edit, Pin, Add widget for this event, Share card, Archive, Delete.

### 6.3 Add / Edit — modeled on "Split a bill"
- **Top bar:** x (close) left, centered title "New date" / "Edit date".
- **Preset/category avatar row:** horizontal row of 56 dp circles: presets (Exam, Trip, Birthday, New job, Quit habit, Bike service) shown as pastel circles with a Lucide icon, labels beneath in caption. Selected circle gets a black check badge. Last circle: dashed outline with plus = "Custom".
- **Date chip:** centered small white pill with a calendar icon and the chosen date, e.g. "Fri · 15 Jan 2027". Tapping opens a custom date picker (see below).
- **Big live preview:** centered displayXL count computed from the chosen date, e.g. "14" + unitLarge grey "days"; caption beneath: "days until" or "days since".
- **Title input:** borderless centered or start-aligned text field above the date chip, placeholder "Name this date".
- **Date selection:** custom calendar sheet in the same style (white sheet, radius 32 top, month title, chevrons, day grid with selected day as black circle with white text, today outlined), or a custom wheel. Keep existing date logic.
- **Mode:** text tabs "Days until" / "Days since" under the preview (auto-selected from the date, as existing logic does).
- **More options:** rows (Repeat, Reminders, Category, Appearance icon, Notes, Advanced) on white cards.
- **Primary button:** black full-width pill at the bottom: "Start counting" for new, "Save changes" for edit.

### 6.4 Categories
- List of white row cards: 40 dp pastel circle with category icon or initial, name, event count in grey. Reorder via long-press drag.
- "New category" row with dashed circle plus.
- Edit: name input + pastel fill choices.

### 6.5 Settings
- Top bar with back and centered "Settings".
- Sections with caption grey labels: Appearance, Counting, Notifications, Widgets, Backup & data, About.
- Rows on white cards: label, value in grey on the right, chevron or custom toggle.
- Appearance: Theme (System / Light / Dark) as a pill segmented control.
- About: "Free forever · No ads · No tracking · Offline".

### 6.6 Backup / Export
- Three white row cards: Export backup (JSON), Export spreadsheet (CSV), Import backup, each with icon circle, title and caption explanation.
- Import preview: custom dialog/sheet "Found 18 dates and 42 resets." with black pill "Merge", secondary "Replace", text "Cancel".
- Recently deleted: rows with "Deletes in 12 days" and "Restore".

### 6.7 Widget Gallery
- Preview cards matching the native widgets, using the user's events, in a horizontal pager with size labels (Small · Wide · Large).
- Black pill "Add to home screen" where pinning is supported, plus a 3-step guide as rows.

### 6.8 Empty States
- Home empty: a white hero-sized card with a big "0" in displayM and grey "days", title "Nothing to count yet", body "Add a date you're looking forward to, or one you want to remember.", and a black pill "Add your first date". Below, preset avatar circles.
- Search empty: "No dates match "trip"." + "Clear search".
- Archive / Recently deleted empty: one grey line.

### 6.9 Long-press and Swipe Actions
- Long-press on a card: card scales to 0.98, then a custom action sheet (white, radius 32 top) with the event preview and rows: Pin/Unpin, Reset (Since), Share card, Add widget for this event, Edit, Archive, Delete.
- Swipe: reveal actions on cardMuted backgrounds with Lucide icons and labels; Delete label in destructive color. No bright swipe backgrounds.
- Undo snackbar: black pill, "Date deleted" + "Undo".

### 6.10 Android Home-Screen Widgets (Glance) — restyle only
- Tiles: white background, radius about 28 dp; dark mode: #1A1A1D tile on dark wallpaper, or follow system dark.
- **Small:** icon in a small circle top-left, title, big count in Geist 600, small grey unit.
- **Wide:** left title + date + thin progress bar; right big count + grey unit. Next-up list: rows with title left, count right.
- **Large:** header + up to 6 rows.
- **Hero-style widget option:** the mesh background for one pinned event, if the user selects that style in widget configuration.
- **Today/milestone:** black tile with white check circle.
- Bundle Geist in `res/font`. Keep refresh, configuration and reset behavior unchanged.

---

## 7. Onboarding: 5 Screens in the Reference Style

Show only on first launch. Grey canvas, white cards, huge numbers, black pill CTA, progress dots. Visuals built in Flutter. No permission prompts. No sign-up.

**Shared:** top row with progress dots (5 dots, 6 dp, active ink, inactive track color) left and "Skip" text right on screens 1–4 (Skip goes to screen 5). Bottom black pill button. Swipe between screens. Predictive back goes to the previous screen.

1. **Every date that matters**
   - Visual: a white card with a big "14" and grey "days", a smaller card behind with "42" and grey "days since", slight offset.
   - Headline (titleScreen size or 36): "Every date that matters, in one place."
   - Body: "Count down to what's coming, and keep track of how long it's been."
   - Button: "Continue"
2. **Days until**
   - Visual: hero-style card with pastel mesh, "14" + grey "days", title "Japan trip", tick progress.
   - Headline: "See how soon it is."
   - Body: "Exams, trips, birthdays, weddings. Watch the days tick down."
   - Button: "Continue"
3. **Days since**
   - Visual: white card with ring progress, "42" + grey "days since", title "Bike serviced", and a small sparkline of resets.
   - Headline: "See how long it's been."
   - Body: "A new job, a habit you quit, the last bike service. Reset anytime and keep the history."
   - Button: "Continue"
4. **Right on your home screen**
   - Visual: a drawn phone outline on the grey canvas with two DayCount widgets in this style.
   - Headline: "Your dates, on your home screen."
   - Body: "Add a free widget and see your countdowns without opening the app. Every widget is free."
   - Button: "Continue"
5. **Add your first date**
   - Headline: "What do you want to count?"
   - Preset avatar circles in a grid: Exam, Trip, Birthday, Anniversary, New job, Quit habit, Bike service, Something else.
   - Tapping a preset opens the add screen prefilled; saving lands on Home.
   - Text button: "Skip for now" -> Home empty state.
   - Footer caption: "Free forever · Offline · No account"

Under ~30 seconds total. Respect reduce motion. Use the copy exactly.

**Notification permission:** never during onboarding. Ask only the first time the user turns on a reminder, with the inline line: "We'll only notify you for reminders you turn on."

---

## 8. Micro-interactions

- **Number change:** digits roll or crossfade to the new value, 400 ms, tabular figures so width stays stable.
- **Unit tabs / tap-to-cycle:** count animates to the new unit; selected tab text turns ink; selection haptic.
- **Progress on first appear:** ticks, rings and bars fill from zero to value, 600 ms.
- **Press states:** cards and buttons scale to 0.97–0.98, 120 ms. No ripple.
- **Swipe and long-press:** as §6.9.
- **Undo snackbar:** black pill, 5 seconds.
- **Today / milestone:** the card turns into the black achieved card with the check circle, with a gentle 240 ms crossfade. No confetti.
- **Sheets:** slide up 240 ms over a 30% scrim.

---

## 9. Accessibility and Quality Bar

- WCAG AA contrast in light and dark. Check textSecondary #7A7A7C on #F5F4F7 and #FFFFFF; check textTertiary on white for large units.
- Font scaling to 200% without clipping or overlap; grids may switch to one column at large scales.
- TalkBack labels, e.g. "Japan trip, 14 days left, 15 January 2027"; custom actions for Pin, Reset, Delete.
- Touch targets at least 48×48 dp.
- Edge-to-edge with correct insets; predictive back on screens and sheets; unsaved edits ask "Discard changes?".
- RTL-safe directional padding.
- Small phones (360 dp), large phones, tablets, landscape.

---

## 10. Implementation Order (commit after each step)

1. Create branch `redesign/reference-ui` (§0).
2. Audit, before screenshots, `design/audit.md`, plan.
3. Tokens, theme extension, no-splash plumbing, bundled Geist and Lucide.
4. Component kit (§5.10).
5. Home (hero, grid, black achieved card, tabs, empty state).
6. Event detail (count, unit tabs, progress visual, stat tiles, rows, Since reset/history).
7. Add/edit (avatar presets, date chip, live preview, custom date picker, options, pill button).
8. Categories, settings, backup/export, recently deleted, widget gallery, action sheets.
9. Onboarding (5 screens).
10. Widgets and widget configuration restyle.
11. Micro-interactions, accessibility, verification.

---

## 11. Verification Checklist

- [ ] Work is on branch `redesign/reference-ui`; main is unchanged.
- [ ] `design/audit.md` exists with style, slop and Material inventories.
- [ ] Before screenshots in `design/before/`, light and dark.
- [ ] After screenshots in `design/after/`, light and dark, every screen and widgets.
- [ ] Side-by-side comparison images: each after screenshot next to the attached reference image, saved in `design/compare/`. Self-review listing mismatches (colors, radii, type sizes, spacing, component shapes) in `design/review.md`, and fix them.
- [ ] Golden tests for: home, home empty, detail Until, detail Since, add/edit, onboarding 1–5, settings, Today/milestone card; light and dark; plus 200% font scale for home and detail.
- [ ] Search visible UI for Material widgets and ripple: `AppBar(`, `FloatingActionButton`, `Chip(`, `Switch(`, `Slider(`, `TextField(`, `Card(`, `ElevatedButton`, `FilledButton`, `OutlinedButton`, `TextButton`, `ListTile(`, `Icons.`, ink, splashFactory. Report remaining hits; only plumbing uses are allowed, and list them.
- [ ] Hardcoded-value search outside token files returns zero hits.
- [ ] Ban-list self-review, including "mesh gradient only on hero".
- [ ] Contrast checks recorded.
- [ ] Existing tests pass; git diff shows no changes to logic, data, date math, notifications, backup or widget behavior.
- [ ] Merged manifest still has no network permission; fonts and icons load in airplane mode.
- [ ] Final report: branch name, commit list (`git log --oneline main..redesign/reference-ui`), what changed, before/after/reference comparisons, remaining mismatches, and any justified exceptions.
