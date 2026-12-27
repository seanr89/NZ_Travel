# NZ_Travel

Travel links, itinerary guide, and offline-first Android app for the **NZ North Island One-Way Road Trip (24–31 Jan 2027)**.

## Contents

- `index.html` — Single-file interactive web itinerary (route, driving schedule, stays, trail closures, and activities).
- `app/` — Offline-first **Flutter** Android app bundling the itinerary locally with completion checkmarks persisted on-device.

## Flutter Android App (`app/`)

### Features

- **100% offline-first:** All itinerary sections, alerts, stays, benchmarks, and activities are bundled in `app/assets/data/itinerary.json` — no backend, login, or internet required.
- **Unified hub & activity filtering:** Filter across Route, Stays & Alerts, and Activities by hub (`Auckland`, `Coromandel`, `Tauranga`, `Rotorua`, `Napier`, `Martinborough`) and filter Activities by type (`Hikes`, `Wineries`, `Breweries`, `Attractions`).
- **Completion tracking:** Check off days, logistics reminders, confirmed stay check-ins, and activities. Progress counts persist locally via `shared_preferences` across app restarts.
- **External booking links:** Opens saved Booking.com, Bookabach, Airbnb, and Vrbo links in your device browser when connectivity is available.

### Prerequisites

- Flutter SDK (with Android toolchain configured)
- Android SDK & an Android device (USB debugging enabled) or emulator

### Run Locally

```bash
cd app
flutter pub get
flutter run
```

### Build & Install Local APK

```bash
cd app
flutter build apk --release
```

Install on a connected Android device via USB:

```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

(Or copy `app/build/app/outputs/flutter-apk/app-release.apk` directly to your phone to sideload. For a faster debug build, use `flutter build apk --debug`.)

### Analyze & Test

```bash
cd app
flutter analyze
flutter test
```
