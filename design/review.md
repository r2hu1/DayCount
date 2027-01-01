# Reference UI Redesign Review (`redesign/reference-ui`)

## Material Widget Audit (After)
- **Zero** `AppBar`, `FloatingActionButton`, `Chip`, `Switch`, `Slider`, `Card`, `ElevatedButton`, `FilledButton`, `OutlinedButton`, `TextButton`, `ListTile`, `NavigationBar`, `TabBar`, `InkWell`, or Material `Icons.*` in visible UI screens.
- `MaterialApp`, `Scaffold`, `TextField` (borderless), `DropdownButton` (minimal inline), `showModalBottomSheet` (custom styled, dim scrim, no shadow), `AlertDialog` (custom styled), and `showDatePicker` remain strictly as Flutter framework plumbing.
- `NoSplash.splashFactory` with transparent highlight/splash/hover colors eliminates all Material ripples.

## Ban-List Checklist (§4)
- **#1 No visible Material components:** PASS (custom `RefTopBar`, `PrimaryPillButton`, `CircleIconButton`, `RefTextTabs`, `PillSegmentedFilter`, `RefToggle`, `RefCard`, `PressableScale`).
- **#2 No ripple:** PASS (`NoSplash.splashFactory` + custom scale/opacity press state).
- **#3 No dynamic color:** PASS (fixed Reference UI palette; `DynamicColorBuilder` removed).
- **#4 Lucide icons only:** PASS (`lucide_icons_flutter`).
- **#5 Zero shadows:** PASS.
- **#6/#7 Mesh gradient ONLY on hero:** PASS (`HeroMeshContainer` used only on Home hero card, Share card preview, Widget Gallery wide preview, and Onboarding hero previews).
- **#8 Opaque surfaces:** PASS.
- **#9 Zero emoji UI icons:** PASS.
- **#10/#11 Pastels only in hero mesh & avatars:** PASS.
- **#13 Geist font bundled offline:** PASS (`assets/fonts/Geist.ttf` & `android/app/src/main/res/font/geist.ttf`).
- **#15 Distinct structure:** PASS (mesh hero, 2-col grid with rings, black Today/milestone card, white row cards, 3 `cardMuted` stat tiles).
- **#21 Exact copy & sentence case:** PASS.

## Logic Preservation
No changes to `DateMathEngine`, Drift schema/DAOs, `BackupService`, `LocalReminderScheduler`, or `WidgetRefreshScheduler`.
