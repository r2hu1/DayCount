# DayCount: Days Until & Since

*Every date that matters, in one place.*

A calm, ultra-fast, **100% offline**, ad-free, account-free Android day counter built with **Flutter**, **Drift**, **Riverpod**, and native **Kotlin Jetpack Glance** home-screen widgets.

## Features
- **Days Until & Since:** Track upcoming countdowns, milestones, repeating dates (daily, weekly, monthly, yearly, custom), and maintenance counters with reset logs.
- **Custom Appearance:** 10 predefined gradients and a 2/3-stop custom gradient maker with angle control and automatic light/dark text contrast.
- **Full Lucide Icon Picker:** Browse and search all 2,400+ Lucide icons by category with recent history and pastel background swatches.
- **Home-Screen Widgets (Jetpack Glance):**
  - Separate per-event widgets in **Small** (`2×2`), **Wide** (`4×2` with progress bar for Until events), and **List** (`4×3+`).
  - Styles: **Minimal**, **Pastel** (soft corner blob), **Bold** (solid accent fill), and **List**, with **Auto**, **Mint**, **Lavender**, **Yellow**, **Peach**, **Rose**, **Lilac**, **Sage**, **Sky**, and **Mono** accents.
  - True **Geist SemiBold** numerals rendered via bitmap cache, automatic light/dark system theme support, and reliable midnight refreshes.
- **Privacy & Data Control:**
  - **100% Offline:** `INTERNET` and `ACCESS_NETWORK_STATE` are explicitly stripped in `AndroidManifest.xml` via `tools:node="remove"`.
  - **Archive & Trash:** Hide events under **Settings → Backup & data → Archived** or recover deleted events for 30 days in **Recently deleted**.
  - **Local Backups:** Export/import JSON backups and export UTF-8 CSV spreadsheets via the Android Storage Access Framework (SAF).
- **Support Development:** Optional Buy Me a Coffee link under **Settings → About** (`https://buymeacoffee.com/r2hu1`).

## Non-Negotiable Principles
- **Free Forever:** Unlimited events and every widget size/style are free. No billing, no ads, no upsells.
- **Zero Accounts / Tracking:** All data stays on-device in SQLite (Drift).
- **Reliable Widgets:** Native Kotlin `AlarmManager` (local `00:00:01`) + `WorkManager` 6-hour fallback + `BOOT_COMPLETED`, `MY_PACKAGE_REPLACED`, `TIME_SET`, `TIMEZONE_CHANGED`, and exact-alarm-permission-change receivers.

## Environment & Versions
- **Flutter:** 3.50.0 (channel stable)
- **Dart:** 3.14.0
- **Android `minSdk`:** 26 (Android 8.0)
- **Android `compileSdk` / `targetSdk`:** 37 (Android 17)
- **Java:** 17

## Getting Started
```bash
# Resolve dependencies & generate Drift / l10n code
flutter pub get
flutter gen-l10n
dart run build_runner build

# Static analysis & tests
flutter analyze
flutter test

# Debug & release builds
flutter build apk --debug
flutter build apk --release
flutter build appbundle --release
```

## Merged Manifest Permission Audit
After running a build, inspect:
- `build/app/intermediates/merged_manifests/debug/processDebugManifest/AndroidManifest.xml` (or `release`)

Expected permissions:
- `android.permission.SCHEDULE_EXACT_ALARM`
- `android.permission.POST_NOTIFICATIONS`
- `android.permission.RECEIVE_BOOT_COMPLETED`
- No `INTERNET` or `ACCESS_NETWORK_STATE` permission.

## License
Personal, non-commercial use only. Commercial use, monetization, resale, or redistribution for earning/profit is strictly prohibited without explicit written permission from the author. See [LICENSE](LICENSE) for full terms.
