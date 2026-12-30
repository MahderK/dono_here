# Dono Here — Milestone Reports

# Milestone 2 — Real Data Sources & Local Persistence

**Tag:** `m2` · **Date:** 23 December 2026

## 1. What Is Done / Not Done

### Done

| #   | Proposal user story                                     | Implemented data source & evidence                                                                                                                                                                                                                                                                |
| --- | ------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1   | Register / sign in; session survives restart            | **Firebase Auth** + Firestore `users`; `FirebaseAuthRepository` persists the signed-in profile in `SharedPreferencesSessionStore` so the router guard resolves the session after a restart without a network round trip (`lib/data/repositories/firebase_auth_repository.dart`, `lib/main.dart`). |
| 2   | Donor profile (blood type, area, availability)          | **Firestore `donorProfiles`** via `FirestoreDonorRepository`, wrapped in `CachedDonorRepository` (`lib/main.dart` overrides `donorRemoteProvider`). Coordinates are rounded to ~1 km for other users.                                                                                             |
| 3   | Post a blood request / see my requests                  | **Firestore `bloodRequests`** via `FirestoreBloodRequestRepository`, wrapped in `CachedBloodRequestRepository` (`firestoreRequestOverrides` overrides `bloodRequestRemoteProvider`, `lib/core/providers/repository_providers.dart` applies the Drift decorator).                                  |
| 4   | Nearby donors matching the blood type                   | **REST** `RestMatchingRepository` → bundled `tools/matching_server.dart` (`POST /v1/matching/donors`), with typed error handling and retry UI.                                                                                                                                                    |
| 5   | Donor sees open requests near them, matching their type | **Local Drift cache of open requests + Firestore sync**: `CachedBloodRequestRepository.getOpenRequests()` caches every live read and serves the Drift copy offline; `filterRequestsForDonor` applies the blood-type/area filter.                                                                  |
| 6   | Respond to a request                                    | **Firestore `requestResponses`** via `FirestoreRequestResponseRepository`; duplicate responses are prevented.                                                                                                                                                                                     |
| 7   | Suggest the most suitable donors                        | **REST** ranked response from `MatchingRepository.findDonorsFor` (same endpoint as story 4; exact compatibility, same area, and shorter haversine distance rank higher).                                                                                                                          |
| 8   | Mark a request fulfilled                                | **Firestore `bloodRequests`** via `saveRequest(request.copyWith(status: RequestStatus.fulfilled))`, which also updates the Drift cache.                                                                                                                                                           |

**Local persistence (active in `main.dart`, not bypassed):**

- `SharedPreferencesSessionStore` for the signed-in session, plus Firestore offline persistence (`Settings(persistenceEnabled: true)`).
- `AppDatabase` (Drift) + `DriftLocalCacheService` wrapped around the Firestore donor and blood-request repositories by `CachedDonorRepository` and `CachedBloodRequestRepository`. Remote reads/writes populate SQLite; when Firestore is unreachable, the cached copy is returned and `StaleCacheBanner` announces "Offline — showing cached data saved <date>" via `bloodRequestCacheStatusProvider` (Home, My Requests) and `donorCacheStatusProvider` (Home, Donor Profile).

**Docs & reproducibility:**

- `README.md` documents Firebase setup and how to start the included matching server (`dart run tools/matching_server.dart --port 8080`), verify `/health`, call `POST /v1/matching/donors`, and point the app at it with `--dart-define=MATCHING_API_BASE_URL`.
- `RELEASE.md`, `PRIVACY.md`, `ACCESSIBILITY.md` contain honest first-pass checklists (`#37`); `AI_USAGE.md` records M2 AI assistance per member.

### Not Done (carried into the final milestone)

- Final release polish from `RELEASE.md`: custom launcher icon, custom splash screen, finalized application ID, dev/prod flavors, dark theme, Amharic localization, full TalkBack / 200% text-scale device audit, signed release build, and deployment.
- Push notifications and AI smart notifications (proposed for the final milestone; Cloud Functions require the paid Blaze plan).
- On-device full 8-story walkthrough (sign-out/wrong-password, respond/duplicate-blocked, and mark-fulfilled paths still to be logged; auth/profile/create-request/restart/REST-nearby-donors/offline-retry verified on SM A065F on 2026-12-27 — see section 5).
- **`StaleCacheBanner` offline trigger:** because Firestore offline persistence (`Settings(persistenceEnabled: true)`) serves cached reads without throwing, the `Cached*Repository` catch block and `StaleCacheBanner` do not trigger on Airplane mode alone (tested on SM A065F, 2026-12-27). Offline data still stayed intact.

### Data-source map (frozen in #25)

| #   | M2 user story                                           | Primary source                                           | Repository interface → methods                                                                                                                                     | Owner   | Work     |
| --- | ------------------------------------------------------- | -------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------- | -------- |
| 1   | Register / sign in; session survives restart            | **Firebase** (Auth)                                      | `AuthRepository` → `currentUser`, `signIn`, `register`, `signOut`; `UserRepository` → `getUser`, `saveUser`; `SessionStore` → `readUserId`, `writeUserId`, `clear` | Siham   | #30, #31 |
| 2   | Donor profile (blood type, area, availability)          | **Firebase** (Firestore `donorProfiles`)                 | `DonorRepository` → `getDonorProfile`, `getByUserId`, `getAvailableDonors`, `saveDonorProfile`; cached by `LocalCache`                                             | Liya    | #33      |
| 3   | Post a blood request / see my requests                  | **Firebase** (Firestore `bloodRequests`)                 | `BloodRequestRepository` → `saveRequest`, `getRequest`, `getRequestsByRequester`, `getOpenRequests`; cached by `LocalCache`                                        | Wangari | #32      |
| 4   | Nearby donors matching the blood type                   | **REST**                                                 | `MatchingRepository.findDonorsFor(request)` — ranked best match first                                                                                              | Mahder  | #28, #29 |
| 5   | Donor sees open requests near them, matching their type | **Local** (Drift cache of open requests; Firestore sync) | `BloodRequestRepository.getOpenRequests` + `LocalCache` → `readOpenRequests`, `writeOpenRequests`; client-side type/area filter                                    | Maedot  | #26, #27 |
| 6   | Respond to a request                                    | **Firebase** (Firestore `requestResponses`)              | `RequestResponseRepository` → `getResponses(requestId)`, `respondToRequest({requestId, donorId})`                                                                  | Wangari | #32      |
| 7   | Suggest the most suitable donors                        | **REST**                                                 | `MatchingRepository.findDonorsFor(request)` (same ranked response; no separate method)                                                                             | Mahder  | #28, #29 |
| 8   | Mark a request fulfilled                                | **Firebase** (Firestore `bloodRequests`)                 | `BloodRequestRepository.saveRequest(request.copyWith(status: fulfilled))`                                                                                          | Wangari | #32      |

---

## 2. Team Contributions & Pull Requests

20 pull requests were merged after the `m1` tag (#39–#58), with 0 unreviewed merges; all 5 members authored and reviewed PRs.

| Member             | GitHub         | PRs authored (Milestone 2)                                                                                                                                                                                                                                                                                                                                                        | PRs reviewed                                                   |
| ------------------ | -------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------- |
| **Mahder Kassaw**  | `MahderK`      | [#39](https://github.com/MahderK/dono_here/pull/39), [#40](https://github.com/MahderK/dono_here/pull/40), [#41](https://github.com/MahderK/dono_here/pull/41), [#49](https://github.com/MahderK/dono_here/pull/49), [#51](https://github.com/MahderK/dono_here/pull/51)                                                                                                           | Reviewed teammates' PRs; no PR merged without a review comment |
| **Maedot Berhanu** | `Maedotbbb`    | [#45](https://github.com/MahderK/dono_here/pull/45), [#46](https://github.com/MahderK/dono_here/pull/46), [#47](https://github.com/MahderK/dono_here/pull/47), [#52](https://github.com/MahderK/dono_here/pull/52), [#56](https://github.com/MahderK/dono_here/pull/56), [#57](https://github.com/MahderK/dono_here/pull/57), [#58](https://github.com/MahderK/dono_here/pull/58) | Reviewed teammates' PRs; no PR merged without a review comment |
| **Liya Belay**     | `LeaBelay`     | [#42](https://github.com/MahderK/dono_here/pull/42), [#53](https://github.com/MahderK/dono_here/pull/53), [#54](https://github.com/MahderK/dono_here/pull/54)                                                                                                                                                                                                                     | Reviewed teammates' PRs; no PR merged without a review comment |
| **Wangari Dereje** | `Wangari`      | [#43](https://github.com/MahderK/dono_here/pull/43), [#50](https://github.com/MahderK/dono_here/pull/50), [#55](https://github.com/MahderK/dono_here/pull/55)                                                                                                                                                                                                                     | Reviewed teammates' PRs; no PR merged without a review comment |
| **Siham Tewekel**  | `siham-collab` | [#44](https://github.com/MahderK/dono_here/pull/44), [#48](https://github.com/MahderK/dono_here/pull/48), [#58](https://github.com/MahderK/dono_here/pull/58)                                                                                                                                                                                                                     | Reviewed teammates' PRs; no PR merged without a review comment |

### Individual Contributions

- **Mahder Kassaw:** Froze the M2 story → data-source → interface map and `MatchingRepository` / `RequestResponseRepository` split (#39), defined the `POST /v1/matching/donors` DTO/mapper/typed exceptions (#40), added `AppConfig.matchingApiBaseUrl` and `RestMatchingRepository` with tests (#49, #51), initialized Firebase in `main.dart`, persisted Firebase sessions, and implemented the bundled REST matching server (`tools/matching_server.dart`, `tools/matching_service.dart`, `tools/matching_donors.json`) and its HTTP tests.
- **Maedot Berhanu:** Built the Drift `AppDatabase` and `DriftLocalCacheService` plus `SharedPreferencesService` foundation (#45), added `CachedBloodRequestRepository` / `CachedDonorRepository` and `StaleCacheBanner` (#46), replaced raw exception strings with shared accessible loading/error/empty states (#47), wrote the first-pass `RELEASE.md` / `PRIVACY.md` / `ACCESSIBILITY.md` checklists (#52), fixed the missing `'id': user.id` in the Firestore user map (#56), connected the cache decorators to the Firestore remotes in `main.dart` / `firestore_request_overrides.dart`, and updated `MILESTONE.md`.
- **Liya Belay:** Implemented `FirestoreAdapter`, donor-profile and user mappers, `FirestoreDonorRepository`, `FirestoreUserRepository`, and their fake-adapter tests (#42, #53, #54), and connected the donor profile screen to Cloud Firestore with retry/empty states.
- **Wangari Dereje:** Introduced `RequestResponseRepository` (#43), implemented `FirestoreBloodRequestRepository`, `FirestoreRequestResponseRepository`, `FirebaseFirestoreAdapter`, request mappers and tests (#50), and wired Firestore requests and responses into the running app (#55).
- **Siham Tewekel:** Wrote the TA-ready setup README and aligned the Dart/Flutter SDK constraints (#44), authored `firestore.rules`, `firestore.indexes.json`, and Firebase project setup (#48), and contributed to the M2 `AI_USAGE.md` entries (#58).

---

## 3. Group Self-Score (Mini-Rubric)

| Criterion                                                   | Max | Self-Score     | Evidence                                                                                                                                                                                                                                                                                                                                                 |
| ----------------------------------------------------------- | --- | -------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Local persistence (session + offline lists survive restart) | 2   | 2              | `SharedPreferencesSessionStore` + Firebase Auth session; Drift `AppDatabase` wired into `main.dart` via `CachedDonorRepository` / `CachedBloodRequestRepository` around the Firestore remotes, with `StaleCacheBanner` offline status; unit tests in `test/core/providers/`, `test/data/repositories/cached_repositories_test.dart`, `test/data/local/`. |
| Data sources (Firebase + runnable REST service)             | 2   | 2              | Firebase Auth and Firestore `users`, `donorProfiles`, `bloodRequests`, `requestResponses` with committed security rules; bundled runnable matching server in `tools/` consumed by `RestMatchingRepository`, verified end to end in `test/tools/matching_server_test.dart`.                                                                               |
| Tests, analyzer, and coverage                               | 2   | 2              | `flutter analyze --fatal-infos`: no issues; `flutter test`: 165 passed; `flutter test --coverage`: 79.9% line coverage excluding generated files (63.1% including them).                                                                                                                                                                                 |
| README / setup reproducibility                              | 1   | 1              | `README.md` gives Flutter prerequisites, Firebase setup, exact commands to start and curl the included matching server, `--dart-define` instructions for emulator/desktop/LAN/deployed, and error behavior.                                                                                                                                              |
| Individual oral check (recorded per member)                 | 3   | _(Pending TA)_ | Assessed individually by the TA; individual check postponed to the lab.                                                                                                                                                                                                                                                                                  |

**Group Deliverable Self-Score:** 7 / 7 _(+ 3 points pending individual oral check)_

---

## 4. One Thing We Will Change Before Final Submission

Finish the open release checks in `RELEASE.md` and `ACCESSIBILITY.md` (custom launcher icon, splash screen, final application ID, dark theme, localization, and on-device TalkBack/font-scale audit), and perform a final physical-device restart check with the now-wired Drift cache before creating the final submission tag.

---

## 5. Verification Output

### `flutter analyze --fatal-infos`

```text
Analyzing dono_here...
No issues found!
```

### `flutter test`

```text
00:52 +165: All tests passed!
```

### Coverage command and figure

```bash
flutter test --coverage
```

Line coverage from `coverage/lcov.info`: **79.9% excluding generated files** (`*.g.dart`, `*.freezed.dart`: 1423/1780 lines), **63.1% including generated files** (1707/2707 lines).

### Matching server smoke check

```bash
dart run tools/matching_server.dart --port 8080
curl http://localhost:8080/health
# {"status":"ok","service":"dono-here-matching","donors":7}
```

`flutter test test/tools/matching_server_test.dart` binds a real `HttpServer` and calls it through `RestMatchingRepository` (health, ranked matches, and structured 400 errors).

### Physical-device restart & REST verification (Issue #60 / F1)

- **Device:** Samsung SM A065F (`android-arm64`, Android 16 / API 36), tested on 2026-12-27 on branch `fix/m2-findings` (commit `232fc58`).
- **Services:** Live Firebase project (`dono-here-8e9dc`) + bundled REST matching server (`dart run tools/matching_server.dart --port 8080`, reached via `--dart-define=MATCHING_API_BASE_URL=http://192.168.1.6:8080`).
- **Steps performed:**
  1. Verified `http://192.168.1.6:8080/health` returned `{"status":"ok","service":"dono-here-matching","donors":7}`.
  2. Saved Donor Profile (`O+`, area `Bole`, available & visible ON).
  3. Created Blood Request (`Tikur Anbessa Hospital`, area `Bole`, blood type `O+`, `2` units, `Critical` urgency).
  4. Opened **Nearby Donors** and confirmed 3 ranked matches from the live REST server: `O+ Bole (Same area)`, `O+ Bole (Same area)`, and `O- Kazanchis` (unavailable `donor-5` excluded).
  5. Force-closed the app from Android Recent Apps and reopened it.
  6. Turned on **Airplane mode**, force-closed & reopened, checked **My Requests**, **Donor Profile**, and **Nearby Donors**.
  7. Turned **Airplane mode** off and tapped **Try again** on **Nearby Donors**.
- **Observed results:**
  - **Session persistence:** **Pass** — remained signed in after relaunch.
  - **Request & donor profile persistence:** **Pass** — `Tikur Anbessa Hospital` remained in **My Requests** and `O+ / Bole` remained in **Donor Profile** after full close & reopen, and remained visible offline in Airplane mode.
  - **REST offline error & retry:** **Pass** — **Nearby Donors** showed `"Could not connect to the matching service. Check your connection and try again."` in Airplane mode, and tapping **Try again** after reconnecting loaded all 3 ranked donors.
  - **`StaleCacheBanner` observation (honest note):** No `"Offline — showing cached data saved ..."` banner appeared in Airplane mode because Firestore's built-in offline persistence (`Settings(persistenceEnabled: true)`) served cached reads without throwing, so the `Cached*Repository` catch block did not trigger. The Drift fallback path remains covered by automated tests in `test/core/providers/` and `test/data/repositories/cached_repositories_test.dart`.

---

---

# Milestone 1 — Dono Here _(archived, tag `m1`)_

## 1. What Is Done / Not Done

### Done

- **T0 — Repo & Flutter bootstrap:** Feature-first folder structure, `flutter_riverpod`, `go_router`, `freezed`, and strict linting configured.
- **T1 — Core navigation & app shell:** All 7 proposal screens reachable via `go_router` with `StatefulShellRoute.indexedStack` bottom navigation and `:id` path parameters.
- **T2 — Domain models & repositories:** `freezed` models (`User`, `DonorProfile`, `BloodRequest`, `RequestResponse`) and in-memory repository implementations behind abstract interfaces.
- **T3 — Auth feature:** In-memory sign-in/register flow, current-user Riverpod state, and router redirect guard.
- **T4 — Donor profile:** Create/edit donor profile (blood type, area, availability) persisted in memory via repository provider.
- **T5 — Create request & My requests:** Form to post blood requests and filtered list of the current user's requests.
- **T6 — Home, Request detail, respond/fulfill:** Open requests feed, detail view via `:id` param, donor respond action, and requester mark-fulfilled action.
- **T7 — Nearby donors & matching:** Compatible available donor filtering and suggestion ordering for a request.
- **T8 — Tests & analyzer cleanup:** Unit and widget test suite added; analyzer and tests passing.
- **T9 — Documentation:** `MILESTONE.md` and `AI_USAGE.md` completed.

### Not Done

- None for Milestone 1 scope. (Persistent backend/Firebase integration, real GPS distance calculation, and push notifications were planned for Milestone 2.)

---

## 2. Team Contributions & Pull Requests

| Member             | GitHub         | PRs Authored                                                                                                                                                                                                                                                                            | PRs Reviewed                                                                                                                                                                                                       |
| ------------------ | -------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Mahder Kassaw**  | `MahderK`      | [#13](https://github.com/MahderK/dono_here/pull/13), [#15](https://github.com/MahderK/dono_here/pull/15), [#19](https://github.com/MahderK/dono_here/pull/19) _(+ commits in [#20](https://github.com/MahderK/dono_here/pull/20), [#21](https://github.com/MahderK/dono_here/pull/21))_ | [#14](https://github.com/MahderK/dono_here/pull/14), [#17](https://github.com/MahderK/dono_here/pull/17), [#20](https://github.com/MahderK/dono_here/pull/20), [#22](https://github.com/MahderK/dono_here/pull/22) |
| **Maedot**         | `Maedotbbb`    | [#14](https://github.com/MahderK/dono_here/pull/14), _(docs PR)_                                                                                                                                                                                                                        | [#13](https://github.com/MahderK/dono_here/pull/13), [#17](https://github.com/MahderK/dono_here/pull/17), [#21](https://github.com/MahderK/dono_here/pull/21)                                                      |
| **Siham Tewekel**  | `siham-collab` | [#20](https://github.com/MahderK/dono_here/pull/20), [#21](https://github.com/MahderK/dono_here/pull/21)                                                                                                                                                                                | [#13](https://github.com/MahderK/dono_here/pull/13), [#15](https://github.com/MahderK/dono_here/pull/15), [#16](https://github.com/MahderK/dono_here/pull/16), [#19](https://github.com/MahderK/dono_here/pull/19) |
| **Liya Belay**     | `LeaBelay`     | [#18](https://github.com/MahderK/dono_here/pull/18), [#22](https://github.com/MahderK/dono_here/pull/22)                                                                                                                                                                                | [#14](https://github.com/MahderK/dono_here/pull/14), [#16](https://github.com/MahderK/dono_here/pull/16), [#19](https://github.com/MahderK/dono_here/pull/19)                                                      |
| **Wangari Dereje** | `wang-i`       | [#16](https://github.com/MahderK/dono_here/pull/16), [#17](https://github.com/MahderK/dono_here/pull/17)                                                                                                                                                                                | [#15](https://github.com/MahderK/dono_here/pull/15), [#18](https://github.com/MahderK/dono_here/pull/18)                                                                                                           |

### Individual Contributions

- **Mahder Kassaw:** Bootstrapped the Flutter app, dependencies, feature-first skeleton, `project.yaml`, and proposal sections (#13). Defined `freezed` domain models, repository interfaces, in-memory stores with seed data, Riverpod providers, and unit tests (#15). Implemented nearby donor matching/sorting logic, Nearby Donors screen, and tests (#19). Contributed auth redirect/localizations fixes, M1 demo flow integration, and merge conflict resolution (#20, #21).
- **Maedot:** Implemented the `go_router` navigation architecture, `StatefulShellRoute.indexedStack` bottom navigation shell, route constants, and all 7 placeholder screens (#14). Compiled and finalized Milestone 1 documentation (`MILESTONE.md`, `AI_USAGE.md`) and resolved `material_ui` deprecation imports across the codebase.
- **Siham Tewekel:** Implemented the Sign In / Register screen with form validation, loading/error states, `AuthNotifier` in Riverpod, `register` repository method, and router auth redirect (#20). Wrote unit/widget tests using `ProviderScope` overrides and cleaned up analyzer warnings/infos (#21). Coordinated `MILESTONE.md` and `AI_USAGE.md` contributions.
- **Liya Belay:** Implemented the Donor Profile form with Riverpod draft/validation/save state, shared blood-type/Addis Ababa area helpers, and unit tests (#18). Implemented the donor-side Home blood-type/urgency filter, profile prompt, Request Detail Respond section with eligibility rules, and unit/widget tests (#22).
- **Wangari Dereje:** Implemented the Create Request form and My Requests list connected to request repositories (#16). Implemented the requester-side Home open requests list, Request Detail screen, and Mark as Fulfilled functionality (#17).

---

## 3. Group Self-Score (Milestone 1)

| Criterion                                                     | Max | Self-Score     | Evidence                                                                                                                                                              |
| ------------------------------------------------------------- | --- | -------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| All proposed screens present and navigable                    | 3   | 3              | All 7 proposal screens wired in `go_router` with `StatefulShellRoute.indexedStack` bottom navigation and `:id` path parameters (PR #14, #16–#22).                     |
| Feature-first structure; state in providers, not widgets      | 2   | 2              | `lib/core` and `lib/features/<feature>/{domain,data,presentation}`, with `freezed` models, abstract in-memory repositories, and Riverpod providers (PR #13, #15–#22). |
| Tests present; analyser and tests clean                       | 1   | 1              | Unit and widget tests cover repositories, providers, and UI flows; `flutter analyze --fatal-infos` and `flutter test` pass (PR #15, #18–#22).                         |
| Repository hygiene: branches, pull requests, readable history | 1   | 1              | Feature branches, reviewed by teammates, merged via PRs (#13–#22).                                                                                                    |
| Individual oral check (recorded per member)                   | 3   | _(Pending TA)_ | Assessed individually by the TA in the lab following Milestone 1.                                                                                                     |

**Milestone 1 Group Deliverable Self-Score:** 7 / 7 _(+ 3 points pending individual oral check)_

---

## 4. One Thing We Changed Before Milestone 2

Wrote unit and widget tests alongside each feature PR and aligned on `.gitignore` and Flutter SDK/import conventions upfront so every branch stayed clean and passed `flutter analyze --fatal-infos` before review.

---

## 5. Verification Output (Milestone 1)

### `flutter analyze --fatal-infos`

```text
Analyzing dono_here...
No issues found! (ran in 5.2s)
```

### `flutter test`

```text
00:24 +65: All tests passed!
```

## Firestore security rules tests (F5)

Command:

```bash
npx -y firebase-tools@14 emulators:exec --only firestore --project demo-donohere "npm --prefix rules_test test"
```

Output (30 December 2026):

```
ℹ tests 7
ℹ suites 0
ℹ pass 7
ℹ fail 0
ℹ cancelled 0
ℹ skipped 0
ℹ todo 0
ℹ duration_ms 1722.686208
```
