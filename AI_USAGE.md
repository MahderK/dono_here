# AI Usage Log — Milestones 1 & 2

## What Was Generated and Where

### Bootstrap and Freezed/data boilerplate
- **Member:** Mahder Kassaw
- **AI-use level:** 3
- **AI assistance:** AI was used to draft the initial Flutter scaffold, the `freezed` model skeletons, and repetitive in-memory repository boilerplate, based on our feature-first structure.
- **What I changed:** Adapted names, file placement, and provider wiring to our project; regenerated the `.freezed.dart` files; resolved analyzer issues.
- **Verification:** Ran `flutter analyze --fatal-infos` and `flutter test`; PR reviewed and approved by teammates.

### Nearby donor filter/sort logic and screen
- **Member:** Mahder Kassaw
- **AI-use level:** 0
- **AI assistance:** Designed the matching and ordering rules myself first.
- **What I changed:** Put the rules in pure functions and a provider, added `area` to the request model, and wired the screen to real providers.
- **Verification:** Unit tests for ordering and provider behavior, widget tests for cards/empty/not-found states, full `flutter test` run.

### Auth redirect and coverage fixes
- **Member:** Mahder Kassaw
- **AI-use level:** 2
- **AI assistance:** AI helped explain the `material_ui` localizations error and draft the redirect-guard test.
- **What I changed:** Fixed the localizations setup, added the guard test, and restored the requester-side response test after conflicts.
- **Verification:** `flutter analyze --fatal-infos`, `flutter test` (65 tests passing at `e8673ee`), manual demo run.

### T1 — Core navigation & app shell
- **Member:** Maedot (`Maedotbbb`)
- **AI-use level:** 2
- **AI assistance:** AI was used to reference `go_router` `StatefulShellRoute.indexedStack` patterns, troubleshoot Flutter SDK/Git setup, and draft initial placeholder screen boilerplate.
- **What I changed:** Designed and wired the route hierarchy and `:id` parameters to match our feature-first architecture, aligned `DonoHereApp` naming, migrated imports to `material_ui`, updated `.gitignore`, and addressed all PR #14 review feedback.
- **Verification:** Ran `flutter analyze --fatal-infos` and `flutter test`, and manually verified navigation across all 7 routes.

### T9 — Milestone documentation
- **Member:** Maedot (`Maedotbbb`)
- **AI-use level:** 1
- **AI assistance:** AI was used to help format and organize the Markdown sections for `MILESTONE.md` and `AI_USAGE.md`.
- **What I changed:** Compiled all team contributions, verified every PR link, resolved remaining `material_ui` deprecation infos across the repo, and inserted real local verification outputs.
- **Verification:** Checked all PR links on GitHub and ran `flutter analyze --fatal-infos` and `flutter test` locally.

### T4 — Donor Profile
- **Member:** Liya Belay
- **AI-use level:** 3
- **AI assistance:** AI was used to plan the work, explain Git/GitHub steps, and draft the Donor Profile providers, screen, and tests, based on our repository and provider names.
- **What I changed:** Adapted the code to our project structure and names, committed it file by file, and fixed analyzer issues.
- **Verification:** Ran `flutter analyze --fatal-infos` and `flutter test`, tested the form manually in the app, PR reviewed by teammates.

### T6 (donor side) — Home filter and Respond
- **Member:** Liya Belay
- **AI-use level:** 3
- **AI assistance:** AI was used to draft the blood type filter, the respond rules, the profile prompt widget, the Respond section, and their tests, and to help connect them to Wangari's Home and Request Detail screens.
- **What I changed:** Wired the widgets into the existing screens and updated Wangari's Home test because Home now filters by blood type.
- **Verification:** `flutter analyze`, `flutter test`, manual run as a seeded donor user.

### T5 — Create Request and My Requests
- **Member:** Wangari Dereje
- **AI-use level:** 1 (Explain only)
- **AI assistance:** Explanations of the Flutter implementation, project structure, and request-related functionality.
- **What I changed:** Used the explanations to understand and implement my assigned features.
- **Verification:** Reviewed the implementation against the project requirements.

### T6 — Home and Request Detail
- **Member:** Wangari Dereje
- **AI-use level:** 1 (Explain only)
- **AI assistance:** Guidance on understanding the screens, application state, and repository functionality.
- **What I changed:** Applied relevant guidance while working on the assigned screens and functionality.
- **Verification:** Reviewed the implementation against the assigned requirements.

### Auth Flow
- **Member:** Siham Tewekel
- **AI-use level:** 2
- **AI assistance:** AI was used for explanations and troubleshooting while implementing the Riverpod auth state, the Sign In / Register form, and the router redirect guard, and to help draft the related unit and widget tests.
- **What I changed:** Implemented `AuthNotifier`/`AuthState`, the Sign In / Register screen with validation and loading/error states, the `register` repository method, and the auth redirect; added auth session and form tests using `ProviderScope` overrides and cleaned up analyzer issues.
- **Verification:** Ran `flutter analyze --fatal-infos` and `flutter test`, and manually verified sign-in, registration, sign-out, and redirect behavior.

---

## Individual Declarations

### Mahder Kassaw
- **Name:** Mahder Kassaw
- **Files I can explain:** App bootstrap (`main.dart`, `app.dart`), all files in `lib/domain/models/`, `lib/domain/repositories/`, `lib/data/repositories/`, `lib/data/seed/`, and `lib/core/providers/repository_providers.dart`, the nearby-donors screen, provider and date helper, plus their tests and the auth/response coverage fixes.
- **I entered no passwords, keys or personal data into an AI tool:** Yes
- **Signature:** Mahder Kassaw
- **Date:** November 28, 2026

### Maedot
- **Name:** Maedot Berhanu
- **Files I can explain:** `lib/core/router/app_router.dart`, `lib/core/router/app_routes.dart`, `lib/core/widgets/app_shell.dart`, `MILESTONE.md`, `AI_USAGE.md`.
- **I entered no passwords, keys or personal data into an AI tool:** Yes
- **Signature:** Maedot Berhanu
- **Date:** November 28, 2026

### Siham Tewekel
- **Name:** Siham Tewekel
- **Files I can explain:** `AuthNotifier` and `AuthState`, the Sign In / Register screen, the router redirect, the `register` method, and the tests I wrote.
- **I entered no passwords, keys or personal data into an AI tool:** Yes
- **Signature:** Siham Tewekel
- **Date:** November 27, 2026

### Liya Belay
- **Name:** Liya Belay
- **Files I can explain:** Donor Profile screen and providers, matching requests provider and Home list, respond rules and Respond section, and the tests for them.
- **I entered no passwords, keys or personal data into an AI tool:** Yes
- **Signature:** Liya Belay
- **Date:** November 27, 2026

### Wangari Dereje
- **Name:** Wangari Dereje
- **Files I can explain:** Create Request screen, My Requests screen, Home screen, Request Detail screen, and related request functionality.
- **I entered no passwords, keys or personal data into an AI tool:** Yes
- **Signature:** Wangari Dereje
- **Date:** November 27, 2026

---

## Milestone 2

### M2 data-source map, conventions and REST config
- **Member:** Mahder Kassaw
- **AI-use level:** 2
- **AI assistance:** AI helped draft the story → data-source → interface map, identify the `MatchingRepository` / `RequestResponseRepository` split, correct the analyzer and import-convention changes, and add the REST base-URL config with its test.
- **What I changed:** Verified the map against #24–#38 and the existing interfaces, applied the `.gitignore` / Flutter SDK / import fixes, added `AppConfig`, the README configuration note, and the PR template, then ran the full checks.
- **Verification:** `flutter analyze --fatal-infos` is clean and `flutter test` passes (65 tests).

### M2 UI states audit (#34)
- **Member:** Maedot Berhanu
- **AI-use level:** 2
- **AI assistance:** AI helped audit the 7 data-backed screens, draft shared accessible state widgets (`lib/core/widgets/async_state_views.dart`), replace raw exception strings with friendly messages and retry actions, and add widget tests (`test/core/widgets/async_state_views_test.dart`).
- **What I changed:** Wired `LoadingStateView`, `ErrorStateView`, and `EmptyStateView` across `matching_requests_view.dart`, `my_requests_screen.dart`, `request_detail_screen.dart`, `nearby_donors_screen.dart`, `donor_profile_screen.dart`, plus submission loading/error polish in `create_request_screen.dart` and `sign_in_screen.dart`.
- **Verification:** `flutter analyze --fatal-infos` and `flutter test` run on this branch.

### M2 Firestore donor and user data
- **Member:** Liya Belay
- **AI-use level:** 3
- **AI assistance:** AI drafted code for the donor/user Firestore layer and the app wiring, and drafted the Firestore adapter interface, the donor and user repositories, the data mappers, and their tests with a fake adapter.
- **What I changed:** Added the files to our project, resolved the merge conflict, and updated the test to match the team's shared error widget. 
- **Verification:** `flutter analyze --fatal-infos` finds no issues and `flutter test` passes. 









### M2: Firestore requests and responses (#32)
- **Member:** Wangari Dereje
- **AI-use level:** 2
- **AI assistance:** AI reviewed the Firestore repositories, adapter, tests and app wiring
- **What I changed:** Added and integrated the files, applied the open-request fix, and merged teammates' updates.
- **Verification:** `flutter analyze --fatal-infos` clean; 143 tests passed. Not tested against real Firebase.

### M2 local persistence, cache wiring, docs checklists, and auth fix (#26, #27, #37, #56)
- **Member:** Maedot Berhanu
- **AI-use level:** 2
- **AI assistance:** AI helped draft the Drift database and `shared_preferences` wrapper (`lib/data/local/`, `lib/core/providers/local_storage_providers.dart`), the repository cache decorators and offline banner (`lib/data/repositories/cached_*.dart`, `lib/core/widgets/stale_cache_banner.dart`), their unit/widget tests (`test/data/local/`, `test/data/repositories/cached_repositories_test.dart`), the first-pass `RELEASE.md`, `PRIVACY.md`, and `ACCESSIBILITY.md` checklists, and diagnosed/fixed the missing `'id': user.id` field in `lib/data/repositories/firebase_auth_repository.dart`.
- **What I changed:** Reviewed and verified all PRs (#45, #46, #47, #52, #56), resolved merge conflicts with `main`, ran the app on a physical Android device (Samsung SM A065F, Android 16) to verify Firebase Auth registration, session persistence across restarts, and honest request-persistence behavior.
- **Verification:** `flutter analyze --fatal-infos` clean; `flutter test` passed (152 tests on merged #45); real device registration and session restart verified on SM A065F.

### M2 Firebase setup and README (#30, #36)
- **Member:** Siham Tewekel
- **AI-use level:** 3
- **AI assistance:** AI helped draft the code and docs for Firebase setup (PR #48) and the TA-ready setup README / SDK constraint alignment (PR #44).
- **What I changed:** Reviewed the AI-generated code and documentation before opening and merging the PRs.
- **Verification:** Reviewed PR #44 and PR #48; merged into `main`.

### M2 evaluation fixes: cache wiring, matching server, and MILESTONE.md report
- **Member:** Mahder Kassaw (with team review)
- **AI-use level:** 2
- **AI assistance:** AI helped review the evaluation findings, outline the remote-provider override needed to stop `main.dart` / `firestore_request_overrides.dart` from bypassing the `Cached*Repository` decorators, draft the pure-Dart REST matching service and its HTTP test, and organize the Milestone 2 report and coverage figures.
- **What I changed:** Added `donorRemoteProvider` / `bloodRequestRemoteProvider` and switched the production overrides to target those remotes so Drift caching wraps Firestore; added tests proving Firestore → Drift caching and offline fallback; implemented `tools/matching_server.dart`, `tools/matching_service.dart`, `tools/matching_donors.json`, and `test/tools/matching_server_test.dart`; rewrote the README matching-service instructions and `MILESTONE.md` Milestone 2 report with analyzer, test, and coverage output; tagged the release commit `m2`.
- **Verification:** `flutter analyze --fatal-infos` clean; `flutter test` passes (161 tests); `flutter test --coverage` reports 79.9% line coverage excluding generated files (63.0% including them); `dart run tools/matching_server.dart --port 8080` answers `/health` and ranked `POST /v1/matching/donors` requests; live HTTP client/server integration passes in `test/tools/matching_server_test.dart`.

---

## Final Submission

### F7 — Accessibility audit, 360/900 px polish, and dark theme (#66)
- **Member:** Maedot Berhanu
- **AI-use level:** 2
- **AI assistance:** AI helped draft `AppTheme.light` / `AppTheme.dark` (`lib/core/theme/app_theme.dart`), responsive fixes in `home_screen.dart` and `request_detail_screen.dart`, automated accessibility/overflow tests (`test/accessibility_test.dart`), and updates to `ACCESSIBILITY.md`.
- **What I changed:** Wired `ThemeMode.system` in `lib/app.dart`, added explicit `Semantics` label on the `Clear date` `IconButton` in `donor_profile_screen.dart`, replaced the unlabelled startup spinner with `LoadingStateView`, and kept `ACCESSIBILITY.md` honest about TalkBack still needing an on-device check.
- **Verification:** `flutter analyze --fatal-infos` clean; `flutter test test/accessibility_test.dart` (7/7 passed) and affected screen/widget tests passed.

### Final submission: Request Assist (F3)
- **Member:** Wangari Dereje
- **AI-use level:** 3 (Draft and verify)
- **Tool:** Claude
- **Generated files (Claude):** `lib/core/services/ai_assist_service.dart`, `lib/core/services/ai_output_validator.dart`, `lib/data/services/template_ai_assist_service.dart`, `lib/features/requests/presentation/providers/request_assist_providers.dart`, `lib/features/requests/presentation/widgets/request_assist_section.dart`, `test/features/requests/request_assist_test.dart`, `AI_FEATURE.md`, and the Request Assist text in `PRIVACY.md`.
- **What I changed:** connected the widget to `request_detail_screen.dart` and added bottom safe-area padding, following Claude's instructions.
- **Errors found and how verified:** (1) the first version showed no consent dialog for the on-device drafter; Claude found this against the rubric, and a cancel-dialog test covers the fix. (2) On a real phone, Dismiss and Use text sat behind the navigation bar.
- **Verification:** `flutter analyze --fatal-infos` clean; 207 tests passed after merging `main` (PR #74); manual check on Samsung Galaxy S24, 29 December 2026, before the padding fix: draft, consent cancel and copy. Padding fix not yet re-checked on a phone.

### Final submission: handoff verification and AI_USAGE cleanup (F3/F4)
- **Member:** Wangari Dereje
- **AI-use level:** 1
- **Tool:** Antigravity
- **Generated files (Antigravity):** none (drafted replacement text for `AI_USAGE.md` and step-by-step Git/PowerShell instructions only).
- **What I changed:** reviewed and updated `AI_USAGE.md` and PR #75/#76 descriptions, and ran `flutter analyze` and `flutter test` on my laptop.
- **Error found and how verified:** Antigravity caught that (1) PR #76 conflicted with `main` in `AI_USAGE.md` after PR #74 merged, (2) both F3 and F4 `AI_USAGE.md` entries omitted the generated file names and F3 lacked a blank line before Liya's F2 entry, and (3) pushing `0a05ca1` had dismissed Mahder's approval on PR #75. Verified with `git fetch`, `git merge-tree`, `git show`, and `gh pr view`.
- **Verification:** verified Gemini 3.5 Flash-Lite pricing (`$0.30` / `$2.50` per 1M tokens) against Google's docs; Antigravity could not run `flutter test` in its VM (Flutter 3.50.0 vs `>=3.47.7 <3.48.0`), so tests were run locally.

### Final: F2 device location
- **Member:** Liya Belay
- **AI-use level:** 3
- **AI assistance:** AI helped with the location feature, its tests, the privacy and accessibility notes, and the review fixes.
- **What I changed:** Applied the PR review fixes: removed the unused `_NoProfileYetCard` class, added the iOS and macOS location permission descriptions, updated the privacy, accessibility and AI usage documents, and ran analyze and tests.
- **Error found and how I verified it:** `flutter analyze --fatal-infos` failed on an unused `_NoProfileYetCard` class; removed it and ran analyze again.
- **Verification:** Ran `flutter analyze --fatal-infos` and `flutter test`.

### Final submission: Request Assist (F3)
- **Member:** Wangari Dereje
- **AI-use level:** 3 (Draft and verify)
- **Tool:** Claude
- **Generated files (Claude):** `lib/core/services/ai_assist_service.dart`, `lib/core/services/ai_output_validator.dart`, `lib/data/services/template_ai_assist_service.dart`, `lib/features/requests/presentation/providers/request_assist_providers.dart`, `lib/features/requests/presentation/widgets/request_assist_section.dart`, `test/features/requests/request_assist_test.dart`, `AI_FEATURE.md`, and the Request Assist text in `PRIVACY.md`.
- **What I changed:** connected the widget to `request_detail_screen.dart` and added bottom safe-area padding, following Claude's instructions.
- **Errors found and how verified:** (1) the first version showed no consent dialog for the on-device drafter; Claude found this against the rubric, and a cancel-dialog test covers the fix. (2) On a real phone, Dismiss and Use text sat behind the navigation bar.
- **Verification:** `flutter analyze --fatal-infos` clean; 207 tests passed after merging `main` (PR #74); manual check on Samsung Galaxy S24, 29 December 2026, before the padding fix: draft, consent cancel and copy. Padding fix not yet re-checked on a phone.

### Final submission: handoff verification and AI_USAGE cleanup (F3/F4)
- **Member:** Wangari Dereje
- **AI-use level:** 1
- **Tool:** Antigravity
- **Generated files (Antigravity):** none (drafted replacement text for `AI_USAGE.md` and step-by-step Git/PowerShell instructions only).
- **What I changed:** reviewed and updated `AI_USAGE.md` and PR #75/#76 descriptions, and ran `flutter analyze` and `flutter test` on my laptop.
- **Error found and how verified:** Antigravity caught that (1) PR #76 conflicted with `main` in `AI_USAGE.md` after PR #74 merged, (2) both F3 and F4 `AI_USAGE.md` entries omitted the generated file names and F3 lacked a blank line before Liya's F2 entry, and (3) pushing `0a05ca1` had dismissed Mahder's approval on PR #75. Verified with `git fetch`, `git merge-tree`, `git show`, and `gh pr view`.
- **Verification:** verified Gemini 3.5 Flash-Lite pricing (`$0.30` / `$2.50` per 1M tokens) against Google's docs; Antigravity could not run `flutter test` in its VM (Flutter 3.50.0 vs `>=3.47.7 <3.48.0`), so tests were run locally.

### Final: F2 device location
- **Member:** Liya Belay
- **AI-use level:** 3
- **AI assistance:** AI helped with the location feature, its tests, the privacy and accessibility notes, and the review fixes.
- **What I changed:** Applied the PR review fixes: removed the unused `_NoProfileYetCard` class, added the iOS and macOS location permission descriptions, updated the privacy, accessibility and AI usage documents, and ran analyze and tests.
- **Error found and how I verified it:** `flutter analyze --fatal-infos` failed on an unused `_NoProfileYetCard` class; removed it and ran analyze again.
- **Verification:** Ran `flutter analyze --fatal-infos` and `flutter test`.

### Final: F5 integration and rules tests
- **Member:** Liya Belay
- **AI-use level:** 3
- **AI assistance:** AI drafted the integration tests, rules tests, run instructions, a small `main.dart` change and the review fixes.
- **What I changed:** Set up dependencies, merged `main`, applied the review fixes and ran the tests.
- **Verification:** Rules tests 7/7 passed. Integration tests not yet run.

### Final submission: failure-path and screen tests (F4)
- **Member:** Wangari Dereje
- **AI-use level:** 3 (Draft and verify)
- **Tool:** Claude
- **Generated files (Claude):** `test/data/local_and_adapter_failure_test.dart`, `test/features/requests/screen_states_test.dart`, `tool/coverage.sh`.
- **What I changed:** wrapped the `setDocument` call in a closure, using a command Claude gave me.
- **Error found and how I verified it:** the generated test expected `setDocument` to return a failed Future, but it threw synchronously. `flutter test` failed; after the fix it passed.
- **Verification:** `flutter analyze --fatal-infos` clean; 222 tests passed; line coverage 80.9% (1700 of 2102) without generated files (after merging `main` incl. PR #74, #75, and #78).

### Final submission: AI_USAGE conflict resolution (F4)
- **Member:** Wangari Dereje
- **AI-use level:** 2
- **Tool:** Antigravity
- **Generated files (Antigravity):** drafted the `AI_USAGE.md` merge resolution text (no code or test files changed).
- **What I changed:** applied the resolution in `C:\Users\Wang\dono_here_share` keeping F2, F3, F5, and F4 entries and listing F4's generated files, then ran analyze, tests, and coverage.
- **Error found and how verified:** Antigravity caught that PR #76's F4 entry omitted the generated file names and conflicted with `main` (PR #74, #75, #78), that F3 commit `ae9e65b` still contained `<REAL TEST COUNT>`, and that my first F4 test run (+182) was missing PR #74.
- **Verification:** checked `AI_USAGE.md` has no conflict markers. Antigravity could not run `flutter test` in its VM (Flutter 3.50.0 vs `>=3.47.7 <3.48.0`) and could not push (HTTP 403).

### Final: F9 documentation pack (#68)
- **Member:** Maedot Berhanu
- **AI-use level:** 2
- **Tool:** Antigravity
- **Generated files (Antigravity):** edits to `README.md`, `MILESTONE.md`, `RELEASE.md`, `PRIVACY.md`, and `AI_USAGE.md`.
- **What I changed:** Added the feature list and Mermaid architecture diagram to `README.md`, added the honest Final Submission pre-tag draft & 10-area self-score table to `MILESTONE.md`, synced `RELEASE.md` with merged F1/F2/F3/F5 status, and updated the `PRIVACY.md` header.
- **Error found and how verified:** `RELEASE.md` still stated *"no dangerous runtime permissions yet"* after F2 merged `ACCESS_COARSE_LOCATION`, and still marked Firestore rules deployment as pending even though it was verified live on SM A065F. Fixed both directly against `AndroidManifest.xml` and `MILESTONE.md`.
- **Verification:** Docs-only PR; every status checked against `origin/main` (`d93725d`) and open PRs (`#72`, `#76`, `#77`, `#79`, `#80`).
