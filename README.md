# DayCount: Days Until & Since

*Every date that matters, in one place.*

A calm, ultra-fast, **100% offline**, ad-free, account-free Android day counter built with **Flutter**, **Drift**, **Riverpod**, and native **Kotlin Jetpack Glance** home-screen widgets.

## Non-Negotiable Principles
- **Everything Free Forever:** Unlimited events and every home-screen widget size/style are free. No billing, no ads, no upsells.
- **100% Offline:** No network permission (`INTERNET` and `ACCESS_NETWORK_STATE` are explicitly stripped in `AndroidManifest.xml` with `tools:node="remove"`).
- **No Accounts / Auth:** All data stays on-device in SQLite (Drift), with local JSON/CSV export & import via SAF and Android Auto Backup enabled.
- **Reliable Widgets:** Native Kotlin `AlarmManager` (local `00:00:01`) + `WorkManager` 6-hour fallback + `BOOT_COMPLETED`, `MY_PACKAGE_REPLACED`, `TIME_SET`, `TIMEZONE_CHANGED`, and exact-alarm-permission-change receivers.

## Environment & Versions
- **Flutter:** 3.50.0 (channel stable)
- **Dart:** 3.14.0
- **Android `minSdk`:** 26 (Android 8.0)
- **Android `compileSdk` / `targetSdk`:** 37 (Android 17)
- **Java:** 17

## Common Commands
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
