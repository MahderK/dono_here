# Release checklist — DonoHere

Honest checklist for the final release (Issue #67 / F8), verified on branch
`release/final-flavor`. Update each status as items are verified on the tagged
release commit; do not mark an item as passing unless it is true in the tagged app.

Legend: `[x]` **Pass** · `[ ]` **Not yet** (action needed before final release)

## Identity
- [x] Application IDs finalized — **Pass:** production `com.donohere.app`, development `com.donohere.app.dev` (via `applicationIdSuffix = ".dev"`), `namespace = "com.donohere.app"` in `android/app/build.gradle.kts`; Kotlin `MainActivity` moved to `com.donohere.app`; no `com.example.dono_here` remaining in Android sources.
- [x] Version and build number set in `pubspec.yaml` — **Pass:** `version: 1.0.0+1` (versionName `1.0.0`, versionCode `1`).
- [x] Custom app launcher icon added — **Pass:** locally generated blood-drop/heart brand icons (`assets/icon/icon.png`, `icon_dev.png` + adaptive foregrounds) via `flutter_launcher_icons-{production,development}.yaml`; dev uses a darker background and a `DEV` badge.
- [x] Custom splash screen added — **Pass:** `assets/splash/splash.png` / `splash_dev.png` via `flutter_native_splash-{production,development}.yaml` (light/dark + Android 12 splashes).

## Configuration
- [x] Separate `development` and `production` flavours — **Pass:** `flavorDimensions += "environment"`, `productFlavors { development, production }`, launcher labels `DonoHere` and `DonoHere (dev)` via `resValue("string", "app_name", ...)`, `android:label="@string/app_name"`.
- [x] Firebase apps registered for both packages — **Pass:** `dono-here-8e9dc` has `1:42328187840:android:5c521591e2f28d4b899e25` (`com.donohere.app`) and `1:42328187840:android:ff0ffe7502add78a899e25` (`com.donohere.app.dev`); flavour-specific `google-services.json` under `android/app/src/production/` and `android/app/src/development/`; `lib/firebase_options.dart` dispatches Android options by `AppConfig.flavour`. Stale `android/app/google-services.json` removed.
- [x] Production REST endpoint configured — **Pass:** `tools/matching_server.dart` deployed on Render (free Web Service built from the repository `Dockerfile` on branch `release/final-flavor`) at `https://dono-here.onrender.com`. Verified `GET /health` → `200 {"status":"ok","service":"dono-here-matching","donors":7}` and `POST /v1/matching/donors` → `200` with 3 ranked matches. `AppConfig` fails closed (`StateError`) for `production` unless `--dart-define=MATCHING_API_BASE_URL=https://dono-here.onrender.com` is supplied. Note: Render free tier may sleep after inactivity (cold start can exceed the client's 10 s timeout; keep-warm ping or timeout increase recommended).
- [x] Endpoint separation asserted in tests — **Pass:** `test/core/config/app_config_test.dart` covers `development` (emulators `10.0.2.2:9099` / `8080`, local REST `http://10.0.2.2:8081`), `production` (real Firebase, required REST URL), and `MATCHING_API_BASE_URL` override precedence.
- [x] Firestore security rules written and committed — **Pass:** `firestore.rules` enforces auth, owner-only writes, donor visibility checks, valid enums, and default-deny (`allow read, write: if false`).
- [x] Production Firestore rules deployed & verified — **Pass:** `firebase deploy --only firestore:rules --project=dono-here-8e9dc` compiled and released `firestore.rules` (`✔ Deploy complete!`); rules tests pass in `flutter test`.
- [x] No private server secrets or API keys committed in Dart source — **Pass:** client Firebase config lives in `lib/firebase_options.dart` (public client identifiers only; no admin SDK keys or service account JSON); `android/key.properties` and `*.jks` are untracked / git-ignored.
- [x] Debug prints/logging stripped for release builds — **Pass:** `grep -rnE '\b(print|debugPrint|log)\s*\(' lib/` returns no matches.

## Quality
- [x] Static analysis clean (`flutter analyze --fatal-infos`) — **Pass:** 0 issues reported.
- [x] Automated tests pass (`flutter test`) — **Pass:** 211/211 tests passed, including flavour config and matching-server `PORT` tests.
- [x] Loading, error, and empty states use shared accessible widgets — **Pass:** `LoadingStateView`, `ErrorStateView` (with Retry), and `EmptyStateView` are used on the 5 data-backed screens (Home, Donor Profile, My Requests, Request Detail, Nearby Donors); Sign In / Register and Create Request are form screens with validation, inline errors, and a submitting spinner / SnackBar.
- [ ] Full manual TalkBack audit on device — **Not yet:** see `ACCESSIBILITY.md`.
- [ ] Large font (200% text scale) audit completed — **Not yet:** see `ACCESSIBILITY.md`.
- [ ] Both light and dark themes supported and tested — **Not yet:** `lib/app.dart` defines light `ThemeData` only; no `darkTheme` configured yet.
- [ ] Localization (English / Amharic) implemented — **Not yet:** UI strings are currently hardcoded in English.
- [x] Offline persistence & REST retry manually verified across app restart on device — **Pass (with note):** Verified on Samsung SM A065F (Android 16) on 2026-12-27 (`fix/m2-findings` `232fc58`): session, request (`Tikur Anbessa Hospital`), and donor profile (`O+ / Bole`) survived force-close/reopen and remained readable in Airplane mode; REST Nearby Donors showed the friendly offline error and recovered on **Try again**. Firestore offline persistence served reads without throwing, so `StaleCacheBanner` did not appear in Airplane mode. See `MILESTONE.md` §5.
- [x] Refused permissions flow verified — **Pass (F2):** `ACCESS_COARSE_LOCATION` runtime permission has explicit denied / permanently-denied / services-off / timeout messages, recovery actions to app/settings, and retry; covered by `test/features/donor/donor_location_test.dart` and `donor_profile_location_screen_test.dart`.

## Build
- [x] Release keystore created and backed up outside git — **Pass:** `~/Keys/donohere-release.jks` (RSA 2048, alias `donohere`, 10,000-day validity), backed up to `~/Keys/backups/donohere-release-backup-1.jks` and `~/.android/donohere-release-backup-2.jks` (identical SHA-256 `c927d8ba…`), with untracked `android/key.properties` ignored by `android/.gitignore:12`; `git check-ignore -v android/key.properties` confirmed. Gradle fails closed if `key.properties` is missing for `assembleProductionRelease` / `bundleProductionRelease`.
- [x] Release build configured with R8 + resource shrinking — **Pass:** `isMinifyEnabled = true`, `isShrinkResources = true`, `proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")`.
- [x] Obfuscated release build (`--obfuscate --split-debug-info=build/symbols`) tested — **Pass:** `app-production-release.aab` built obfuscated from `release/final-flavor` `f5443ab`, symbols written to `build/symbols/`.
- [x] Signed production APK/AAB built, installed, sizes and signing identity recorded — **Pass:** built from `release/final-flavor` `f5443ab` by a group member with `--dart-define=FLAVOUR=production --dart-define=MATCHING_API_BASE_URL=https://dono-here.onrender.com`:
  - APK `build/app/outputs/flutter-apk/app-production-release.apk` — **64,724,924 bytes (61.73 MB)**
  - AAB `build/app/outputs/bundle/productionRelease/app-production-release.aab` — **60,957,741 bytes (58.13 MB, obfuscated)**
  - `apksigner verify --print-certs`: `CN=DonoHere, OU=Software Engineering, O=AAIT, L=Addis Ababa, ST=Addis Ababa, C=ET`, SHA-256 `6ef56fcd231221ec75d094ffd145797a4af4cbd3bb98fc58e44e5afd94f9322f` (matches `~/Keys/donohere-release.jks`).
  - `aapt2 dump badging`: `package: name='com.donohere.app' versionCode='1' versionName='1.0.0' targetSdkVersion='36' application-label:'DonoHere'`.
  - Installed via `adb install -r` → Success on Samsung SM A065F (Android 16); after force-close/reopen the user stayed signed in and the saved blood request was still present.

## Privacy
- [x] `PRIVACY.md` updated for location + AI feature and cross-checked with code — **Pass:** covers `ACCESS_COARSE_LOCATION`, `INTERNET`, Request Assist on-device processing, and every Firestore/REST payload field with code references.
- [x] Merged release `AndroidManifest.xml` permissions verified — **Pass:** `aapt2 dump permissions` on the signed production APK reports `ACCESS_COARSE_LOCATION`, `INTERNET`, plus standard non-dangerous plugin permissions (`ACCESS_NETWORK_STATE`, `READ_GSERVICES`, `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`); no other dangerous permissions.
- [ ] In-app account/data deletion flow — **Not yet:** `firestore.rules` currently sets `allow delete: if false` on `users/{userId}` (owners can delete their own `donorProfiles`, `bloodRequests`, and `requestResponses`).

## Distribution
- [x] Signed APK prepared for distribution — **Pass:** signed `app-production-release.apk` (61.73 MB) verified and installed on Samsung SM A065F (Android 16); attach this file to the `final` GitHub Release. Internal test track not yet used.

## After release
- [ ] Crash reporting configured (e.g. Crashlytics) — **Not yet.**
- [ ] Tester feedback collected and triaged — **Not yet.**
- [ ] Final release commit tagged and pushed — **Not yet:** `m1` and `m2` tags untouched; `final` tag pushed only after all gates pass.
