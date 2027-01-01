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

### Build, Test & Install (Makefile)

From the repo root (run `make` to see all targets):

```bash
make ci               # pub get, analyze, and test
make android-apk      # build release APK -> app/build/app/outputs/flutter-apk/nz-travel-release.apk
make android-build    # run ci checks and build release APK
make android-run      # run on a connected device/emulator
make android-install  # build APK and install onto a connected Android device
```

Pass `BUILD_MODE=debug` for a faster debug build (e.g. `make android-apk BUILD_MODE=debug`) or `DEVICE_ID=<id>` to target a specific device.

To sideload manually, host or copy `app/build/app/outputs/flutter-apk/nz-travel-release.apk` to your Android device (or run `adb install app/build/app/outputs/flutter-apk/nz-travel-release.apk`).
