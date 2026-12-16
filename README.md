# Fleet Companion

A Flutter app (Android + iOS) for fleet drivers: connect to a vehicle through a **custom native plugin** (Pigeon, Kotlin + Swift), see live telemetry, record trips in the background, sync offline-first, and upload incident evidence reliably on bad networks.

The project favours **depth over breadth**: a few hard problems, solved end to end, measured, and explained.

| #   | Problem                                    | Key question                                                                                                                 |
| --- | ------------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------- |
| A   | Trip recording without data loss           | What happens when the app is backgrounded, the screen is off, the OS kills the process, or a permission is revoked mid-trip? |
| B   | Offline-first sync, no duplicates, no loss | Network drops, 5xx / timeouts, client retries, app killed with a non-empty queue                                             |
| C   | Real-time data without jank                | 5 Hz telemetry over platform channels, 1-hour trips with 3,600+ points, low-end devices                                      |
| D   | Resumable evidence upload                  | A 500 MB video drops at 73% – resume from the offset, no duplicate chunks, SHA-256 verified                                  |

## Demo

[Download APK](https://github.com/buitoan2099/fleet-companion/releases/latest) (arm64). It talks to a public mock server on Render's free plan: the first request after ~15 minutes idle takes up to a minute while the server wakes up, and data is wiped when it sleeps.

Test account: `0901234567` / `123456` (public – don't upload real photos or personal data).

| Dashboard                                                                                     | Trip                                                                           | Incident upload                                                                                |
| --------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------- |
| <img src=".github/screenshots/dashboard.png" width="240" alt="Dashboard with live telemetry"> | <img src=".github/screenshots/trip_map.png" width="240" alt="Trip on the map"> | <img src=".github/screenshots/incident_upload.png" width="240" alt="Incident evidence upload"> |

Video – evidence upload resuming after the network drops:

https://github.com/user-attachments/assets/984ba9a6-3011-4b4f-85bc-d9bd2c974d4a

## Tech stack

Flutter 3.47.6 · Dart 3.13.5 · flutter_bloc · get_it + injectable · go_router · freezed · Drift · dio · flutter_map (OpenStreetMap) · fl_chart · fc_native_video_thumbnail · gen-l10n · Pigeon 30 · Kotlin coroutines · Swift concurrency · very_good_analysis

## Getting started

Requirements: Flutter 3.47.6, Xcode (iOS 16+), Android Studio recent enough to sync **AGP 9.1** (`compileSdk 37`), CocoaPods.

```bash
cp .env.example .env              # dev URLs (emulator / simulator)
cp .env.prod.example .env.prod    # prod URL – set API_BASE_URL
flutter pub get
flutter gen-l10n
dart run build_runner build -d
cd ios && pod install && cd ..

flutter run --flavor dev -t lib/main_dev.dart     # dev
flutter run --flavor prod -t lib/main_prod.dart   # prod
```

On a physical device, point the app to the mock server on your machine:

```bash
flutter run --flavor dev -t lib/main_dev.dart --dart-define=API_URL=http://<your-LAN-IP>:8081
```

Server URLs come from `.env` (dev: `API_ANDROID_BASE_URL`, `API_IOS_BASE_URL`) and `.env.prod` (prod: `API_BASE_URL`). Both files are git-ignored and required as assets – copy them from the `*.example` files before building or running tests. They are bundled into the app, so keep URLs only, never secrets. `--dart-define=API_URL=…` overrides the file in both flavors.

### Mock server

```bash
cd mock_server
PORT=8081 dart run bin/server.dart
```

See [`mock_server/README.md`](mock_server/README.md).

### Code generation

| What changed                                          | Command                                                                             |
| ----------------------------------------------------- | ----------------------------------------------------------------------------------- |
| freezed / json / injectable / Drift annotations       | `dart run build_runner build -d`                                                    |
| `lib/l10n/*.arb`                                      | `flutter gen-l10n`                                                                  |
| `packages/vehicle_link/pigeons/vehicle_link_api.dart` | `cd packages/vehicle_link && dart run pigeon --input pigeons/vehicle_link_api.dart` |
| Added / removed a Swift file in the plugin            | `cd ios && pod install`                                                             |

## Architecture

Clean Architecture "lite", feature-first. BLoC/Cubit act as view models; the native plugin is just another data source.

```
lib/app/        composition root: bootstrap, DI, router, flavor config (nothing imports app/)
lib/features/   screens only – one folder per screen (page, widgets, Cubit/Bloc); no domain/data
lib/modules/    business modules – domain (pure Dart) + data, no UI; public API = modules/<m>/<m>.dart
lib/shared/     infrastructure with Flutter: error mappers, extensions, navigation, preferences (theme/locale AppCubit), storage, theme, UI kit
lib/core/       pure Dart: Result / Failure
packages/vehicle_link/   native plugin (Pigeon) – Kotlin + Swift
mock_server/             Dart shelf server for local development
rules/                   rules for AI coding agents (see below)
```

- Dependencies: `app` → everything; `features` → `shared`, `core`, module barrels; `modules/*/domain` → `core` only; module ↔ module one way (`auth ← vehicle ← location ← trip ← alert · evidence ← sync`). Enforced by `test/architecture_test.dart`.
- Exceptions never leave the data layer: Dio / platform exceptions are mapped to a sealed `Failure` and returned as `Result<T>` (`Ok` / `Err`). `Failure.isRetryable` marks which failures are safe to retry.
- UI strings come from ARB files (vi + en); the domain never holds user-facing text.

### Native plugin `vehicle_link`

```
Dart  VehicleLinkClient ──HostApi (Pigeon)──────► Kotlin / Swift VehicleLinkPlugin
                         ◄──FlutterApi────────────   ├─ VehicleSource ─ SimulatorSource
                            connection / trip status  └─ TripRecorder ─ TripJournal (file per trip)
                         ◄──EventChannel──────────      Android: foreground service
                            telemetry 5 Hz, GPS points  iOS: background location + Live Activity
```

- Type-safe channel generated by Pigeon from a single definition file: host methods, callbacks and two EventChannels (telemetry, track points).
- Trips are recorded natively into an append-only journal (one line per point, CRC-checked), so recording survives backgrounding, screen off and process death; Dart catches up with `readTrackPoints(afterSeq)` and imports into Drift. Interrupted trips can be resumed with the same id; interrupted time is excluded from the duration.
- Kotlin: `suspend` host methods on a plugin-scoped `CoroutineScope(SupervisorJob() + Dispatchers.Main)`, cancelled on detach; `CancellationException` is always rethrown.
- Swift: `async throws` host methods, `@MainActor` callbacks.
- Native errors use stable codes (`NOT_CONNECTED`, `NOT_SUPPORTED`, `PERMISSION_DENIED`, `GPS_OFF`, `TRIP_ACTIVE`, …) mapped to `Failure` types in the app.
- The simulator produces deterministic telemetry (city / highway / incident) whose fields map 1:1 to OBD-II PIDs (SAE J1979: `0x0D` speed, `0x0C` RPM, `0x2F` fuel level, `0x05` coolant) and DTCs (SAE J2012, e.g. `P0301`), so a real BLE ELM327 source can replace it behind the same interface.

Details: [`packages/vehicle_link/README.md`](packages/vehicle_link/README.md).

## Testing

```bash
flutter analyze
flutter test                                   # app
cd packages/vehicle_link && flutter test       # plugin: client (mocktail) + channel-level tests
```

Channel-level tests feed the exact bytes native code would return (success, `[code, message, details]` errors, missing handler) to verify the generated Pigeon code without a device.

## Working with AI coding agents

All agent rules live in [`rules/`](rules/README.md), split into layers: global → project → module (→ workflow skills in `.claude/skills/`). `AGENTS.md` and `CLAUDE.md` at the root and in `packages/vehicle_link/` are thin entry points that point there.

New to the project? With Claude Code, run **`/onboard`** – it reads the README, rules, code layout and git history, checks your toolchain, walks one real request through every layer, and suggests first tasks. Other skills: `/verify` (generate, analyze, test), `/gen` (code generation).

## Pinned versions

`freezed 4.0.1` + `analyzer 13.3.0` are pinned so `bloc_test` works with the `test_api` version locked by `flutter_test`. Do not upgrade them before upgrading Flutter.

More setup notes: [`SETUP.md`](SETUP.md).
