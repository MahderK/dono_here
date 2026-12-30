# Engineering Decisions — DonoHere

This document records key architectural and engineering decisions made in **DonoHere** (`dono_here`), each structured as **Context → Options → Decision → Reason → Consequence**.

---

## 1. Drift Read-Through Cache Decorators Around Firestore Repositories

- **Context:**  
  DonoHere must keep donor profiles and blood requests available across app restarts and when the user's device is offline, while keeping UI screens and domain interfaces decoupled from specific storage engines (`lib/domain/repositories/`).
- **Options:**
  1. Rely exclusively on Cloud Firestore's built-in offline cache (`Settings(persistenceEnabled: true)`).
  2. Call Drift SQLite queries directly from Riverpod providers or UI widgets.
  3. Wrap the remote Firestore repositories in decorator classes (`CachedDonorRepository` and `CachedBloodRequestRepository`) backed by `DriftLocalCacheService` (`AppDatabase`), emitting `CacheStatus` updates for `StaleCacheBanner`.
- **Decision:**  
  Implemented the Drift decorator pattern in `lib/data/repositories/cached_donor_repository.dart` and `lib/data/repositories/cached_blood_request_repository.dart`, wired in `lib/core/providers/repository_providers.dart` and `lib/main.dart`, alongside Firestore `Settings(persistenceEnabled: true)`.
- **Reason:**  
  - Keeps UI widgets and domain repository interfaces (`DonorRepository`, `BloodRequestRepository`) unaware of SQLite/Drift.
  - Allows unit and widget tests to run fast against `InMemory*` repositories (`SeedData.sample()`) when `activeLocalCacheProvider` is `null`, while `main.dart` injects `DriftLocalCacheService` in the real app.
  - Explicitly tracks `cachedAt` timestamps via `CacheStatus` so `StaleCacheBanner` can inform users when cached data is being shown.
- **Consequence:**  
  - Automated tests in `test/data/repositories/cached_repositories_test.dart` and `test/data/local/drift_local_cache_service_test.dart` verify read-through caching and offline fallback deterministically.
  - Because Firestore's own `Settings(persistenceEnabled: true)` serves cached reads without throwing when the device is in Airplane mode, the `Cached*Repository` `catch` block and `StaleCacheBanner` do not trigger on Airplane mode alone (verified on Samsung SM A065F on 2026-12-27 and documented in `MILESTONE.md`).

---

## 2. Bundled Pure-Dart REST Matching Service Instead of Cloud Functions

- **Context:**  
  Requesters need ranked donor suggestions (`MatchingRepository.findDonorsFor`) based on blood-type compatibility, area match, and haversine distance, and the project requires a real REST data source without paid cloud hosting.
- **Options:**
  1. Deploy matching logic as Firebase Cloud Functions (HTTPS callable/REST endpoint).
  2. Perform all matching client-side in Dart against the full `donorProfiles` collection.
  3. Define a typed REST contract (`POST /v1/matching/donors`) via `RestMatchingRepository` and `MatchingDonorsRequestDto`, served by a bundled pure-Dart HTTP server (`tools/matching_server.dart` + `tools/matching_service.dart`).
- **Decision:**  
  Chose Option 3: `RestMatchingRepository` (`lib/data/repositories/rest_matching_repository.dart`) communicates with `tools/matching_server.dart` over HTTP, with `AppConfig.matchingApiBaseUrl` configurable via `--dart-define=MATCHING_API_BASE_URL`.
- **Reason:**  
  - Stays on Firebase's free Spark plan (Cloud Functions require the paid Blaze plan and a payment card).
  - Demonstrates a clean REST client with typed DTOs and error handling (`MatchingApiException`) plus retry UI on the Nearby Donors screen.
  - Requires zero external credentials or database setup for graders/TAs: anyone can start it locally with `dart run tools/matching_server.dart --port 8080` (or `--port 8081` when running alongside the Firestore emulator, which also uses port `8080`), and `test/tools/matching_server_test.dart` tests the real `HttpServer` end to end.
- **Consequence:**  
  - Testers and reviewers must run `tools/matching_server.dart` locally (or pass a deployed URL via `--dart-define=MATCHING_API_BASE_URL`) for Nearby Donors to return live matches.
  - When the REST service is unreachable, Nearby Donors shows a friendly connection error state with a **Retry** button rather than crashing.

---

## 3. No Push Notifications or Cloud Functions (Firebase Spark Plan)

- **Context:**  
  The initial proposal (`PROPOSAL.md`) considered push notifications to alert compatible nearby donors when an urgent blood request is created.
- **Options:**
  1. Upgrade the Firebase project (`dono-here-8e9dc`) to the Blaze pay-as-you-go plan and deploy Cloud Functions + Firebase Cloud Messaging (FCM) triggers on `bloodRequests` writes.
  2. Stay on the free Firebase Spark plan without server-triggered push notifications, relying on in-app blood-type/area filtering (`filterRequestsForDonor`) on the Home screen.
- **Decision:**  
  Deferred push notifications / Cloud Functions and kept the Firebase project on the free Spark plan.
- **Reason:**  
  Cloud Functions require enabling billing on the Blaze plan with a payment card. Keeping the backend on the Spark plan ensures zero cost, no billing exposure, and full reproducibility for any student or TA cloning the project.
- **Consequence:**  
  Donors do not receive background push alerts when a new request is posted; they see compatible open requests when opening or refreshing the Home screen. This limitation is documented in `MILESTONE.md` ("Not Done").

---

## 4. Single Build Flavor with `--dart-define` Configuration Instead of Separate Dev/Prod Flavors

- **Context:**  
  The team needs to test against local Firebase Emulators (`USE_FIREBASE_EMULATOR=true`) and local REST matching URLs during development while also running against the live Firebase project (`dono-here-8e9dc`).
- **Options:**
  1. Configure separate Android Gradle product flavors (`development` and `production`) with distinct `applicationId`s, app icons, and separate Firebase projects / `google-services.json` files.
  2. Keep a single Android build configuration (`com.example.dono_here` in `android/app/build.gradle.kts`) and switch endpoints at build/run time using `--dart-define` flags in `AppConfig` (`lib/core/config/app_config.dart`).
- **Decision:**  
  Used `--dart-define` flags in `AppConfig` (`USE_FIREBASE_EMULATOR`, `FIREBASE_EMULATOR_HOST`, `FIREBASE_AUTH_EMULATOR_PORT`, `FIREBASE_FIRESTORE_EMULATOR_PORT`, `MATCHING_API_BASE_URL`) and deferred separate `development`/`production` flavors and a finalized reverse-domain `applicationId` to the release checklist (`RELEASE.md`).
- **Reason:**  
  Avoids duplicating Firebase projects, `google-services.json`, and Gradle signing configurations across 5 student developers on Windows and macOS during feature sprints, while still preventing accidental writes to production Firestore when `USE_FIREBASE_EMULATOR=true` is passed.
- **Consequence:**  
  Development and production builds share the same `com.example.dono_here` package ID, so only one build can be installed on a device at a time. `RELEASE.md` explicitly tracks finalizing the `applicationId` and adding flavors before public distribution.

---

## 5. No Golden Image Tests in CI; Deterministic Unit & Widget Tests Instead

- **Context:**  
  The 5-person team develops across both Windows and macOS machines, while the GitHub Actions workflow proposed in PR #79 (`.github/workflows/ci.yml`; not merged into `main` as of 30 December 2026, commit 2430ba0) is set up to run on `ubuntu-latest` (Linux) with `flutter analyze --fatal-infos`, `dart format`, `build_runner`, `flutter test --coverage`, and a 60% line-coverage floor.
- **Options:**
  1. Add pixel-exact golden screenshot tests (`matchesGoldenFile`) for all 7 screens (and maintain Linux-generated golden baselines via `workflow_dispatch` or Docker).
  2. Enforce `flutter analyze --fatal-infos` and `flutter test` (unit, repository, provider, and widget tests) locally and on `ubuntu-latest` CI, paired with manual on-device checks (`MILESTONE.md` §5, `ACCESSIBILITY.md`).
- **Decision:**  
  Do not add golden image tests; rely on `flutter analyze --fatal-infos` and `flutter test` (222+ tests on `main`) plus documented physical-device verification.
- **Reason:**  
  Golden tests produce false-positive pixel diffs between developers' Windows/macOS machines and the `ubuntu-latest` runner proposed for CI (PR #79) due to host font-rendering differences unless every baseline is generated inside a pinned Linux container.
- **Consequence:**  
  Tests run quickly and deterministically both locally and, once PR #79 is merged, on `ubuntu-latest` CI without cross-OS golden churn, while visual regressions (such as 200% font-scale overflow noted in `ACCESSIBILITY.md`) require manual device inspection.
