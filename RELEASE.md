# Release checklist — DonoHere

Honest first-pass checklist for Milestone 2 (Issue #37). Update each status as
items are verified on the tagged release commit; do not mark an item as passing
unless it is true in the tagged app.

Legend: `[x]` **Pass** · `[ ]` **Not yet** (action needed before final release)

## Identity
- [ ] Application ID finalized for release — **Not yet:** Android still uses the default package template in `android/app/build.gradle.kts`; confirm final reverse-domain ID before final submission.
- [x] Version and build number set in `pubspec.yaml` — **Pass:** `version: 1.0.0+1` (`pubspec.yaml`).
- [ ] Custom app launcher icon added — **Not yet:** still using default Flutter `@mipmap/ic_launcher`.
- [ ] Custom splash screen added — **Not yet:** still using default Flutter launch theme in `android/app/src/main/res/`.

## Configuration
- [ ] Separate `development` and `production` flavors — **Not yet:** single flavor configured; REST URL is switched via `--dart-define=MATCHING_API_BASE_URL` (`lib/core/config/app_config.dart`).
- [ ] Production REST endpoint configured — **Not yet:** `AppConfig.matchingApiBaseUrl` defaults to local emulator address `http://10.0.2.2:8080`.
- [x] Firestore security rules written and committed — **Pass:** `firestore.rules` enforces auth, owner-only writes, donor visibility checks, valid enums, and default-deny (`allow read, write: if false`).
- [x] Firestore security rules tested against emulator — **Pass:** `rules_test/` suite passes **7/7** tests (PR `#78`).
- [x] Production Firestore rules deployed & verified against Firebase project — **Pass:** published to `dono-here-8e9dc` and confirmed via real-device registration on SM A065F (2026-12-23 & 2026-12-27).
- [x] No private server secrets or API keys committed in Dart source — **Pass:** client Firebase config lives in `lib/firebase_options.dart` (public client identifiers only; no admin SDK keys or service account JSON).
- [ ] Debug prints/logging stripped for release builds — **Not yet:** audit before final release build.

## Quality
- [x] Static analysis clean (`flutter analyze --fatal-infos`) — **Pass:** 0 issues reported on `main` / PR branches.
- [x] Automated tests pass (`flutter test`) — **Pass:** unit and widget tests cover domain models, Firestore repositories/mappers, REST matching contract, local cache (PR #45), and UI state widgets (PR #47).
- [x] Loading, error, and empty states use shared accessible widgets — **Pass:** `LoadingStateView`, `ErrorStateView` (with Retry), and `EmptyStateView` are used on the 5 data-backed screens (Home, Donor Profile, My Requests, Request Detail, Nearby Donors; PR #47 / #34 and F1); Sign In / Register and Create Request are form screens with validation, inline errors, and a submitting spinner / SnackBar.
- [ ] Full manual TalkBack audit on device — **Not yet:** see `ACCESSIBILITY.md`.
- [ ] Large font (200% text scale) audit completed — **Not yet:** see `ACCESSIBILITY.md`.
- [ ] Both light and dark themes supported and tested — **Not yet on `main`:** implemented in open PR `#72` (F7); flip to `[x]` once merged.
- [ ] Localization (English / Amharic) implemented — **Not yet:** UI strings are currently hardcoded in English.
- [x] Offline persistence & REST retry manually verified across app restart on device — **Pass (with note):** Verified on Samsung SM A065F (Android 16) on 2026-12-27 (`fix/m2-findings` `232fc58`): session, request (`Tikur Anbessa Hospital`), and donor profile (`O+ / Bole`) survived force-close/reopen and remained readable in Airplane mode; REST Nearby Donors showed the friendly offline error and recovered on **Try again**. Firestore offline persistence served reads without throwing, so `StaleCacheBanner` did not appear in Airplane mode. See `MILESTONE.md` §5.
- [x] Refused permissions flow verified (automated) — **Pass (fake service); phone check open:** `ACCESS_COARSE_LOCATION` added in PR `#74` (F2) with `FakeLocationService` tests covering denied, permanently denied, service disabled, timeout, unknown, and outside Addis Ababa; physical-device check still open.

## Build
- [ ] Release keystore created and backed up outside git — **Not yet:** Android release builds are not signed with a production keystore yet.
- [ ] Obfuscated release build (`--obfuscate --split-debug-info=...`) tested — **Not yet:** scheduled for final release week.
- [ ] Release APK/AAB size recorded — **Not yet:** not measured yet.

## Privacy
- [x] `PRIVACY.md` updated and cross-checked with code — **Pass:** updated for F2 (`ACCESS_COARSE_LOCATION`) and F3 (`Request Assist`), matching `firestore.rules`, `lib/data/firestore/`, `lib/data/local/`, and `android/app/src/main/AndroidManifest.xml`.
- [ ] Merged release `AndroidManifest.xml` permissions verified — **Not yet:** re-check after final release build to confirm only expected plugin permissions (e.g., `INTERNET`) are merged.
- [ ] In-app account/data deletion flow — **Not yet:** `firestore.rules` currently sets `allow delete: if false` on `users/{userId}` (owners can delete their own `donorProfiles`, `bloodRequests`, and `requestResponses`).

## Distribution
- [ ] Signed APK or internal test track prepared with tester install instructions — **Not yet:** scheduled for final submission.

## After release
- [ ] Crash reporting configured (e.g. Crashlytics) — **Not yet.**
- [ ] Tester feedback collected and triaged — **Not yet.**
- [ ] Final release commit tagged and pushed — **Not yet:** `m2` tag tracked in issue #24 / #38.
