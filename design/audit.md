# DayCount Audit (Before `redesign/reference-ui`)

## Branch
- Working branch: `redesign/reference-ui` (branched off `main` at `f0b7972`).

## Screen & Surface Inventory
1. Onboarding (5 screens)
2. Home (list & grid, empty state, sort sheet, long-press sheet)
3. Event Detail (Until hero, Since hero, unit cycling, reset history, share card)
4. Add / Edit Sheet (presets, mode tabs, date picker, options)
5. Reset Sheet
6. Categories Manager
7. Settings & Backup/Export
8. Recently Deleted
9. Widget Gallery
10. Native Android Jetpack Glance Widgets (`DayCountWidget.kt`)

## Material Widget Inventory (To Replace With Custom Reference Components)
- `AppBar` / `SliverAppBar` — `home_screen.dart`, `event_detail_screen.dart`, `settings_screen.dart`, `category_manager_screen.dart`, `recently_deleted_screen.dart`, `widget_gallery_screen.dart`
- `FilledButton` / `OutlinedButton` / `TextButton` — `tear_off_components.dart`, `home_screen.dart`, `event_detail_screen.dart`, `add_edit_event_sheet.dart`, `onboarding_screen.dart`, `settings_screen.dart`
- `ListTile` / `SwitchListTile` — `home_screen.dart`, `settings_screen.dart`, `add_edit_event_sheet.dart`
- `InkWell` (ripples) — replaced with `PressableScale` (`GestureDetector`, zero ripple, scale 0.97–0.98, 120 ms)
- `DynamicColorBuilder` — disabled; fixed Reference UI palette only
- `Icons.*` hits in `app_icons.dart` are `LucideIcons.*` (already zero Material Icons!)

## Plan
1. Bundle **Geist** variable font (`assets/fonts/Geist.ttf`, `android/app/src/main/res/font/geist.ttf`).
2. Replace design tokens with Reference UI palette (`#F5F4F7` canvas, `#FFFFFF` card, `#141316` black pill/achieved card, `#7A7A7C` secondary, `#AEB0B4` tertiary unit, pastel hero mesh ONLY on hero card, pastel avatars).
3. Build custom no-Material component kit (`PressableScale`, `PrimaryPillButton`, `CircleIconButton`, `RefTopBar`, `RefTextTabs`, `RefToggle`, `TickProgressBar`, `RingProgress`, `ThinProgressBar`, `SparklineChart`, `PastelAvatar`, `RefSnackbar`).
4. Rebuild Home ("Pockets" layout), Event Detail ("Cash flow" / "Wealth" layout), Add/Edit ("Split a bill" layout with pastel preset avatars + centered live preview), Settings, Categories, Trash, Widget Gallery, 5-screen Onboarding, and Glance widgets.
5. Keep all business logic, Drift schema, `DateMathEngine`, `BackupService`, `LocalReminderScheduler`, and widget refresh pipeline untouched.
