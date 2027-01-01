# DayCount UI/UX Audit (Before "Tear-off" Redesign)

## 1. Screen & Surface Inventory
1. **Onboarding** (`lib/features/onboarding/onboarding_screen.dart`) — currently 1 screen only (missing 5-screen flow).
2. **Home (List & Grid)** (`lib/features/home/home_screen.dart`, `event_card.dart`) — large app bar, chips, hero cards, boxed list cards, standard FAB.
3. **Event Detail** (`lib/features/event_detail/event_detail_screen.dart`) — gradient hero card, stats tiles, reset history, info card.
4. **Add / Edit Sheet** (`lib/features/event_editor/add_edit_event_sheet.dart`) — presets, segmented button, fields, chips.
5. **Reset Sheet** (`lib/features/event_detail/reset_sheet.dart`) — date picker + note input.
6. **Share Card Sheet** (`lib/features/event_detail/share_card_sheet.dart`) — gradient card preview + PNG export.
7. **Categories** (`lib/features/categories/category_manager_screen.dart`) — cards + dialog.
8. **Settings** (`lib/features/settings/settings_screen.dart`) — grouped cards (missing True Black OLED toggle).
9. **Recently Deleted** (`lib/features/settings/recently_deleted_screen.dart`) — card list.
10. **Widget Gallery** (`lib/features/widget_gallery/widget_gallery_screen.dart`) — stacked static previews.
11. **Home-Screen Widgets** (`android/app/src/main/kotlin/com/voyzer/daycount/widgets/DayCountWidget.kt`) — Glance responsive widget (Tiny, Small, Wide, Large).

## 2. Hardcoded Styling Counts
| Pattern | Files | Notable Counts |
|---|---|---|
| `Color(0x` | 4 | `daycount_theme.dart` (50), `onboarding_screen.dart` (2), `event_card.dart` (1), `widget_gallery_screen.dart` (1) |
| `Colors.` | 7 | `daycount_theme.dart` (37), `event_card.dart` (16), `event_detail_screen.dart` (12), `share_card_sheet.dart` (7), `onboarding_screen.dart` (3), `app.dart` (2), `add_edit_event_sheet.dart` (1) |
| `fontSize:` | 7 | `widget_gallery_screen.dart` (6), `event_detail_screen.dart` (5), `share_card_sheet.dart` (5), `onboarding_screen.dart` (3), `event_card.dart` (3), `daycount_theme.dart` (3), `home_screen.dart` (1) |
| `BorderRadius` | 10 | 32 total hits across cards, sheets, dialogs, buttons |
| `BoxShadow` | 1 | `onboarding_screen.dart` (1) |
| `LinearGradient` | 3 | `event_card.dart` (1), `event_detail_screen.dart` (1), `share_card_sheet.dart` (1) |
| `EdgeInsets` | 12 | 38 total hits using literal numbers instead of spacing tokens |
| `elevation:` | 1 | `daycount_theme.dart` (4) |

## 3. AI Slop Ban-List Inventory (§2)
- **#1 Gradients:** `LinearGradient` used on `event_detail_screen.dart` hero card and `share_card_sheet.dart` card. *(Will replace with flat Paper/Ink surfaces + restrained event accent rule/mark.)*
- **#4/#5 Shadows:** `BoxShadow` on onboarding preview cards. *(Will remove; flat tonal surfaces + 1 dp hairlines.)*
- **#6 Boxed everything:** Every list item, stat tile, setting group, and info row wrapped in rounded bordered `Card`. *(Will replace unpinned list rows, settings, details, and reset history with flat hairline-separated rows.)*
- **#9 Default typography:** Using system font with no committed display/UI pairing. *(Will bundle **Fraunces** + **Schibsted Grotesk** under `assets/fonts/` and `res/font/`.)*
- **#10 Weak type contrast:** Similar small sizes (10, 12.5, 13, 13.5, 14, 15, 16). *(Will enforce the exact Tear-off scale: 96/56/48/36/32/22/17/16/15/14/12/11.)*
- **#13 Rainbow accents:** 12 bright iOS-like hues (`#0A84FF`, `#FF5E4D`, `#E64980`, `#7C3AED`). *(Will replace with the 8 muted ink-like accents: Ink, Vermilion, Pine, Ink blue, Ochre, Plum, Slate, Clay.)*
- **#16 Off-scale spacing:** Literal `6, 10, 14, 18, 22, 28` throughout. *(Will enforce 4/8 dp tokens in `AppSpacing`.)*
- **#19 Default FAB:** Standard `FloatingActionButton.extended`. *(Will replace with crisp ink-filled button, radius 12, height 52, hides on scroll down.)*
- **#21 Onboarding:** Only 1 screen. *(Will replace with the 5-screen custom-painted Tear-off onboarding flow.)*

## 4. What Is Good & Will Be Kept
- Pure deterministic `DateMathEngine`, Drift SQLite v1 schema, Riverpod providers, `BackupService`, `LocalReminderScheduler`, `WidgetSyncService`, and native Kotlin Glance refresh pipeline — **all untouched**.
- `lucide_icons_flutter` — crisp, uniform single-weight stroke vector icons with zero emojis (user explicitly requested removing all emojis). Note: will maintain one consistent family/weight across all UI icons!
- Strict offline policy (`tools:node="remove"` for `INTERNET` and `ACCESS_NETWORK_STATE`).
