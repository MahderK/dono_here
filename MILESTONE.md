# Milestone 1 — Dono Here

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
- None for Milestone 1 scope. (Persistent backend/Firebase integration, real GPS distance calculation, and push notifications are planned for Milestone 2.)

---

## 2. Team Contributions & Pull Requests

| Member | GitHub | PRs Authored | PRs Reviewed |
|---|---|---|---|
| **Mahder Kassaw** | `MahderK` | [#13](https://github.com/MahderK/dono_here/pull/13), [#15](https://github.com/MahderK/dono_here/pull/15), [#19](https://github.com/MahderK/dono_here/pull/19) *(+ commits in [#20](https://github.com/MahderK/dono_here/pull/20), [#21](https://github.com/MahderK/dono_here/pull/21))* | [#14](https://github.com/MahderK/dono_here/pull/14), [#17](https://github.com/MahderK/dono_here/pull/17), [#20](https://github.com/MahderK/dono_here/pull/20), [#22](https://github.com/MahderK/dono_here/pull/22) |
| **Maedot** | `Maedotbbb` | [#14](https://github.com/MahderK/dono_here/pull/14), *(docs PR)* | [#13](https://github.com/MahderK/dono_here/pull/13), [#17](https://github.com/MahderK/dono_here/pull/17), [#21](https://github.com/MahderK/dono_here/pull/21) |
| **Siham Tewekel** | `siham-collab` | [#20](https://github.com/MahderK/dono_here/pull/20), [#21](https://github.com/MahderK/dono_here/pull/21) | [#13](https://github.com/MahderK/dono_here/pull/13), [#15](https://github.com/MahderK/dono_here/pull/15), [#16](https://github.com/MahderK/dono_here/pull/16), [#19](https://github.com/MahderK/dono_here/pull/19) |
| **Liya Belay** | `LeaBelay` | [#18](https://github.com/MahderK/dono_here/pull/18), [#22](https://github.com/MahderK/dono_here/pull/22) | [#14](https://github.com/MahderK/dono_here/pull/14), [#16](https://github.com/MahderK/dono_here/pull/16), [#19](https://github.com/MahderK/dono_here/pull/19) |
| **Wangari Dereje** | `wang-i` | [#16](https://github.com/MahderK/dono_here/pull/16), [#17](https://github.com/MahderK/dono_here/pull/17) | [#15](https://github.com/MahderK/dono_here/pull/15), [#18](https://github.com/MahderK/dono_here/pull/18) |

### Individual Contributions

- **Mahder Kassaw:** Bootstrapped the Flutter app, dependencies, feature-first skeleton, `project.yaml`, and proposal sections (#13). Defined `freezed` domain models, repository interfaces, in-memory stores with seed data, Riverpod providers, and unit tests (#15). Implemented nearby donor matching/sorting logic, Nearby Donors screen, and tests (#19). Contributed auth redirect/localizations fixes, M1 demo flow integration, and merge conflict resolution (#20, #21).
- **Maedot:** Implemented the `go_router` navigation architecture, `StatefulShellRoute.indexedStack` bottom navigation shell, route constants, and all 7 placeholder screens (#14). Compiled and finalized Milestone 1 documentation (`MILESTONE.md`, `AI_USAGE.md`) and resolved `material_ui` deprecation imports across the codebase.
- **Siham Tewekel:** Implemented the Sign In / Register screen with form validation, loading/error states, `AuthNotifier` in Riverpod, `register` repository method, and router auth redirect (#20). Wrote unit/widget tests using `ProviderScope` overrides and cleaned up analyzer warnings/infos (#21). Coordinated `MILESTONE.md` and `AI_USAGE.md` contributions.
- **Liya Belay:** Implemented the Donor Profile form with Riverpod draft/validation/save state, shared blood-type/Addis Ababa area helpers, and unit tests (#18). Implemented the donor-side Home blood-type/urgency filter, profile prompt, Request Detail Respond section with eligibility rules, and unit/widget tests (#22).
- **Wangari Dereje:** Implemented the Create Request form and My Requests list connected to request repositories (#16). Implemented the requester-side Home open requests list, Request Detail screen, and Mark as Fulfilled functionality (#17).

---

## 3. Group Self-Score (Mini-Rubric)

| Criterion | Max | Self-Score | Evidence |
|---|---|---|---|
| All proposed screens present and navigable | 3 | 3 | All 7 proposal screens (`/sign-in`, `/home`, `/profile`, `/my-requests`, `/requests/new`, `/requests/:id`, `/requests/:id/donors`) are wired in `go_router` with `StatefulShellRoute.indexedStack` bottom navigation and `:id` path parameters (PR #14, #16–#22). |
| Feature-first structure; state in providers, not widgets | 2 | 2 | The codebase follows `lib/core` and `lib/features/<feature>/{domain,data,presentation}`, with `freezed` models, abstract in-memory repositories, and all application state managed in Riverpod providers (PR #13, #15–#22). |
| Tests present; analyser and tests clean in the pasted output | 1 | 1 | Unit and widget tests cover repositories, providers, and UI flows, and both `flutter analyze --fatal-infos` and `flutter test` pass cleanly in the pasted output below (PR #15, #18–#22). |
| Repository hygiene: branches, pull requests, readable history | 1 | 1 | All work was developed on dedicated feature branches, reviewed by teammates, and merged via pull requests (#13–#22) with clear commit messages and no direct commits to `main`. |
| Individual oral check (recorded per member) | 3 | *(Pending TA)* | To be assessed individually by the TA in the lab following the Milestone 1 deadline. |

**Group Deliverable Self-Score:** 7 / 7 *(+ 3 points pending individual oral check)*

---

## 4. One Thing We Will Change Before Milestone 2

Write unit and widget tests alongside each feature PR and align on `.gitignore` and Flutter SDK/import conventions upfront so every branch stays clean and passes `flutter analyze --fatal-infos` before review.

---

## 5. Verification Output

### `flutter analyze --fatal-infos`
```text
Analyzing dono_here...                                                  
No issues found! (ran in 5.2s)
```

### `flutter test`
```text
00:24 +65: All tests passed!     

```

---

## Milestone 2 — Frozen data-source map

_Frozen for [#25](https://github.com/MahderK/dono_here/issues/25) on 2026-12-13. One primary source per story; the local cache is secondary unless listed as primary._

| # | M2 user story | Primary source | Repository interface → methods | Owner | Work |
|---|---|---|---|---|---|
| 1 | Register / sign in; session survives restart | **Firebase** (Auth) | `AuthRepository` → `currentUser`, `signIn`, `register`, `signOut`; `UserRepository` → `getUser`, `saveUser`; `SessionStore` → `readUserId`, `writeUserId`, `clear` | Siham | #30, #31 |
| 2 | Donor profile (blood type, area, availability) | **Firebase** (Firestore `donorProfiles`) | `DonorRepository` → `getDonorProfile`, `getByUserId`, `getAvailableDonors`, `saveDonorProfile`; cached by `LocalCache` | Liya | #33 |
| 3 | Post a blood request / see my requests | **Firebase** (Firestore `bloodRequests`) | `BloodRequestRepository` → `saveRequest`, `getRequest`, `getRequestsByRequester`, `getOpenRequests`; cached by `LocalCache` | Wangari | #32 |
| 4 | Nearby donors matching the blood type | **REST** | `MatchingRepository.findDonorsFor(request)` — ranked best match first | Mahder | #28, #29 |
| 5 | Donor sees open requests near them, matching their type | **Local** (Drift cache of open requests; Firestore sync) | `BloodRequestRepository.getOpenRequests` + `LocalCache` → `readOpenRequests`, `writeOpenRequests`; client-side type/area filter | Maedot | #26, #27 |
| 6 | Respond to a request | **Firebase** (Firestore `requestResponses`) | `RequestResponseRepository` → `getResponses(requestId)`, `respondToRequest({requestId, donorId})` | Wangari | #32 |
| 7 | Suggest the most suitable donors | **REST** | `MatchingRepository.findDonorsFor(request)` (same ranked response; no separate method) | Mahder | #28, #29 |
| 8 | Mark a request fulfilled | **Firebase** (Firestore `bloodRequests`) | `BloodRequestRepository.saveRequest(request.copyWith(status: fulfilled))` | Wangari | #32 |

### Interface changes frozen for M2

- Split `MatchingRepository` into REST-only matching and a separate Firestore response repository, because story 6 is Firebase while stories 4 and 7 are REST:

```dart
abstract interface class MatchingRepository {
  Future<List<DonorProfile>> findDonorsFor(BloodRequest request);
}

abstract interface class RequestResponseRepository {
  Future<List<RequestResponse>> getResponses(String requestId);
  Future<RequestResponse> respondToRequest({
    required String requestId,
    required String donorId,
  });
}
```

- `AuthRepository`, `DonorRepository`, `UserRepository`, and `BloodRequestRepository` keep their current signatures. `saveRequest` remains the create **and** status-update path; no `updateStatus` method is needed.
- `SessionStore` (#31) and `LocalCache` (#26/#27) are the only new infrastructure interfaces. Screens must not touch Drift, shared_preferences, Firebase, or `http` directly.
- The in-memory implementations, providers, and tests for the `MatchingRepository` / `RequestResponseRepository` split are updated in #29 and #32.

### Owners and reviews

Owners match #24, and no member owns two primary data-source types: Mahder = REST; Siham = Firebase Auth + session; Wangari = Firestore requests/responses; Liya = Firestore donors/users; Maedot = local persistence + UI states. The #24 review matrix applies, and every PR needs a real review comment, not just an approval.

### Setup decisions and open items

- **REST base URL:** read from `--dart-define=MATCHING_API_BASE_URL` through `AppConfig.matchingApiBaseUrl`; the default is `http://10.0.2.2:8080` for the Android emulator (`http://localhost:8080` for iOS/desktop). The endpoint contract is specified in #28.
- **Firebase project:** still to be created by Siham in #30 on the free Spark plan (Auth + Cloud Firestore only). The project ID, FlutterFire config, and rules will be recorded there.
- **Authored issues / reviews:** all M2 issues were opened by Mahder. If “authored issue” is literal, Siham, Wangari, Liya, and Maedot each need to open one issue. M2 review evidence is collected as PRs merge and is checked in #38.

### Local persistence (Issue #26)

- **Database file:** `dono_here_cache` (SQLite via `drift_flutter` in the platform's application documents/data directory). Tests use `AppDatabase.inMemory()` with no disk I/O.
- **What is cached in Drift:** `CachedBloodRequests` (open requests and requester requests with `cachedAt`) and `CachedDonorProfiles` (donor profiles with `cachedAt`).
- **What is stored in `shared_preferences`:** lightweight session and preference flags only (`session.is_signed_in`, `session.current_user_id`, `settings.preferred_locale`) via `PreferencesService`. Large lists are never stored in prefs.
- **Boundary:** repositories depend on `LocalCacheService` (`lib/data/local/local_cache_service.dart`) and `PreferencesService` (`lib/data/local/preferences_service.dart`) without touching Drift APIs directly; widgets never open the DB or prefs directly.

### Manual restart check (Issue #27)

- **Device:** Samsung SM A065F (`android-arm64`, Android 16 / API 36), tested on 2026-12-23 on branch `fix/firebase-auth-user-id` (with PR #56 `'id': user.id` fix, Firebase Email/Password Auth enabled, and `firestore.rules` published).
- **Steps performed:**
  1. Registered a new Firebase Auth account and confirmed login succeeded.
  2. Created a blood request (`Test Hospital`, area `Bole`, blood type `O+`, `1` unit, `medium` urgency) and confirmed it appeared in **My Requests**.
  3. Fully closed the app from Android Recent Apps and reopened it.
- **Observed result:**
  - **Session persisted:** user remained signed in after relaunch (via Firebase Auth + `SharedPreferencesSessionStore`).
  - **Blood request not persisted on live screen:** the newly created request was no longer listed after reopening because `lib/core/providers/repository_providers.dart` still wraps `InMemoryBloodRequestRepository` (not the Firestore repos from #42/#50 yet).
- **Automated cache proof:** `test/data/repositories/cached_repositories_test.dart` verifies that saving a request writes to Drift SQLite (`AppDatabase.inMemory()`), survives recreating the repository against an offline remote, and sets `CacheStatus.offline` with `cachedAt`. Once Firestore repositories are wired into `repository_providers.dart`, the same `Cached*Repository` decorators persist remote reads/writes across full app restarts.

