<p align="center">
  <img src="docs/screenshots/logo.png" alt="DayCount Logo" width="110" height="110" />
</p>

<h1 align="center">DayCount</h1>

<p align="center">
  <strong>Every date that matters, in one place.</strong><br />
  A calm, private Android app for counting days until upcoming events and days since important milestones.
</p>

<p align="center">
  100% Offline &nbsp;·&nbsp; Free Forever &nbsp;·&nbsp; No Ads &nbsp;·&nbsp; No Account Needed
</p>

---

## Screenshots

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/01_countdowns.png" alt="Home screen countdowns" width="220" /><br /><sub><b>Countdowns</b></sub></td>
    <td align="center"><img src="docs/screenshots/02_until.png" alt="Days until" width="220" /><br /><sub><b>Days Until</b></sub></td>
    <td align="center"><img src="docs/screenshots/03_since.png" alt="Days since" width="220" /><br /><sub><b>Days Since</b></sub></td>
    <td align="center"><img src="docs/screenshots/04_widgets.png" alt="Home screen widgets" width="220" /><br /><sub><b>Home Widgets</b></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/05_personalize.png" alt="Personalize cards" width="220" /><br /><sub><b>Personalize</b></sub></td>
    <td align="center"><img src="docs/screenshots/06_reminders.png" alt="Reminders" width="220" /><br /><sub><b>Reminders</b></sub></td>
    <td align="center"><img src="docs/screenshots/07_private.png" alt="Private and offline" width="220" /><br /><sub><b>100% Private</b></sub></td>
    <td align="center"></td>
  </tr>
</table>

---

## What you can do with DayCount

- **Count down to anything** — exams, trips, birthdays, anniversaries, deadlines, or repeating events (daily, weekly, monthly, yearly, or custom).
- **Track days since** — remember when you started a new job, quit a habit, or last serviced your bike, complete with reset history.
- **Make it yours** — customize any card with predefined pastel/dark gradients or build your own 2- or 3-color gradient, and choose from 2,400+ clean icons.
- **Add home-screen widgets** — place **Small**, **Wide**, or **List** widgets right on your phone's home screen in **Minimal**, **Pastel**, **Bold**, or **List** styles. Every widget updates automatically at midnight.
- **Stay organized** — search live by name, note, or category, switch between Grid and List views, pin your favorite date to the top, archive old dates, or recover deleted ones for 30 days.
- **Light & Dark modes** — clean, distraction-free design that looks crisp in both light and dark themes.

## Your privacy comes first

- **100% offline** — DayCount does not connect to the internet at all.
- **No sign-up, no ads, no tracking** — your dates never leave your phone.
- **Easy backups** — export or import your data as a file anytime under **Settings → Backup & data**.

## Support the developer

I built and maintain DayCount on my own. If it helps you keep track of the dates that matter, you can support future updates here:

[**Buy me a coffee**](https://buymeacoffee.com/r2hu1)

## License

DayCount is shared for **personal, private, non-commercial use only**. Commercial use, monetization, resale, or re-uploading to app stores/APK sites is not permitted without written permission from the author. See [LICENSE](LICENSE) for full terms.

---

<details>
<summary><b>For developers (build instructions)</b></summary>

- **Stack:** Flutter 3.50.0, Dart 3.14.0, Drift (SQLite), Riverpod, Kotlin Jetpack Glance widgets
- **Android:** `minSdk` 26, `compileSdk` / `targetSdk` 37, Java 17
- **Network permissions:** `INTERNET` and `ACCESS_NETWORK_STATE` are explicitly stripped via `tools:node="remove"` in `AndroidManifest.xml`.

```bash
flutter pub get
flutter gen-l10n
dart run build_runner build

flutter analyze
flutter test

flutter build apk --release
flutter build appbundle --release
```

</details>
