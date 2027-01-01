# Coding Agent Build Prompt: DayCount — Days Until & Since (Android, Flutter)

> **How to use this prompt:** Paste this entire document into your coding agent (Cursor, Claude Code, Codex, etc.). It is completely self-contained and specifies the stack, architecture, UI/UX, widgets, onboarding, data model, date math, edge cases, testing, and Google Play ASO.
> **Stack decision (made by Rahul):** **Android only, built with Flutter.** No paid tier of any kind: everything is free forever. 100% offline. No authentication, accounts, sign-in or cloud sync. Do not add any of these, even behind a setting.

---

## 1. Role & Mission

You are a senior Android product engineer and UI/UX craftsman building **DayCount: Days Until & Since**, a calm, ultra-fast, offline-first day counter for **every date that matters, in one place**.

**Tagline:** *Every date that matters, in one place. See how soon your exam, trip or birthday is, or how long it's been since you started a job, quit a habit or serviced your bike. Free, offline and no sign-up.*

Your goal is to build a category-defining Android app that directly beats the leading countdown and days-since apps on Google Play (*TheDayBefore*, *Countdown Widget*, *Time Until*, *Days To*, *Days Counter*, *Days Matter*, *Hurry*, *Pretty Progress*) by eliminating every pain point users complain about in 13,000+ store reviews.

---

## 2. Product Vision, Target Users & Core Principles

### Target Users
1. **Students & Exam Takers:** Counting down to board exams, JEE/NEET/SAT/MCAT, thesis deadlines, or graduation.
2. **Travelers & Planners:** Counting down to flights, trips, concerts, weddings, and recurring birthdays/anniversaries.
3. **Habit Builders & Quitters:** Tracking days since quitting smoking, caffeine, doomscrolling, or starting a new job/relationship.
4. **Everyday Maintenance Trackers ("When did I last...?"):** Tracking days since servicing a bike/car, changing a water filter, getting a haircut, paying rent, or calling family, with reset history notes (e.g., mileage, cost).

### Non-Negotiable Principles
1. **Everything Free Forever, Including Every Widget:** Unlimited events and **every** home-screen widget size and style are free. Never gate widgets. Never cap free events at 3 or 5. No paid tier, no in-app purchases, no billing library, no tip jar, no "Pro" screens, no upsell banners.
2. **Zero Ads. Zero Subscriptions. Zero Dark Patterns:** Countdown apps are opened for 3 seconds; ads destroy the experience, and weekly subscriptions cause 1-star revolts.
3. **100% Offline:** The app declares **no network permission at all**. No network calls, no analytics, no crash-reporting SDK, no ads SDK, no Firebase, no remote config, no online image galleries, no remote fonts (bundle fonts as assets). Google Play Data safety form: **"No data collected, no data shared."**
4. **No Auth:** No accounts, sign-in, login screens, email capture, or cloud sync of any kind. Backup is local file export/import only (plus Android Auto Backup, see §11).
5. **Widget Reliability is Sacred:** Widgets must update automatically at local midnight, survive device reboots, app updates, clock changes and `timezone` changes, and never require opening the app and tapping "Apply".

---

## 3. Competitor Weaknesses DayCount MUST Beat (Android)

| Competitor Weakness (Verified from Store Reviews) | How DayCount Beats It (Required Implementation) |
|---|---|
| **Paywalled widgets** (*Days To*: "I downloaded this app to set up a widget, only to find that having a widget is a 'premium' feature.") | Every resizable home-screen widget (1×1 up to 4×4 and beyond), every style, and widget reset buttons are free. |
| **Broken midnight widget refresh** (*Time Until*: "The widget does not refresh anymore. You got to open and 'apply' each time.") | Native midnight refresh: `AlarmManager` at local 00:00:01, `WorkManager` fallback, plus `BOOT_COMPLETED`, `MY_PACKAGE_REPLACED`, `TIME_SET`, `TIMEZONE_CHANGED` and exact-alarm-permission-change receivers; refresh on every data write. |
| **Full-screen ads in 3-second sessions** (*TheDayBefore*: "you have to actually watch it for 20+ seconds to close it"; *Time Until*: "every three taps, I get another ad") | No ad SDK at all. |
| **Subscriptions and pricing reversals** (*Countdown Widget*: one-time buyers moved to "$14.99 a week") | No billing code, no paid tier, ever. |
| **Tight free event caps (3–5 events)** (*Days Counter* reviewers: free version allows only 3 events) | Unlimited active, pinned, and archived events. |
| **Quit-shaming "Since" framing** (*Days Since*, a quit-habit tracker, congratulated a user for 14 days without flossing) | Neutral **Since** flavors: *Milestone / Started*, *Habit Quit*, and *Maintenance / Last Done* (with optional "usual gap" cadence warmth). |
| **Lost data & no backup** (*Countdown Star* review: "All data is lost! Years of memories and countdowns completely gone."; *Days Counter* reviewer found no backup option) | Local JSON & CSV export/import through the Storage Access Framework, Android Auto Backup, and a 30-day "Recently Deleted" trash. |
| **Static display / missing units** (*Days*: only two units, no live seconds; *Days Counter*: requests for weeks, months, years) | Tap any count to cycle: Days, Weeks+Days, Months+Days, Y/M/D, Business Days, Live H:M:S, Percentage. |
| **DST off-by-one bugs** (noted for *TheDayBefore* in the Play review study) | Pure midnight-to-midnight calendar-day math in `DateMathEngine` with unit tests for 23h/25h DST transitions, leap years, and Feb 29. |
| **Forced reminders on creation** (*Time Until*: can't create a countdown without a reminder) | Reminders are strictly opt-in; never required to save an event. |
| **Status bar overlap & mid-word title breaks** (*Time Until*) | Proper edge-to-edge insets (`SafeArea` / `MediaQuery` padding) and smart 2-line word wrapping with ellipsis across all cards and widgets. |
| **Widget ignores display options and doesn't scale text** (most-upvoted review in the Play study, *Time Until*, 89 👍) | Widgets honor the chosen event, unit, and style, and scale text with `SizeMode.Responsive` breakpoints and the system font scale (capped sensibly). |
| **Data collection** (*Hurry* Play Data safety: may share location, app info and device IDs) | No network permission, no SDKs that collect data; Data safety: "No data collected, no data shared." |

---

## 4. Tech Stack & Architecture (Android, Flutter)

### Platform & SDK Levels
- **Flutter:** latest stable channel, **Dart 3** with sound null safety. Run `flutter` --version at project start and pin the versions you used in the README.
- **Language (native side):** Kotlin for widgets, receivers, the Quick `Settings` tile and the widget configuration activity.
- **`minSdk` 26 (Android 8.0), recommended.** Justification: Android 8.0 introduced notification channels, which reminders need; adaptive launcher icons; and background-execution limits that the refresh strategy is designed around. It avoids pre-Oreo compatibility branches while still covering the overwhelming majority of active Android devices. Features from newer versions (dynamic color on 12, exact-alarm permission on 12/14, themed icons and notification runtime permission on 13, predictive back on 13/14) are gated at runtime with `Build.VERSION.SDK_INT` checks.
- **`targetSdk` / `compileSdk` 37 (Android 17),** the latest platform level as of January 2027. Google Play requires new apps to target API 36 or higher (since 31 Aug 2026). Because Android 17 removes opt-outs for orientation and resizability on large screens, build adaptive layouts (phones, tablets, foldables, landscape) from the start.

### Packages (use these; pin exact versions in `pubspec.yaml` and record them in the README)
| Concern | Package | Notes |
|---|---|---|
| State management & DI | `flutter_riverpod` (3.x) | Providers for repositories, settings, filters; no code generation required. |
| Local database | drift (2.x) + `drift_flutter` | SQLite with typed queries, reactive streams, and explicit `schemaVersion` + `MigrationStrategy`. `drift_flutter` bundles the native SQLite library (the old `sqlite3_flutter_libs` package is end-of-life). Dev: `drift_dev`, `build_runner`. |
| Notifications | `flutter_local_notifications` (23.x) + `timezone` + `flutter_timezone` | Local scheduled reminders only; exact alarms with graceful fallback. |
| Home widgets bridge | `home_widget` (0.11.x) | Shares widget data and triggers native Glance updates; handles widget click URIs and pin requests. Widgets themselves are **native Kotlin Jetpack Glance** (`androidx.glance:glance-appwidget`). |
| Background refresh | Native `AlarmManager` + `androidx.work:work-runtime-ktx` | Implemented in Kotlin, not through a Flutter plugin, so refresh works when the Flutter engine is not running. |
| File export/import | `file_picker` (13.x) | Uses the Storage Access Framework (`ACTION_CREATE_DOCUMENT` / `ACTION_OPEN_DOCUMENT`); no storage permission needed. |
| Share cards | `share_plus` (13.x) + `path_provider` | Render with Flutter `RepaintBoundary.toImage(pixelRatio: 3)`, save PNG to cache, share through the Android share sheet. |
| Photos | `image_picker` | Android Photo Picker; no media permission needed. |
| Deep links | `app_links` | daycount:// links from widgets, shortcuts, notifications and the tile. |
| App shortcuts | `quick_actions` | Long-press launcher shortcuts. |
| Dynamic color | `dynamic_color` | Material You palettes on Android 12+. |
| IDs, formatting | `uuid`, `intl` | UUIDs for stable backup identity; locale-aware dates and plurals. |
| Review prompt, version | `in_app_review`, `package_info_plus` | Play In-App Review API; About screen version. |
| Testing | `flutter_test`, `integration_test`, Drift `NativeDatabase.memory()` | Unit, widget and integration tests. |

**Forbidden dependencies:** any networking, analytics, crash reporting, ads, Firebase, billing, auth, or cloud-sync package. After every dependency change run `./gradlew :app:dependencies` and inspect the merged manifest (`app/build/intermediates/merged_manifests/`) to confirm no network permission and no tracking SDK slipped in transitively.

### `pubspec.yaml` (dependencies)
```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
  flutter_riverpod: ^3.5.0
  drift: ^2.36.0
  drift_flutter: ^0.3.1
  flutter_local_notifications: ^23.2.0
  timezone: ^0.11.2
  flutter_timezone: ^5.1.1
  home_widget: ^0.11.0
  file_picker: ^13.6.3
  share_plus: ^13.3.1
  path_provider: ^2.1.7
  image_picker: ^1.2.4
  app_links: ^7.2.2
  quick_actions: ^1.1.1
  dynamic_color: ^2.1.0
  uuid: ^4.7.0
  intl: ^0.20.3
  in_app_review: ^2.0.12
  package_info_plus: ^10.2.2

dev_dependencies:
  flutter_test:
    sdk: flutter
  integration_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  drift_dev: ^2.36.0
  build_runner: ^2.4.0
```
Versions above were current on pub.dev on 1 Jan 2027; if a newer compatible release exists, use it and note it.

### Android Manifest Permissions
```xml
<!-- Reminders and the midnight widget refresh. Exact when allowed, inexact otherwise. -->
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
<!-- Runtime prompt on Android 13+; requested only when the user turns on a reminder or a countdown notification. -->
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<!-- Reschedule reminders and re-arm the midnight widget alarm after reboot. -->
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />

<!-- Deliberately NOT declared: any network permission, storage/media permissions,
     location, contacts, calendar, camera. Remove anything a plugin merges in. -->
```
- **Do not declare `USE_EXACT_ALARM`.** Google Play restricts it to apps whose core function is an alarm clock, timer, or calendar. DayCount uses `SCHEDULE_EXACT_ALARM` and must work correctly without it.
- If `home_widget`, `flutter_local_notifications` or another plugin merges a network permission, remove it with `tools:node="remove"` and verify in the merged manifest.
- `flutter_local_notifications` requires core library desugaring; enable it in `android/app/build.gradle.kts` as its README describes, and declare its scheduled-notification and boot receivers as documented for the installed version.

### Folder Structure
```
daycount/
├── pubspec.yaml
├── analysis_options.yaml
├── README.md                         # pinned versions, build & release steps, permission audit
├── assets/
│   ├── fonts/                        # bundled Inter / Roboto Flex (no runtime font download)
│   └── icons/                        # launcher icon + monochrome themed-icon layer
├── lib/
│   ├── main.dart
│   ├── app/
│   │   ├── app.dart                  # MaterialApp, themes, localization, edge-to-edge
│   │   ├── router.dart               # routes + deep-link handling
│   │   └── providers.dart            # Riverpod root providers
│   ├── core/
│   │   ├── database/                 # Drift tables, DAOs, migrations, schema version
│   │   ├── models/                   # domain models & enums
│   │   ├── date_math/                # pure DateMathEngine (100% unit-tested)
│   │   ├── backup/                   # JSON/CSV BackupService (SAF export/import)
│   │   ├── notifications/            # LocalReminderScheduler, ongoing countdown notification
│   │   ├── widgets_bridge/           # home_widget data sync + refresh triggers
│   │   └── design_system/            # tokens, color schemes, themes, typography, haptics
│   ├── features/
│   │   ├── onboarding/               # 2-screen onboarding
│   │   ├── home/                     # HomeScreen, EventCard, FilterBar, EmptyState
│   │   ├── event_detail/             # DetailScreen, UnitCycler, ResetSheet, ResetHistory, ShareCardSheet
│   │   ├── event_editor/             # AddEditEventSheet, PresetChips, AppearancePicker
│   │   ├── categories/               # CategoryManagerScreen
│   │   ├── widget_gallery/           # previews + pin-widget + setup guide
│   │   └── settings/                 # SettingsScreen, BackupScreen, RecentlyDeletedScreen
│   └── l10n/                         # ARB files (English first, RTL-ready)
├── android/
│   └── app/src/main/
│       ├── AndroidManifest.xml
│       ├── kotlin/<package>/
│       │   ├── MainActivity.kt       # FlutterActivity + method channel for widget/tile actions
│       │   ├── widgets/
│       │   │   ├── DayCountWidget.kt             # GlanceAppWidget, SizeMode.Responsive
│       │   │   ├── DayCountWidgetReceiver.kt     # GlanceAppWidgetReceiver
│       │   │   ├── WidgetConfigActivity.kt       # configuration activity
│       │   │   ├── WidgetDataStore.kt            # reads shared snapshot written by home_widget
│       │   │   ├── WidgetRenderer.kt             # layouts per size breakpoint
│       │   │   ├── ResetEventAction.kt           # Glance ActionCallback for "Since" reset
│       │   │   └── WidgetRefreshScheduler.kt     # AlarmManager + WorkManager scheduling
│       │   ├── receivers/
│       │   │   ├── MidnightAlarmReceiver.kt
│       │   │   ├── SystemEventsReceiver.kt       # BOOT_COMPLETED, MY_PACKAGE_REPLACED, TIME_SET, TIMEZONE_CHANGED
│       │   │   └── ExactAlarmPermissionReceiver.kt
│       │   ├── workers/
│       │   │   └── WidgetRefreshWorker.kt        # WorkManager fallback
│       │   └── tile/
│       │       └── DayCountTileService.kt        # Quick Settings tile (v1.1)
│       └── res/
│           ├── xml/                  # widget provider info, backup rules, shortcuts
│           ├── values*/              # themes incl. Theme.SplashScreen, strings
│           └── mipmap-anydpi-v26/    # adaptive + monochrome icon
├── test/
│   ├── date_math_engine_test.dart
│   ├── repeat_rule_test.dart
│   ├── backup_service_test.dart
│   ├── database_migration_test.dart
│   └── widgets/                      # widget tests for screens
└── integration_test/
    └── app_flow_test.dart
```

### Architecture Rules
- Layered: Drift DAOs -> repositories -> Riverpod providers -> widgets. UI never touches SQL directly.
- The native widget layer reads a compact **snapshot JSON** that Flutter writes through `home_widget` into shared storage after every write. The snapshot holds each event's precomputed display data (title, icon, color, mode, next occurrence, counts per unit, progress, since stats, and the local date it was computed for). Native code then mostly formats and draws, so date logic lives in Dart, except for the day rollover: if the snapshot was computed on a previous local day, native recomputes the day counts from the stored dates using the same rules.
- Kotlin and Dart must agree on day counts. Keep a shared fixture file of date cases used by both the Dart unit tests and a Kotlin unit test.

---

## 5. Prioritized Feature Specification

### MVP (Build First — Ship-Ready v1.0)
1. **Dual-Mode Events (Until & Since):**
   - **Days Until:** Target future date (with optional time-of-day). Shows days remaining, optional progress bar (from creation date or custom start date to target date).
   - **Days Since:** Past date/time. Supports 3 subtle, user-selectable framing flavors so copy is always natural:
     - *Milestone* (e.g., "Started New Job" — neutral/celebratory)
     - *Habit / Quit* (e.g., "Quit Smoking" — streak-focused)
     - *Maintenance / Last Done* (e.g., "Serviced Bike" — optional **Usual Gap** in days, e.g., 90 days; card accent subtly warms from calm teal -> amber at 85% -> coral when overdue, without ever congratulating the user for neglecting a task!)
   - **Smart Auto-Detection:** When creating an event, picking a future date auto-selects **Until**; picking a past date auto-selects **Since** (user can manually override via segmented button).
   - **Past-Event Behavior (for Until events):** Per-event setting for what happens after Day 0:
     - *Keep counting up (transition to Since)* (default for one-off milestones)
     - *Roll over to next occurrence* (default for repeating events)
     - *Move to Archive*
2. **Exact Counting Modes (Tap the Big Number to Cycle):**
   - **Days** (default: 14 days / Today / Tomorrow / Yesterday)
   - **Weeks & Days** (e.g., 2w 3d)
   - **Months & Days** (e.g., 3m 12d)
   - **Years, Months & Days** (e.g., 1y 4m 2d)
   - **Business / Working Days** (excludes configurable weekend days: default Sat/Sun, customizable to Fri/Sat or Sun-only in `Settings`)
   - **Live Countdown / Elapsed** (14d 06:42:18 ticking every second in the Detail view via a 1-second `Timer.periodic` that pauses when the app is backgrounded; tabular figures so digits never jitter)
   - **Percentage Progress** (for events with a start + target date, e.g., 68% complete)
3. **Repeating Events:**
   - None, Daily (supports time-of-day, e.g., "6:00 AM every day"), Weekly, Monthly (handles 29th/30th/31st safely without drifting, e.g., Jan 31 -> Feb 28/29 -> Mar 31), Yearly (birthdays/anniversaries with Feb 29 policy: Feb 28 or Mar 1 on non-leap years, user-configurable), Custom (every N days/weeks/months).
4. **"Days Since" Reset & History Log:**
   - One-tap **Reset** button opens a compact bottom sheet: defaults to *Now*, allows **backdating** to any past date/time, plus an optional short **Note** (e.g., *"Changed synthetic oil at 12,400 km — ₹850"*).
   - Full **Reset History** list on Event Detail: tap any past reset to **edit date/note** or **delete** an accidental reset.
   - Automatic **Stats Strip** on Since Detail: *Current Streak*, *Longest Streak*, *Average Gap*, and *Total Resets*.
   - **5-second Undo** snackbar immediately after a quick reset.
5. **Quick-Add Templates / Presets:**
   - One-tap starter chips at the top of the Add sheet: *Exam*, *Trip*, *Birthday*, *Anniversary*, *Job Started*, *Quit Habit*, *Bike / Car Service*, *Bill Due*, *Custom*. Picking a preset pre-fills an icon, subtle color, mode (Until/Since), and sensible default repeat/gap, all editable.
6. **Organization, Pinning, Sorting, Search & Archiving:**
   - **Categories / Tags** (built-in defaults: *Personal*, *Work*, *Exams*, *Travel*, *Habits*, *Maintenance*, *Birthdays*; user can create/rename/recolor custom categories).
   - **Pinning:** Pin 1 or more favorite events to the top Hero section.
   - **Sorting:** Soonest First, Longest Since, Recently Reset, Alphabetical, Custom Drag-and-Drop order.
   - **Instant Search:** Filter by title, category, or notes in real time.
   - **Archive & 30-Day Recently Deleted:** Soft-delete events into Recently Deleted for 30 days with 1-tap Restore before permanent purge (purge runs on app start).
7. **Visual Customization (Clean, Never Cluttered):**
   - Emoji or Material Symbols icon picker.
   - Curated solid and subtle gradient color palettes (12+ harmonious presets that adapt to Light and OLED Dark mode), plus an optional "Match wallpaper" dynamic color option on Android 12+.
   - Optional user photo background (Android Photo Picker) with automatic bottom-up dark legibility scrim so text always meets WCAG AA contrast. Store a downscaled copy (longest side ≤ 1200 px) in app-private storage.
8. **Opt-In Reminders:**
   - Never forced. Disabled by default unless the user turns them on.
   - Multi-offset choices: *On the day*, *1 day before*, *3 days before*, *1 week before*, *1 month before*, plus custom offset and custom time-of-day (default 9:00 AM).
   - For *Maintenance Since* events with a Usual Gap: optional reminder *When due (at gap)* and *3 days overdue*.
   - Scheduling rules are in §6.4.
9. **Time Zone & DST Handling:**
   - Default: **Floating Local Calendar Date** (e.g., a birthday is always May 12 wherever you are; midnight-to-midnight calendar math immune to 23h/25h DST shifts).
   - Optional per-event toggle: **Pin Time Zone** (for flights, remote exams, or global launches, e.g., "SAT Exam — America/New_York"). Use the `timezone` package's IANA database.
10. **Notes & Simple Checklist:**
    - Optional freeform notes field on every event (e.g., packing items, exam syllabus reminders, service shop phone number).
11. **Offline Backup & Export/Import:**
    - **Export JSON** (full lossless backup of all events, reset logs, categories, settings; photos optionally embedded as base64 or excluded) through the Storage Access Framework save dialog, or share directly.
    - **Export CSV** (human-readable spreadsheet of events + separate reset history CSV).
    - **Import JSON** through the SAF open dialog with a safe preview ("Found 18 events, 42 reset logs — Merge or Replace?").
    - Android Auto Backup as a passive safety net (see §11).
12. **Shareable Countdown Image Cards:**
    - Export any event as a crisp PNG card in **9:16 (Stories/Status)**, **1:1 (Square)**, or **16:9 (wide)** with a toggleable subtle *"DayCount"* watermark, shared through the Android share sheet.
13. **Android System Integration (MVP):**
    - Resizable home-screen widgets with a configuration activity (§6).
    - **App shortcuts** (long-press launcher icon): *New "Until" date*, *New "Since" date*, *Next event*. Static shortcuts in `res/xml/shortcuts.xml`, optionally updated dynamically.
    - **Themed icon** (Android 13+): provide a monochrome layer.
    - **Predictive back** (Android 13+ gesture preview, default on Android 14+): `android:enableOnBackInvokedCallback="true"` and Flutter predictive-back page transitions; unsaved edits in the Add/Edit sheet prompt "Discard changes?" before leaving.
    - **Edge-to-edge** on all Android versions (`SystemUiMode.edgeToEdge`, transparent system bars, correct insets).

### v1.1 (Fast Follow)
- **Ongoing countdown notification for the final hours:** Opt-in per event. In the last 24 hours (or 8 hours) before a timed event, show a persistent, silent notification with a live chronometer countdown (`usesChronometer` + `chronometerCountDown`); tapping it opens the event. Cancelled automatically at the target time. It is a normal ongoing notification, not a foreground service.
- **Optional Calendar & Contacts Import:** On-demand `READ_CALENDAR` / `READ_CONTACTS` permission requested only when the user taps *Import*, with duplicate detection. (These are the only optional extra permissions, and only in v1.1.)
- **Quick `Settings` Tile:** Shows the next upcoming event ("Tokyo · 14d"); tap opens it. Updates on the midnight refresh.
- **Widget extras:** per-widget transparency slider and Material You widget colors on Android 12+.

### v2.0 (Expansion)
- **Tablet / foldable layouts:** list-detail two-pane layout.
- **Wear OS companion (idea only):** glanceable tile/complication for the next event.
- **Lunar / Regional Calendar Support:** Optional toggle for lunar birthdays/holidays.
- **Additional languages:** Hindi, Spanish, Portuguese, Indonesian, Korean, Arabic (RTL).

---

## 6. Widgets, Notifications & Refresh (The #1 Growth Driver)

### 6.1 Home-Screen Widgets (native Kotlin, Jetpack Glance)
Every widget is **free**, resizable, supports **Light, OLED Dark, and Material You dynamic colors (Android 12+)**, and is configured through a **widget configuration activity** (`android:configure`; support `android:widgetFeatures="reconfigurable"` on Android 12+ so users can long-press -> reconfigure).

Use one Glance widget provider with `SizeMode.Responsive` breakpoints, so the layout adapts as the user resizes:
1. **Small (about 2×2, breakpoint ~110×110 dp):**
   - *Single Event:* Giant tabular numeral (14), clear unit label (DAYS LEFT or DAYS SINCE), icon + up to 2-line title, subtle date or thin bottom progress bar.
   - *Compact Dual (2-Event Split):* Two crisp rows for users who want two counters in one small slot.
2. **Wide (about 4×2, breakpoint ~250×110 dp):**
   - *Hero Single:* Left = icon, title, target date, progress bar/percentage; Right = giant tabular numeral + unit.
   - *Next Up Queue (3–4 events):* Shows the next upcoming Until events (or pinned events) and **rolls to the next event automatically** the moment one passes.
   - *Interactive Since Card:* A compact Glance button (`actionRunCallback<ResetEventAction>`) resets a "Since" counter right from the home screen (writes a reset dated now and refreshes all widgets; the app shows the reset in history with undo on next open).
3. **Large (about 4×4, breakpoint ~250×250 dp):**
   - *Dashboard List/Grid (up to 6 events):* Filterable by All, Until only, Since only, or a category.
4. **Tiny (about 1×1, breakpoint ~60×60 dp):** numeral + short unit, for dense home screens.

**Configuration activity (`WidgetConfigActivity`):** live preview at the top; choose layout (Single, Dual, Next Up, Dashboard), event(s) or filter, display unit, theme (System / Light / Dark / Dynamic), background (event color, photo, transparent), and show/hide date and progress. Save per appWidgetId. Material 3 styling, edge-to-edge, predictive back. Build it with Glance's configuration support or a small Compose screen; either way it must write the same per-widget preferences the widget reads.

**Widget Gallery screen (in app):** previews of the user's own events in each size, an **"Add to home screen"** button using `HomeWidget.requestPinWidget` where the launcher supports pinning (`isRequestPinWidgetSupported`), and a 3-step manual guide (*Long-press home screen -> Widgets -> DayCount*).

**Widget taps:** tapping a single-event widget opens that event (daycount://event/<id> via `home_widget`'s click handling); tapping a list row opens that row's event; tapping an empty widget opens the app.

**Typography:** scale with breakpoint and system font scale; never clip; titles wrap to 2 lines on word boundaries with ellipsis.

### 6.2 Rock-Solid Widget Refresh Strategy (Zero Stale Widgets)
Implement in Kotlin so it works without the Flutter engine:
1. **Midnight alarm:** `WidgetRefreshScheduler.scheduleNextMidnight()` computes the next **local 00:00:01** with `ZonedDateTime.now().toLocalDate().plusDays(1).atStartOfDay(zone).plusSeconds(1)` and schedules it with:
   - `alarmManager.setExactAndAllowWhileIdle(RTC_WAKEUP, triggerAt, pendingIntent)` if `Build.VERSION.SDK_INT` < 31 or `alarmManager.canScheduleExactAlarms()` is true;
   - otherwise `alarmManager.setAndAllowWhileIdle(RTC_WAKEUP, triggerAt, pendingIntent)` (inexact, may drift by minutes in Doze; acceptable fallback).
   - `MidnightAlarmReceiver` refreshes all widgets, then re-schedules the next midnight (never rely on repeating alarms).
2. **`WorkManager` fallback:** a periodic `WidgetRefreshWorker` every 6 hours plus a one-time check on app start; if the stored "last refresh local date" is not today, refresh and re-arm the midnight alarm. This recovers from OEMs that kill alarms.
3. **System event receivers (`SystemEventsReceiver`):**
   - `BOOT_COMPLETED` (after reboot).
   - `MY_PACKAGE_REPLACED` (after app updates).
   - `TIME_SET` (manual clock change).
   - `TIMEZONE_CHANGED` (travel).
   - Each one refreshes all widgets, re-arms the midnight alarm, and reschedules reminders from the database.
4. **Exact alarm permission change:** listen for `AlarmManager.ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED` (Android 12+) and re-arm with exact alarms once granted.
5. **Data changes:** every create, edit, delete, reset, archive, import, or theme change in Flutter rewrites the widget snapshot and calls `HomeWidget.updateWidget` for every provider; widget-side resets do the same natively.
6. **App resume:** on `AppLifecycleState.resumed`, refresh widgets if the local date changed since the last refresh.
7. **Battery guidance:** in `Settings` -> Widgets, a short note explaining that some OEMs restrict background work, with a button opening the battery optimization settings screen (`ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS`; do not request the exemption permission directly).

### 6.3 Ongoing Countdown Notification (v1.1)
- Per-event opt-in. Scheduled for T-24h (or T-8h) for timed events. Silent channel "Final countdown", ongoing: true, chronometer counting down to the target. Removed at the target time or when the event is edited/deleted. Requires `POST_NOTIFICATIONS` on Android 13+, requested contextually.

### 6.4 Reminders (`flutter_local_notifications`)
- Channels: **Reminders** (default importance) and **Final countdown** (low importance, silent).
- Use `zonedSchedule` with `TZDateTime` in the device's local zone (from `flutter_timezone`), so reminders keep their wall-clock time across DST changes.
- Exactness: `AndroidScheduleMode.exactAllowWhileIdle` when exact alarms are allowed; otherwise `AndroidScheduleMode.inexactAllowWhileIdle`. Check with the plugin's exact-alarm capability / `canScheduleExactAlarms()`. If exact alarms are not allowed and the user has reminders on, show a one-time, dismissible settings row: *"Allow exact alarms so reminders arrive on time"* that opens `ACTION_REQUEST_SCHEDULE_EXACT_ALARM`. Never block saving an event on this.
- `POST_NOTIFICATIONS` (Android 13+): request only the first time the user turns on a reminder (or the final countdown). If denied, keep the reminder setting saved but show "Notifications are off for DayCount" with a link to app notification settings.
- **Reboot rescheduling:** on `BOOT_COMPLETED`, reschedule all pending reminders (plugin boot receiver plus a native pass if needed), because scheduled alarms are cleared on reboot.
- Reschedule an event's reminders whenever it is edited, a repeat rolls over, it is archived/deleted, or the time zone changes.
- Tapping a reminder opens daycount://event/<id>.

---

## 7. Onboarding Flow (Under 10 Seconds, Zero Friction)

**Strict Rules:** Maximum **2 screens**. No sign-up. No paywall. No upfront notification permission dialog. No network.

### Screen 1 — Welcome (3 seconds)
- **Visual:** Crisp animated preview of 2 floating DayCount cards/widgets:
  - *Japan Trip — 14 days left* (calm blue accent)
  - *Serviced Bike — 42 days since* (warm amber accent)
- **Headline:** *"Every date that matters, in one place."*
- **Subcopy:** *"Count down to what's next, or track how long it's been. Free widgets, 100% offline, no account."*
- **Primary CTA:** **"Add your first date"** (opens Screen 2 / Quick-Add immediately)
- **Secondary subtle link:** **"Explore with examples"** (lands on Home with 2 tasteful, 1-tap dismissible sample events: *Weekend Getaway (Until)* and *Started Using DayCount (Since)*).

### Screen 2 — First Event Creation (< 7 seconds)
- Opens the standard **Add Event Sheet** with the Quick-Add preset chips visible at the top (*Exam*, *Trip*, *Birthday*, *Quit Habit*, *Bike Service*, *Job Started*).
- User taps a preset or types a title, picks a date, taps **Save**.
- Lands on **Home Screen** with a subtle, dismissible one-time banner at the bottom: *"Want this on your home screen? Add a free widget →"*

### Contextual Permission Timing
- **Notifications:** Ask ONLY the first time the user turns ON a reminder inside Add/Edit Event. Show a 1-line inline rationale (*"We'll only notify you for reminders you turn on, never marketing."*) right before the Android 13+ `POST_NOTIFICATIONS` prompt.
- **Exact alarms:** Never during onboarding; only via the settings row described in §6.4, and only if the user has reminders and exact alarms are unavailable.
- **Photos:** Android Photo Picker (no media permission prompt).
- **Files:** Storage Access Framework (no storage permission).
- **Calendar / Contacts (v1.1):** Ask ONLY when the user taps *Import from Calendar/Contacts*.

---

## 8. Information Architecture & Screen-by-Screen Specification

### Navigation Structure
Keep navigation ultra-flat (no bloated bottom navigation bar):
- **Primary Screen:** Home (top-right buttons for **Widget Gallery** and **`Settings`**, plus a Material 3 extended **FAB** "New date" bottom-right). Use Flutter's Navigator with named routes; keep it minimal.
- Android system back / predictive back behaves naturally on every screen and sheet.

### Screen 1: Home Screen
- **Header:** Large title *"DayCount"* + layout toggle (List / 2-Column Grid) + Sort menu + Widget Gallery icon + `Settings` icon. Collapses into a Material 3 large top app bar on scroll.
- **Filter Strip (Horizontal Scrollable Chips):** All · Until · Since · [User Categories] · Archived (if any exist).
- **Search:** Search icon expanding into a search field.
- **Pinned Section:** Optional full-width Hero Card(s) for pinned events with larger typography and progress bar.
- **Event List / Grid:**
  - Each card shows: Icon/Emoji badge, Title (max 2 lines, clean word wrap), Target/Start date + repeat icon if recurring, optional Usual-Gap status dot, and right-aligned oversized **tabular numeral** + crisp unit label (DAYS LEFT / DAYS SINCE / TODAY).
- **States:**
  - *Empty State:* Calm icon + *"No dates yet."* + 3 quick-start preset buttons (*+ Add Exam*, *+ Add Trip*, *+ Track Since*).
  - *Search Empty State:* *"No dates match '[query]'"* + Clear Search button.
  - *Loading State:* Only on cold start if the database takes longer than ~150 ms; otherwise render directly.
  - *Error State:* Graceful inline banner if an import/backup fails (never silent failure, never crash).

### Screen 2: Event Detail Screen
- **Insets:** Full visual hero card below the status bar and display cutout (edge-to-edge with correct padding).
- **Giant Interactive Counter:** Centered oversized tabular numeral. **Tapping the numeral** smoothly cycles units (Days -> Weeks/Days -> Months/Days -> Y/M/D -> Business Days -> Live H:M:S -> Percentage when applicable) with a light haptic tick and a subtle pill showing the active unit.
- **Progress Bar (if range/Until):** Visual completion bar + percentage + start/end dates.
- **Since Action Bar (for Since events):** Prominent **"Reset Counter"** button (opens Reset sheet with backdate & note) + **Stats Strip** (Current, Longest, Average Gap, Total Resets) + scrollable **Reset History Timeline**.
- **Info & Actions:** Reminders summary (tap to adjust), Notes section (inline editable), **Share Card** button, **Edit** button, overflow menu (*Pin/Unpin*, *Add widget for this event*, *Archive*, *Delete*).

### Screen 3: Add / Edit Event Sheet
- Presented as a Material 3 modal bottom sheet, full height, draggable, with predictive back support.
- **Top Bar:** Close · *"New Date"* / *"Edit Date"* · Primary **Save** button (enabled as soon as Title is non-empty).
- **Quick-Add Presets Row (New only):** Scrollable chips (*Exam*, *Trip*, *Birthday*, *Job Started*, *Quit Habit*, *Bike Service*).
- **Mode Segmented Button:** Days Until | Days Since (auto-switches based on date unless manually locked).
- **Core Fields (Always visible):**
  1. Title text field (auto-focused on New)
  2. Material 3 date picker (calendar, with text-input toggle) + optional *Include Time* switch (Material time picker, respecting the 12/24-hour system setting)
- **Secondary Fields (Clean grouped sections below):**
  - *Since Flavor* (only when Mode = Since): Milestone / Habit Quit / Maintenance (+ optional Usual Gap in days)
  - *Appearance:* Emoji/Material Symbol + 12 Color Swatches + Optional Photo background
  - *Repeat:* None / Daily / Weekly / Monthly / Yearly / Custom
  - *Reminders (Opt-in):* Off by default; choices for Day-of, D-1, D-3, D-7, D-30 + reminder time
  - *Category & Notes*
  - *Advanced (collapsed expansion tile):* Default display unit, Pin Time Zone, Past-event behavior (Count up / Rollover / Archive), Final-hours countdown notification (v1.1).

### Screen 4: Widget Gallery & Setup Guide
- Live previews (rendered in Flutter to match the native widget design) of the user's actual top event across **Tiny, Small, Wide, and Large** widget layouts, in Light, Dark and Dynamic color.
- **"Add to home screen"** pin button where supported, plus the 3-step manual guide.

### Screen 5: Categories Manager
- Reorder, create, rename, recolor, or delete custom categories (deleting a category reassigns its events to *Uncategorized*; it never deletes events).

### Screen 6: `Settings` & Backup
- **Appearance:** System / Light / True OLED Dark + Dynamic color (Android 12+) + App Accent Color + Card Style (Minimal, Tinted, High-Contrast).
- **Date & Counting Defaults:** Default display unit, Workweek days (for Business Days), Feb 29 leap-year rule (Feb 28 vs Mar 1), first day of week (system default).
- **Notifications:** Reminder defaults, exact-alarm status row (only if relevant), link to system notification settings.
- **Widgets:** Refresh status ("Last widget refresh: today 00:00"), battery optimization note.
- **Backup & Data:** Export JSON, Export CSV, Import JSON, Recently Deleted (30-day trash), note about Android Auto Backup.
- **About & Privacy:** *"100% Offline. No ads. No tracking. No account."* privacy pledge + Version + Open-source licenses page.

---

## 9. Visual Design System

### Material 3 Foundation
- Material 3 (`useMaterial3`: true) with `dynamic_color`'s `DynamicColorBuilder` for Material You on Android 12+. Setting: **Theme source** = *DayCount palette* (default) or *Wallpaper colors*.
- Android 12+ splash screen API via `androidx.core:core-splashscreen` and `Theme.SplashScreen`: centered DayCount mark on the theme background, light and dark variants, dismissed as soon as the first frame is ready.

### Typography
- **Font:** Bundled **Inter** (or Roboto Flex) as an asset; system Roboto as fallback. No runtime font fetching.
- **Display Numerals:** Bold/Heavy with **`FontFeature.tabularFigures()`** so numbers align vertically in lists and never shift horizontally during live ticking.
- **Font scaling:** Respect the Android font scale up to 200%; switch horizontal card layouts to stacked vertical layouts at large scales; never clip.

### Color Palette & Themes
- **Light Theme ("Calm Paper"):** Canvas #F7F7F5, Card Surface #FFFFFF, Primary Text #111113, Secondary Text #6B6B73, Hairline #E6E6E3.
- **Dark Theme ("True OLED"):** Canvas #000000, Card Surface #121214, Elevated Surface #1C1C1F, Primary Text #F5F5F7, Secondary Text #8E8E93, Hairline #26262A.
- **Curated Event Accents (WCAG AA 4.5:1 verified pairs):** Ocean Blue (#0A84FF), Warm Coral (#FF5E4D), Forest Emerald (#22A06B), Amber Gold (#E59500), Indigo (#5E5CE6), Rose (#E64980), Slate Mono (#3A3A40).

### Spacing, Geometry, Motion & Accessibility
- **Spacing:** Strict 4/8 dp grid (16 dp screen horizontal margins, 12 dp card gaps, 16 dp internal card padding).
- **Corner Radii:** 20 dp for cards; 12 dp for buttons/inputs; fully rounded for filter chips; Material 3 shape scale elsewhere.
- **Motion & Haptics:** Subtle emphasized-easing transitions (~300 ms), `HapticFeedback.selectionClick()` on unit cycle/filter tap, `HapticFeedback.mediumImpact()` on save/reset. Respect `MediaQuery.disableAnimations` (Android "Remove animations") and replace motion with simple fades.
- **TalkBack:** Every card exposes a single combined semantics label (e.g., *"Japan Trip, 14 days left, February 12, 2027. Double tap for details."*) and custom semantics actions (*Reset*, *Pin*, *Delete*). Minimum 48×48 dp touch targets.
- **Localization & RTL:** Use Flutter `gen_l10n` with ARB files for all copy, `intl` `DateFormat` for locale-aware dates, and `EdgeInsetsDirectional` / start-end alignment everywhere so RTL languages (Arabic, Urdu, Hebrew) mirror automatically. Use ICU plurals for "1 day" vs "2 days".

---

## 10. UX Micro-Interactions & Deep Links

- **Swipe Actions (List View, `Dismissible` or equivalent):**
  - *Swipe right:* **Pin/Unpin** (Until) or **Quick Reset** (Since); snaps back after acting.
  - *Swipe left:* reveals **Edit**, **Archive**, **Delete** (soft delete to Recently Deleted + 5-second **Undo** snackbar).
- **Long-Press Menu:** Bottom sheet with *Cycle Unit*, *Reset (Since)*, *Pin/Unpin*, *Share Card*, *Add widget for this event*, *Duplicate*, *Edit*, *Archive*, *Delete*.
- **Deep Links (URL Scheme daycount://, declared in the manifest and handled by `app_links`):**
  - daycount://event/<`uuid`> -> opens Event Detail
  - daycount://new?mode=until or daycount://new?mode=since -> opens Add Sheet pre-selected
  - daycount://widgets -> opens Widget Gallery
- Unknown or deleted IDs fall back to Home with a short snackbar ("That date no longer exists").

---

## 11. Data Model, Persistence, Backup & Date-Math Engine

### Core Tables (Drift)
```dart
// Enums stored as text
enum EventMode { until, since }
enum SinceFlavor { milestone, quitHabit, maintenance }
enum DisplayUnit { days, weeksAndDays, monthsAndDays, yearsMonthsDays, businessDays, liveHMS, percentage }
enum RepeatFrequency { none, daily, weekly, monthly, yearly, customDays }
enum PastBehavior { countUp, rollOver, archive }

class EventCategories extends Table {
  TextColumn get id => text()();                 // UUID
  TextColumn get name => text()();
  TextColumn get colorKey => text()();
  TextColumn get icon => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {id};
}

class DayEvents extends Table {
  TextColumn get id => text()();                 // UUID
  TextColumn get title => text()();
  TextColumn get mode => textEnum<EventMode>()();
  TextColumn get sinceFlavor => textEnum<SinceFlavor>().withDefault(const Constant('milestone'))();
  // Store calendar dates as 'YYYY-MM-DD' text and optional minutes-of-day, so floating
  // dates never shift when the device time zone changes. Timed instants also store epoch ms.
  TextColumn get targetDate => text()();
  IntColumn get targetMinutes => integer().nullable()();
  BoolColumn get includesTime => boolean().withDefault(const Constant(false))();
  TextColumn get pinnedTimeZoneId => text().nullable()();   // null = floating local date
  TextColumn get startDate => text().nullable()();          // optional progress start
  IntColumn get usualGapDays => integer().nullable()();     // maintenance cadence
  TextColumn get repeatFrequency => textEnum<RepeatFrequency>().withDefault(const Constant('none'))();
  IntColumn get customRepeatInterval => integer().nullable()();
  TextColumn get pastBehavior => textEnum<PastBehavior>().withDefault(const Constant('countUp'))();
  TextColumn get displayUnit => textEnum<DisplayUnit>().withDefault(const Constant('days'))();
  TextColumn get icon => text()();                          // emoji or Material Symbol name
  BoolColumn get isMaterialSymbol => boolean().withDefault(const Constant(false))();
  TextColumn get colorKey => text()();
  TextColumn get photoPath => text().nullable()();          // app-private file, JPEG <= 1200 px
  TextColumn get notes => text().withDefault(const Constant(''))();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  IntColumn get deletedAt => integer().nullable()();        // epoch ms; non-null = in Recently Deleted
  TextColumn get reminderOffsets => text().withDefault(const Constant('[]'))(); // JSON list of days before
  IntColumn get reminderHour => integer().withDefault(const Constant(9))();
  IntColumn get reminderMinute => integer().withDefault(const Constant(0))();
  TextColumn get categoryId => text().nullable().references(EventCategories, #id)();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

class ResetLogs extends Table {
  TextColumn get id => text()();
  TextColumn get eventId => text().references(DayEvents, #id, onDelete: KeyAction.cascade)();
  IntColumn get resetAt => integer()();                     // epoch ms (supports backdating)
  TextColumn get resetLocalDate => text()();                // 'YYYY-MM-DD' in the zone at reset time
  IntColumn get previousStreakDays => integer()();
  TextColumn get note => text().withDefault(const Constant(''))();
  @override
  Set<Column> get primaryKey => {id};
}

class Settings extends Table {          // simple key/value store
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}
```
Enable foreign keys (PRAGMA foreign_keys = ON) in beforeOpen.

### Migrations
- Start at `schemaVersion` = 1. Every later schema change adds a step in `MigrationStrategy.onUpgrade` (m.addColumn, m.createTable, data transforms) and is covered by a migration test using Drift's schema verification (`drift_dev` schema dump + generated schema snapshots). Never drop and recreate user tables.

### Backup Format & Transport
- JSON backup: { "schemaVersion": 1, "exportedAt": "...", "app": "DayCount", "categories": [...], "events": [...], "resetLogs": [...], "settings": {...}, "photos": {...}? }. Stable UUIDs let merge-imports deduplicate; on conflict keep the record with the newer `updatedAt`.
- Validate imports strictly (supported schema version, field types, date formats); reject corrupt files with a clear message and change nothing.
- Export/import uses `file_picker` (`saveFile` / `pickFiles`), which opens the Storage Access Framework; also offer "Share backup" via `share_plus`.
- CSV export: UTF-8 with BOM so spreadsheets show non-Latin text correctly; escape commas, quotes and newlines per RFC 4180.

### Android Auto Backup (Recommendation: Enable)
- **Enable** `android:allowBackup="true"` with `android:dataExtractionRules` (Android 12+) and `android:fullBackupContent` (older versions) including the SQLite database, settings and photos.
- **Why:** Auto Backup is performed by the Android system into the user's own Google account backup (or device-to-device transfer). The app itself makes no network calls and needs no network permission, and nothing is sent to any DayCount server. It protects users who lose or replace a phone and never exported a file, which directly addresses the "lost years of dates" complaints. Users who disable backup on their device are unaffected, and the explicit JSON export remains the primary, user-controlled backup.
- Mention this in `Settings` -> Backup in one sentence so privacy-conscious users know.

### Pure Deterministic `DateMathEngine` Specification (Dart)
Implement `DateMathEngine` as a **pure, stateless class** whose methods take explicit inputs (now, the event, settings, and the effective tz.Location) and **never call DateTime.now() internally**, so every edge case is deterministically testable. Represent calendar dates with a small `LocalDate` {year, month, day} value type (or a UTC-midnight DateTime used purely as a date container) so arithmetic never crosses a DST boundary accidentally.
1. **Calendar-Day Delta (No 86,400-second division bugs!):** Convert both now and the target to calendar dates in the event's effective time zone, then compute the difference between those dates using UTC-midnight representations (DateTime.utc(y, m, d).difference(...).inDays). This guarantees 23-hour spring-forward and 25-hour fall-back DST days never cause off-by-one errors.
2. **Exact Breakdown (Y/M/D, M/D, W/D):** Compute calendar-aware year/month/day components by walking months with clamped day-of-month, so varying month lengths (28/29/30/31) and leap years are exact.
3. **Business Days:** Count calendar days excluding configured weekend weekdays (O(1) math using full weeks × workdaysPerWeek + remainder loop, so even 50-year ranges compute instantly).
4. **Monthly Repeat Clamping:** Store the original anchor day-of-month; when advancing Jan 31 -> Feb, clamp to Feb 28 (or Feb 29 in a leap year), then return to Mar 31 (never permanently drift to the 28th).
5. **Feb 29 Leap-Year Birthday:** In non-leap years, map to Feb 28 or Mar 1 based on the user setting; in leap years, map back to Feb 29.
6. **Since Stats:** Compute currentStreakDays, longestStreakDays, averageGapDays, and totalResets from the start date + sorted reset logs, so editing or deleting any past reset immediately recalculates accurate stats.
7. **Next Occurrence:** For repeating Until events, return the next occurrence on or after today, honoring time-of-day for timed daily repeats.

---

## 12. Testing Plan & Acceptance Criteria

### Unit Tests — `date_math_engine_test.dart` and `repeat_rule_test.dart`
1. **DST Spring Forward (23-hour day):** Event tomorrow across a US/EU DST spring-forward boundary returns exactly **1 day**, not 0.
2. **DST Fall Back (25-hour day):** Event tomorrow across a DST fall-back boundary returns exactly **1 day**, not 2.
3. **Midnight Boundary:** At 23:59:59 on May 11 for a May 12 event -> **1 day left**; at 00:00:01 on May 12 -> **0 days (Today)**.
4. **Feb 29 Birthday:** Born Feb 29, 2000; evaluated on Feb 20, 2027 (non-leap) -> resolves to Feb 28, 2027 (or Mar 1 per setting); evaluated on Feb 20, 2028 (leap) -> resolves to Feb 29, 2028.
5. **Monthly Repeat Anchor:** Monthly event anchored on Jan 31 -> next occurrences are Feb 28 (non-leap), Mar 31, Apr 30, May 31.
6. **Business Days:** Friday to Monday -> **1 business day** (excluding Sat/Sun); with a Fri/Sat weekend -> **2 business days**.
7. **Pinned Time Zone vs. Floating Local:** A pinned America/New_York event viewed from Asia/Kolkata computes against New York time; a floating local event computes against local midnight.
8. **Backdated & Deleted Reset Log:** Adding a backdated reset or deleting an accidental reset immediately recalculates currentStreakDays, longestStreakDays, and averageGapDays.
9. **Past-Event Behavior:** A one-off Until event the day after Day 0 counts up when set to *count up*, archives when set to *archive*; a yearly event rolls to next year.
10. **Breakdown Units:** e.g., 400 days -> weeks/days, months/days, Y/M/D are consistent and never negative.

### Unit Tests — Backup, Database, Reminders
- **Backup Round-Trip:** Export 10 events + 20 reset logs to JSON -> wipe store -> import JSON -> 100% field equality.
- **Merge Import:** Importing a backup with overlapping UUIDs keeps the newer `updatedAt` and creates no duplicates.
- **Corrupt Import:** Invalid JSON or unknown future `schemaVersion` is rejected and leaves data unchanged.
- **CSV Escaping:** Titles containing commas, quotes, newlines and Hindi/emoji text round-trip.
- **Migration Test:** Upgrade from every previous schema snapshot preserves all rows.
- **Reminder Scheduling:** Computed reminder instants for each offset and time-of-day, including across DST and month/year boundaries; archived/deleted events produce no reminders.
- **Recently Deleted Purge:** Items older than 30 days are purged; newer ones are kept.

### Widget Tests (`test/widgets/`)
- Onboarding shows no permission dialog; "Add your first date" opens the Add sheet with preset chips.
- Creating an event from a preset in ≤ 3 taps lands on Home showing the new card with the correct count.
- Future date auto-selects *Until*; past date auto-selects *Since*; manual override sticks.
- Tapping the big number cycles through all units in order and wraps around.
- Since reset: reset sheet supports backdating and note; snackbar Undo restores the previous state.
- Swipe to delete shows Undo; Undo restores the event.
- Empty state, search-empty state, and import-error banner render correctly.
- Long titles wrap to 2 lines without overflow at 200% font scale; RTL layout mirrors (pump with Locale('ar')).
- Dark/OLED and dynamic color themes build without errors.
- TalkBack semantics labels exist on event cards.

### Native (Kotlin) Tests
- `WidgetRefreshScheduler` computes the next local 00:00:01 correctly across DST changes and time zone changes.
- Day rollover in widget rendering matches the shared Dart fixture cases.
- Glance screenshot tests (optional) for each size breakpoint.

### Integration Tests (`integration_test/app_flow_test.dart`, run on an emulator/device)
- First launch -> onboarding -> create first event -> restart app -> event persists.
- Create Since event -> reset with note -> history shows entry -> edit and delete entry -> stats update.
- Export JSON (mock the SAF picker via a test seam) -> delete all -> import -> data restored.
- Edit an event -> widget snapshot updated (verify the shared data written by `home_widget`).
- Turn on a reminder -> notification permission requested only then; scheduled notification exists (query pending notifications).
- Deep link daycount://event/<id> opens the right detail screen.

### Manual Device Checks
- Widget placed, resized through all breakpoints, reconfigured; count changes at midnight (set device clock forward to test); survives reboot; survives time zone change; survives app update.
- Exact alarms denied: widgets still refresh (possibly a few minutes late) and reminders still arrive.
- Android 8, 12, 13, 14 and the latest version; a tablet/foldable; an aggressive-OEM device if available.

### Feature Acceptance Criteria
- [ ] Cold app launch to interactive Home Screen < **500 ms** on a mid-range device (release build).
- [ ] Creating a new event takes **≤ 3 taps** and **< 10 seconds** from first launch.
- [ ] The merged manifest contains **no network permission**; no analytics, crash, ads, billing, auth or sync SDKs in the dependency tree.
- [ ] No sign-in, account, or cloud feature anywhere; no paid tier, purchase, or upsell anywhere.
- [ ] All widget sizes (tiny, small, wide, large) render cleanly in Light, OLED Dark, and dynamic color without clipping long titles, and honor the configured event, unit and style.
- [ ] Widgets refresh at local midnight without opening the app, and after reboot, app update, clock change and time zone change.
- [ ] Reminders are opt-in and never trigger a permission prompt during onboarding.
- [ ] TalkBack reads every card cleanly; font scale up to 200% causes no overlapping or clipped text.
- [ ] Release build uses R8 shrinking; target download size under **20 MB**.
- [ ] `flutter` `analyze` reports no issues; all unit, widget and integration tests pass.

---

## 13. Milestone Build Order

Execute in this exact sequence, verifying `flutter` `analyze`, tests and a debug build on an emulator at the end of each milestone:
1. **M1 — Foundation & Pure Math:** Create the Flutter project (Android only), set `minSdk` 26 / `targetSdk` 37, add dependencies, set up Drift schema v1 + DAOs + migrations, implement `DateMathEngine`, and pass 100% of the date-math and repeat-rule tests. Audit the merged manifest for network permissions.
2. **M2 — Core UI & CRUD:** Build the Material 3 design system (Light + OLED Dark + dynamic color, splash screen, edge-to-edge), Home Screen (List/Grid, Pinned Hero, Filter Chips, Search), Add/Edit Sheet with Quick-Add Presets, and Event Detail with tap-to-cycle units.
3. **M3 — "Since" Reset Engine, Reminders & Backup:** Implement the Reset sheet (backdating + notes), Reset History timeline + editing/deletion + stats strip, opt-in LocalReminderScheduler (exact-alarm fallback, `POST_NOTIFICATIONS`, reboot rescheduling), Recently Deleted 30-day trash, and JSON/CSV BackupService via SAF; configure Auto Backup rules.
4. **M4 — Widgets, Shortcuts & Deep Links:** Build the Glance widgets (responsive sizes, configuration activity, interactive reset), `home_widget` snapshot sync, midnight `AlarmManager` + `WorkManager` fallback + system receivers, Widget Gallery with pin support, app shortcuts, themed icon, and the daycount:// deep link router.
5. **M5 — Onboarding, Share Cards, Tests & Polish:** Build the 2-screen onboarding, share-card exporter (9:16, 1:1, 16:9), predictive back, widget + integration tests, TalkBack/font-scale/RTL/reduced-motion audit, performance and size check, and prepare the Play listing assets and Data safety answers.

---

## 14. Google Play ASO & Launch Playbook

### Name Collision Note (Flag for Rahul)
Multiple apps named **"DayCount"** already exist on app stores (for example *DayCount: Event Countdown*, and other "DayCount" countdown listings). Before publishing, search Google Play for "DayCount" and check trademark availability. Options:
- Keep **"DayCount: Days Until & Since"** if the name is clear on Google Play, OR
- Pair it with a distinctive brand prefix/variant while keeping high-intent keywords in the title and short description.

### Store Listing
- **Title (≤ 30 chars):** DayCount: Days Until & Since (28 chars)
- **Short description (≤ 80 chars):** Countdown widget & day counter. Days until or since. Free, offline, no ads. (75 chars)
- **Full description (≤ 4,000 chars) outline:**
  1. Opening hook: "Every date that matters, in one place." One sentence on Until and Since.
  2. **Days Until:** exams, trips, birthdays, weddings; repeats yearly/monthly; progress.
  3. **Days Since:** new job, quit a habit, serviced your bike; reset with notes; streak history and stats.
  4. **Home-screen widgets:** resizable, several layouts, next-up list, reset from the widget, updates at midnight.
  5. **Count your way:** days, weeks, months, years, business days, live hours/minutes/seconds.
  6. **Reminders, only if you want them.**
  7. **Your data stays yours:** 100% offline, no account, no ads, export and import JSON/CSV.
  8. **Free forever:** every feature and every widget is free.
  9. Keyword phrases woven in naturally: countdown widget, days until, days since, day counter, event countdown, D-day counter, birthday countdown, exam countdown, days since quit, last time tracker.
- **Category:** Tools (alternative: Productivity). **Tags:** pick the closest available Play tags (e.g., countdown, productivity).
- **Data safety:** "No data collected" and "No data shared". **Ads declaration:** no ads. **App access:** all functionality available without special access.

### Graphics
- **App icon:** Simple calendar/day mark with a bold numeral, adaptive icon with monochrome layer for themed icons.
- **Feature graphic (1024×500):** DayCount wordmark + "Days Until & Since" + two widgets (Japan Trip · 14 days left; Serviced Bike · 42 days since) on a clean light or dark background; no small text.
- **Phone screenshots (6–8, portrait):**
  1. **Hero Widgets:** Android home screen with crisp DayCount widgets in dark and light (*"Your dates, right on your home screen."*).
  2. **Dual Mode:** *Days Until* (Japan Trip · 14d) + *Days Since* (Bike Serviced · 42d) (*"Days Until & Days Since, in one calm app."*).
  3. **Trust Differentiator:** (*"Every widget free. No ads. 100% offline. No sign-up."*).
  4. **Since Reset Log:** Event Detail with streak stats + reset notes (*"Log resets with notes, mileage or milestones."*).
  5. **Flexible Units:** Tap-to-cycle units (Days, Business Days, Live H:M:S).
  6. **Themes:** Material You colors + OLED Dark + photo cards.
  7. **Own Your Data:** JSON/CSV export & 30-day Recently Deleted (*"Your dates stay on your phone. Export anytime."*).
- **Tablet screenshots (optional):** grid or two-pane layouts.

### Review Prompt Timing
- Use the Play In-App Review API (`in_app_review`) **at most once per 120 days**, ONLY after a positive moment (e.g., the user has created ≥ 3 events AND opened the app on ≥ 3 distinct days, right after saving a new event). Never prompt during onboarding, never on launch, and never right after resetting a habit streak.

---

## 15. Deliverables Checklist
- [ ] Flutter Android project with the structure above, pinned dependency versions, and a README with build/release steps.
- [ ] Release AAB signed with an upload key; R8 enabled.
- [ ] Merged-manifest permission audit pasted into the README.
- [ ] All tests passing; manual device checklist results noted.
- [ ] Play listing copy and screenshot plan from §14.
