# StepTrack

StepTrack is a privacy-first Flutter pedometer with a clean feature-first design. It stores history locally, reads the operating system's step-counter sensor, and uses recent motion signals only as a guard against implausible events.

## Run locally

This workspace contains the application source. On a machine with a normal Flutter installation (including Android Studio/Xcode), generate the platform shells once and run it:

```powershell
flutter create --platforms=android,ios --no-pub .
flutter pub get
flutter run
```

Then add the Android and iOS permissions listed in `docs/platform_setup.md`. Test on a physical device: emulators do not supply reliable step-counter data.

## Architecture

- `core/` contains theme, reusable widgets, and formatting utilities.
- `database/` owns Hive persistence and typed models.
- `features/` isolates analytics, home, notifications, sensors, settings, and trends.
- Riverpod owns composition and presentation state; widgets only render and dispatch intent.

The sensor implementation persists the last hardware counter reading. That lets it recover cleanly across app restarts on the same day, handles sensor counter resets, ignores all increments while paused, and rolls records at local midnight while the app is active.

### Important platform note

`TYPE_STEP_COUNTER` and `CMPedometer` are OS-managed sensors, but no Flutter-only implementation can guarantee live Dart execution after a force-stop or on every OEM's battery manager. For continuous Android tracking, ship the foreground-service integration described in `docs/platform_setup.md` and test it on target OEMs. iOS background behaviour is governed by Health/Motion permissions and the OS; the app should reconcile steps when it next launches.
