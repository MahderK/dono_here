# DonoHere

An app (`dono_here`) that helps blood donation services and donors coordinate and request donations so that the process is more efficient and accessible.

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

By default, `lib/core/providers/repository_providers.dart` wires seeded in-memory repositories (`SeedData.sample()`), so you can run and explore the full app immediately without external credentials.

Sign in on the **Sign In** screen with any of these seeded accounts (password for all: `password123`):

| Role | Email | Password | Details |
|---|---|---|---|
| **Requester** | `ada@example.com` | `password123` | Ada Tesfaye (`+251911000001`) |
| **Donor** | `birhanu@example.com` | `password123` | Birhanu Kassa — Blood type `O+`, Bole |
| **Donor** | `chaltu@example.com` | `password123` | Chaltu Girma — Blood type `A+`, Piassa |

You can also toggle to **Register** on the Sign In screen to create a new donor or requester account for the current session.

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
6. *(Optional)* Run the local Firebase Emulator Suite to test rules and queries without touching production data:
   ```bash
   firebase emulators:start --only auth,firestore
   ```

## Matching Service (REST) Setup

The matching service base URL is configured at build/run time with `--dart-define=MATCHING_API_BASE_URL=...` (read by `AppConfig.matchingApiBaseUrl` in `lib/core/config/app_config.dart`).

- **Android Emulator (default):**
  ```bash
  flutter run --dart-define=MATCHING_API_BASE_URL=http://10.0.2.2:8080
  ```
- **iOS Simulator / Desktop:**
  ```bash
  flutter run --dart-define=MATCHING_API_BASE_URL=http://localhost:8080
  ```
- **Deployed service:**
  ```bash
  flutter run --dart-define=MATCHING_API_BASE_URL=https://your-matching-service.example.com
  ```

### Running & Unavailability Behavior

- Start your matching service locally on port `8080` (or pass a deployed URL via `--dart-define`).
- If the REST matching service is unavailable or times out, the matching API layer (`lib/data/matching_api/matching_api_exception.dart`) maps network, timeout, HTTP, and malformed-payload errors into typed exceptions with user-facing messages (e.g., *"Could not connect to the matching service. Check your connection and try again."*) instead of crashing.
- While `lib/core/providers/repository_providers.dart` uses `InMemoryMatchingRepository`, donor matching continues to work offline against the seeded data.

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
    matching_api/           # REST DTOs, mapper, and typed exceptions
    repositories/           # In-memory repository implementations
    seed/                   # SeedData.sample() demo data
  features/
    auth/                   # Sign In / Register screen & auth providers
    donor/                  # Donor profile, matching requests, respond flow
    matching/               # Nearby donors screen & matching providers
    requests/               # Home, Create Request, My Requests, Request Detail
test/                       # Unit and widget tests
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
  - On an **Android Emulator**, `localhost` points to the emulator itself—use `http://10.0.2.2:8080` (the default) to reach a server on your host machine.
  - On a **physical device**, use your host machine's LAN IP or a deployed HTTPS URL via `--dart-define=MATCHING_API_BASE_URL=...`.
  - Check that the matching service is running, listening on the configured port, and not blocked by a local firewall.
