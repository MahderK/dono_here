# DonoHere

An app (`dono_here`) that helps blood donation services and donors coordinate and request donations so that the process is more efficient and accessible.

## Features

- **Authentication & session persistence (Story 1):** Firebase Auth (Email/Password) + Firestore `users`, with local session restore via `SharedPreferencesSessionStore`.
- **Donor profile & device location (Story 2, F2):** Blood type, Addis Ababa area, availability/visibility toggles, optional last donation date, and **"Use my current location"** (`ACCESS_COARSE_LOCATION` only, rounded to ~1 km, distinct messages & recovery actions for every permission outcome).
- **Create & track blood requests (Story 3):** Post blood requests with validation, view **My Requests**, and inspect details.
- **Nearby donors & ranked suggestions (Stories 4 & 7):** Pure-Dart REST matching service (`tools/matching_server.dart`) ranking compatible, available, visible donors by exact compatibility, same area, and haversine distance, with typed errors and retry UI.
- **Matching open requests & offline cache (Story 5):** Donors see open requests matching their blood type; Drift SQLite (`dono_here_cache`) caches requests and donor profiles behind `CachedBloodRequestRepository` / `CachedDonorRepository`, plus Firestore offline persistence.
- **Respond & fulfill (Stories 6 & 8):** Eligible donors respond to requests once (`requestResponses`); requesters mark their own requests fulfilled.
- **AI Request Assist (F3):** On-device outreach message drafter on Request Detail with explicit consent dialog, disclosure line, output validation, and editable preview (never auto-sent or saved without confirmation). See `AI_FEATURE.md`.
- **Accessible states:** Shared `LoadingStateView`, `ErrorStateView` (with Retry), and `EmptyStateView` across data-backed screens with `Semantics` announcements.

## Architecture

```mermaid
flowchart TD
  UI["Features / Screens (lib/features/*)"] --> Providers["Riverpod Providers (lib/core/providers/*)"]
  Providers --> Domain["Domain Interfaces & Freezed Models (lib/domain/*)"]
  Domain --> Auth["FirebaseAuthRepository + SessionStore (shared_preferences)"]
  Domain --> FS["Firestore Repositories (users, donorProfiles, bloodRequests, requestResponses)"]
  Domain --> Cache["Cached*Repository Decorators (Drift SQLite: dono_here_cache)"]
  Cache --> FS
  Domain --> REST["RestMatchingRepository -> tools/matching_server.dart"]
  Providers --> Loc["LocationService -> GeolocatorLocationService (coarse GPS)"]
  Providers --> AI["AiAssistService -> TemplateAiAssistService (on-device)"]
```

> **Note:** On `main`, the final release flavours (`F8`) and screenshots are tracked in `RELEASE.md` and `MILESTONE.md`.


## Prerequisites

- **Flutter 3.47.7** (course toolchain, which bundles **Dart 3.13.5**)
  - `pubspec.yaml` specifies `sdk: ^3.13.5` and `flutter: ">=3.47.7 <3.48.0"`.
  - Verify your toolchain before starting:
    ```bash
    flutter --version
    flutter doctor
    ```
- **Platform requirements**
  - **Android:** Android Studio with Android SDK, Java 17 (configured in `android/app/build.gradle.kts`), and an Android Emulator or physical device with USB debugging enabled.
  - **iOS (macOS only):** Xcode, CocoaPods (`sudo gem install cocoapods`), and an iOS Simulator or physical iOS device.
- **Emulator / device networking notes**
  - **Android Emulator:** Reach a service running on your host machine at `http://10.0.2.2:<port>` (not `localhost`).
  - **iOS Simulator / Desktop:** Reach a service running on your host machine at `http://localhost:<port>`.
  - **Physical device:** Use your machine's LAN IP or a deployed HTTPS URL.

## Quick Start (Clone to Verify)

Run these commands in order from a clean directory:

```bash
git clone https://github.com/MahderK/dono_here.git
cd dono_here
flutter pub get
flutter analyze --fatal-infos
flutter test
```

> If you modify any `@freezed` models in `lib/domain/models/` or `lib/features/`, regenerate code with:
> ```bash
> dart run build_runner build --delete-conflicting-outputs
> ```

## Running the App (Android / iOS) & Demo Path

1. Start an Android Emulator, iOS Simulator, or connect a physical device, and confirm Flutter sees it:
   ```bash
   flutter devices
   ```
2. Launch the app:
   ```bash
   flutter run
   ```
   To target a specific device from `flutter devices`:
   ```bash
   flutter run -d <device-id>
   ```

### Demo / Test Accounts

`lib/main.dart` wires Firebase Auth + Cloud Firestore, the Drift local cache, and the REST matching service. `lib/core/providers/repository_providers.dart` defaults to seeded in-memory repositories (`SeedData.sample()`) so unit/widget tests run without Firebase, and `main.dart` overrides the remote sources at startup.

The accounts below (`password123`) exist **only in the in-memory seed data used by unit/widget tests** (`SeedData.sample()`). They are not Firebase Auth users, so they cannot sign in to the running app, which uses `FirebaseAuthRepository`.

| Role | Email (test seed only) | Password | Details |
|---|---|---|---|
| **Requester** | `ada@example.com` | `password123` | Ada Tesfaye (`+251911000001`) |
| **Donor** | `birhanu@example.com` | `password123` | Birhanu Kassa — Blood type `O+`, Bole |
| **Donor** | `chaltu@example.com` | `password123` | Chaltu Girma — Blood type `A+`, Piassa |

To use the running app, toggle to **Register** on the Sign In screen to create a real Firebase Auth account (requester or donor). If you want repeatable demo logins, create those accounts in the Firebase Console (or the Auth emulator) instead; Firestore starts with no `users` documents until accounts register.

## Firebase Setup (Auth + Cloud Firestore)

This project uses only free-tier Firebase services (Spark plan, no payment card required):
- **Authentication:** Email/Password sign-in
- **Cloud Firestore:** collections `users`, `donorProfiles`, `bloodRequests`, and `requestResponses`

> Never commit service-account keys (`*firebase-adminsdk*.json`, `service-account*.json`), keystores, or personal credentials.

1. Install the Firebase CLI and FlutterFire CLI:
   ```bash
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   ```
2. Log in and select or create a Spark-plan Firebase project (replace `<your-firebase-project-id>`):
   ```bash
   firebase login
   firebase use --add <your-firebase-project-id>
   ```
3. In the Firebase Console, go to **Authentication -> Sign-in method** and enable **Email/Password**.
4. Generate the FlutterFire configuration for Android and iOS:
   ```bash
   flutterfire configure --project=<your-firebase-project-id> --platforms=android,ios
   ```
   This generates `lib/firebase_options.dart`, `android/app/google-services.json`, and `ios/Runner/GoogleServiceInfo.plist`.
5. Deploy Firestore security rules and composite indexes from the repository root (requires `firebase.json`, `firestore.rules`, and `firestore.indexes.json`):
   ```bash
   firebase deploy --only firestore:rules,firestore:indexes
   ```
### Android flavours

`android/app/build.gradle.kts` defines `flavorDimensions += "environment"` with two flavours:

| Flavour | Application ID | Launcher name | Firebase | REST matching API |
|---|---|---|---|---|
| `development` | `com.donohere.app.dev` | `DonoHere (dev)` | Auth/Firestore emulators (`10.0.2.2:9099`, `10.0.2.2:8080`) | `http://10.0.2.2:8081` |
| `production` | `com.donohere.app` | `DonoHere` | real Firebase project `dono-here-8e9dc` | `--dart-define=MATCHING_API_BASE_URL=https://<deployed-service>` (required — fails closed if missing) |

Each flavour has its own `google-services.json` (`android/app/src/development/`, `android/app/src/production/`) and its own icon/splash resources (`flutter_launcher_icons-*.yaml`, `flutter_native_splash-*.yaml`). `lib/firebase_options.dart` picks the Android `appId` matching `AppConfig.flavour`.

### Firebase Emulator Suite (development flavour / integration tests)

The `development` flavour (or `USE_FIREBASE_EMULATOR=true`) switches `lib/main.dart` to the local Auth and Firestore emulators via `AppConfig` without touching production data:

```bash
# Terminal 1 — Auth emulator (9099) + Firestore emulator (8080)
# firebase.json pins the emulator host to 0.0.0.0 so a physical phone on the
# same LAN can reach it; keep --only to avoid starting unused emulators.
firebase emulators:start --only auth,firestore

# Terminal 2 — bundled REST matching service on 8081 (avoids the 8080 clash)
dart run tools/matching_server.dart --port 8081

# Terminal 3 — Android emulator (development flavour)
flutter run --flavor development --dart-define=FLAVOUR=development
```

- **Host:** emulator host/ports are configured in `firebase.json` (`0.0.0.0:9099` for Auth, `0.0.0.0:8080` for Firestore). In the app, `FIREBASE_EMULATOR_HOST` defaults to `10.0.2.2` (Android emulator). Use `localhost` on iOS Simulator / desktop, or your machine's LAN IP on a physical phone.
- **Ports:** `FIREBASE_AUTH_EMULATOR_PORT` (default `9099`) and `FIREBASE_FIRESTORE_EMULATOR_PORT` (default `8080`) can be overridden if those ports are busy.
- **Matching API:** `AppConfig.matchingApiBaseUrl` defaults to `http://<FIREBASE_EMULATOR_HOST>:8081` for `development` (the Firestore emulator uses 8080); `MATCHING_API_BASE_URL` always takes precedence. Integration tests can pass the same `--dart-define` flags.

## Matching Service (REST) Setup

A runnable matching service is included in this repository under `tools/`:

- `tools/matching_server.dart` — pure Dart HTTP server (no extra packages or credentials required)
- `tools/matching_service.dart` — blood-type compatibility and rank scoring
- `tools/matching_donors.json` — sample donor records (seeded from `SeedData.sample()`, plus extra compatible/incompatible and unavailable donors)

### 1. Start the service

From the repository root, run:

```bash
dart run tools/matching_server.dart --port 8080
```

Optional flags: `--host <address>` (default `0.0.0.0`), `--donors <path>`, `--help`.
Verify it is listening with:

```bash
curl http://localhost:8080/health
# {"status":"ok","service":"dono-here-matching","donors":7}
```

### 2. Endpoint contract (`POST /v1/matching/donors`)

`RestMatchingRepository` (`lib/data/repositories/rest_matching_repository.dart`) posts the request JSON defined in `lib/data/matching_api/matching_donors_request_dto.dart` and expects `{"matches": [...]}` where each match has `donor`, `compatibility`, `distanceKm`, `sameArea`, and `rankScore`, ordered best match first. Errors use `{"error": {"code": "...", "message": "..."}}`.

Try it directly:

```bash
curl -X POST http://localhost:8080/v1/matching/donors \
  -H 'Content-Type: application/json' \
  -d '{"request":{"id":"request-1","requesterId":"user-1","bloodTypeNeeded":"oPositive","unitsNeeded":2,"hospital":"Tikur Anbessa","area":"Bole","latitude":9.015,"longitude":38.76,"urgency":"critical","status":"open","createdAt":"2026-04-01T09:30:00.000Z"},"limit":20}'
```

Matching only returns donors who are `isAvailable: true` and `isVisible: true` with a red-cell-compatible blood type; exact matches, the same area, and shorter haversine distance rank higher. Edit `tools/matching_donors.json` to demo different areas or blood types. Run `flutter test test/tools/matching_server_test.dart` to verify the server and `RestMatchingRepository` end to end over HTTP.

### 3. Point the app at the service

The base URL is read at build/run time by `AppConfig.matchingApiBaseUrl` (`lib/core/config/app_config.dart`). The `development` flavour defaults to `http://10.0.2.2:8081` on Android (the Firestore emulator uses 8080); the `production` flavour requires `MATCHING_API_BASE_URL` and throws a `StateError` if it is missing, so a production build can never silently talk to a local emulator.

- **Android Emulator (development flavour):**
  ```bash
  flutter run --flavor development --dart-define=FLAVOUR=development
  ```
- **iOS Simulator / Desktop (emulator host override):**
  ```bash
  flutter run --dart-define=FIREBASE_EMULATOR_HOST=localhost
  ```
- **Physical device on the same LAN:**
  ```bash
  flutter run --flavor development --dart-define=FIREBASE_EMULATOR_HOST=<your-machine-lan-ip>
  ```
- **Deployed production service (required for production flavour):**
  ```bash
  flutter build apk --release --flavor production --dart-define=FLAVOUR=production \
    --dart-define=MATCHING_API_BASE_URL=https://<deployed-service>
  ```

The server reads `PORT` from the hosting environment (default `8080`), so the same `tools/matching_server.dart` + `Dockerfile` can be deployed to any container host (Cloud Run, Render, etc.).

### Unavailability Behavior

If the REST matching service is unavailable or times out, `lib/data/matching_api/matching_api_exception.dart` maps network, timeout, HTTP, and malformed-payload errors into typed exceptions with user-facing messages (e.g., *"Could not connect to the matching service. Check your connection and try again."*) and the matching screen shows a retry action. Donor profiles and blood requests remain available offline through the Drift cache (`CachedDonorRepository` and `CachedBloodRequestRepository`), with an "Offline — showing cached data" banner when serving stale data.

## Repository Layout

```text
lib/
  app.dart                  # Root MaterialApp.router setup
  main.dart                 # App entry point (ProviderScope)
  core/
    config/                 # AppConfig (--dart-define) & matching API config
    providers/              # Riverpod repository providers
    router/                 # go_router routes & auth redirect guard
    theme/                  # AppTheme
    utils/                  # Addis Ababa areas, date formatting, enum labels
    widgets/                # Bottom-navigation AppShell
  domain/
    models/                 # Freezed domain models (User, DonorProfile, BloodRequest, RequestResponse, DonorMatch)
    repositories/           # Abstract repository interfaces
  data/
    firestore/              # Firestore adapter, repositories, and mappers
    local/                  # Drift database, local cache service, session store
    matching_api/           # REST DTOs, mapper, and typed exceptions
    repositories/           # In-memory, Firebase Auth, REST, and Cached* repositories
    seed/                   # SeedData.sample() demo/test data
  features/
    auth/                   # Sign In / Register screen & auth providers
    donor/                  # Donor profile, matching requests, respond flow
    matching/               # Nearby donors screen & matching providers
    requests/               # Home, Create Request, My Requests, Request Detail
tools/                      # Runnable local REST matching server and donor JSON
test/                       # Unit, widget, and matching-server HTTP tests
```

## Troubleshooting

- **SDK constraint errors (`Because dono_here requires SDK version ...`):**
  - Confirm `flutter --version` reports **Flutter 3.47.7** (Dart **3.13.5**).
  - If multiple Flutter SDKs are installed, ensure the course toolchain (`3.47.7`) is first on your `PATH`, then re-run `flutter pub get`.
- **Firebase config missing (`DefaultFirebaseOptions` not found, missing `google-services.json` / `GoogleServiceInfo.plist`, or `Not in a Firebase app directory`):**
  - Run `flutterfire configure --project=<your-firebase-project-id> --platforms=android,ios` from the repo root.
  - Verify `android/app/google-services.json` (Android) and `ios/Runner/GoogleServiceInfo.plist` (iOS) exist for your target platform.
  - Before running `firebase deploy`, ensure `firebase.json`, `firestore.rules`, and `firestore.indexes.json` are in the repo root and you have run `firebase use --add <your-firebase-project-id>`.
- **REST matching service unreachable:**
  - On an **Android Emulator**, `localhost` points to the emulator itself—use `http://10.0.2.2:8081` (the `development` default) to reach a server on your host machine.
  - On a **physical device**, use your host machine's LAN IP or a deployed HTTPS URL via `--dart-define=MATCHING_API_BASE_URL=...`.
  - Check that the matching service is running, listening on the configured port, and not blocked by a local firewall.

## Running the rules and integration tests

Notes:
- On Windows PowerShell, quote the list: `--only "auth,firestore"`.
- Start the emulators with `--project dono-here-8e9dc`, the app's project ID.
- On a physical Android phone, use your computer's Wi-Fi IP instead of `localhost` in `FIREBASE_EMULATOR_HOST`, with both on the same network.

Rules tests need Node 24.12 or newer and Java 21:

```bash
npm --prefix rules_test install
npx -y firebase-tools@14 emulators:exec --only firestore --project demo-donohere "npm --prefix rules_test test"
```

Integration tests need an Android device or iOS simulator. Start these in two terminals:

```bash
npx -y firebase-tools@14 emulators:start --only auth,firestore
dart run tools/matching_server.dart --port 8081
```

On Android, first run `adb reverse tcp:8080 tcp:8080`, and the same for ports 9099 and 8081.

Run 1, the main stories (the REST-unavailable test is skipped):

```bash
flutter test integration_test/stories_test.dart -d <device-id> --dart-define=USE_FIREBASE_EMULATOR=true --dart-define=FIREBASE_EMULATOR_HOST=localhost
```

Run 2, only the REST-unavailable test (the other six are skipped):

```bash
flutter test integration_test/stories_test.dart -d <device-id> --dart-define=USE_FIREBASE_EMULATOR=true --dart-define=FIREBASE_EMULATOR_HOST=localhost --dart-define=EXPECT_REST_DOWN=true --dart-define=MATCHING_API_BASE_URL=http://localhost:1
```

