# DonoHere — Final Presentation Deck & Prep Guide (F11, #70)

**Format:** 12-minute team presentation + 5-minute Q&A · **Slides:** 7 (≤ 8 max) · **Every member speaks**

---

## Slide Deck (7 Slides)

### Slide 1 — Problem & Users *(Mahder, 1 min)*
- **DonoHere** connects blood **requesters** and compatible **donors** in Addis Ababa quickly and transparently.
- **Problem:** Urgent blood needs are still coordinated through fragmented phone calls and group chats, making compatibility, area, and availability hard to verify.
- **Users:**
  - **Requesters** posting urgent blood requests and tracking responses.
  - **Donors** managing blood type, area, and availability to respond fast.

### Slide 2 — Live Demo Path *(Mahder 1 min · Liya 1.5 min · Wangari 1.5 min)*
1. **Auth & session persistence (Story 1):** Sign in / register → restart stays signed in.
2. **Donor flow + Device GPS (Stories 2 & 5, F2):** Tap **"Use my current location"** (`ACCESS_COARSE_LOCATION`) → fills nearest Addis Ababa area & rounded coords into draft → save.
3. **Request flow + AI Assist (Stories 3 & 8, F3):** Create request → open **Request Detail** → generate outreach draft (consent dialog + editable preview + disclosure) → mark fulfilled.
4. **REST Matching (Stories 4 & 7):** Open **Nearby Donors** → ranked compatible donors from `tools/matching_server.dart`.
5. **Error case:** Airplane mode / REST unreachable → friendly message + **Try again**; invalid form input → inline validation.

### Slide 3 — Architecture *(Maedot, 1.5 min)*
```mermaid
flowchart LR
  UI["Screens (lib/features/*)"] --> P["Riverpod Providers"]
  P --> D["Domain Interfaces & Freezed Models"]
  D --> FS["Firebase Auth + Firestore"]
  D --> C["Drift Cache (Cached*Repository)"]
  D --> R["REST Matching Server (tools/)"]
  P --> L["LocationService (F2)"]
  P --> AI["AiAssistService (F3)"]
```
- **Proud of:** Clean repository/service interfaces — every data source, GPS, and AI feature is swapped with fakes in tests.
- **Would change:** Wire a connectivity check into `StaleCacheBanner` (since Firestore offline persistence serves reads without throwing in Airplane mode).

### Slide 4 — Device (F2), AI (F3) & Accessibility (F7) *(Liya 1 min · Wangari 1 min · Maedot 1 min)*
- **Device (F2):** Coarse-only `ACCESS_COARSE_LOCATION`; distinct messages & recovery buttons for denied, permanently denied, service disabled, timeout, unknown, and outside Addis Ababa.
- **AI (F3):** On-device `TemplateAiAssistService` (zero cost, no API key, no personal data leaves phone); explicit consent dialog, disclosure line, output validator, editable preview — never auto-acts.
- **Accessibility (F7):** Light & dark themes (`ThemeMode.system`), responsive 360 px / 900 px & 200% text-scale fixes, `Semantics` live regions, `meetsGuideline` checks.

### Slide 5 — Testing, CI & Process *(Siham, 1.5 min)*
- **Unit & widget tests:** 207+ passing tests covering domain, Firestore mappers/repos, Drift cache, REST server, Location fake, AI fake, and shared UI states.
- **Rules & integration tests (F5):** `rules_test/` **7/7 passing** against Firestore emulator; `integration_test/stories_test.dart` for stories 1–8.
- **Coverage & CI:** M2 baseline **79.9%** excluding generated files (target ≥ 60%); GitHub Actions CI in PR `#79` (`ci/final-workflow`).
- **Process:** Every PR reviewed by a teammate with concrete comments, merge commits only, zero direct commits to `main`. *(Update final CI run URL & test count before presenting.)*

### Slide 6 — Honest Reflection & AI Usage *(Siham 0.5 min · All)*
- **Real bugs caught by testing on hardware (Samsung SM A065F):**
  - Missing `'id': user.id` in `FirebaseAuthRepository._userToMap()` (fixed in PR `#56`).
  - Firebase Auth `localhost` → `10.0.2.2` remapping & Android debug cleartext block during emulator testing.
  - `StaleCacheBanner` silent in Airplane mode because Firestore offline cache answered without throwing.
- **AI usage:** Documented per member and generated file in `AI_USAGE.md` (with errors caught & how verified).

### Slide 7 — Q&A / Backup
- **Live services checklist:** Firebase project `dono-here-8e9dc` · `dart run tools/matching_server.dart --port 8080`
- **Tags:** `proposal` · `m1` · `m2` · `final`

---

## Speaking Slots (12 min total + 5 min Q&A)

| Member | Time | Focus |
|---|---|---|
| **Mahder Kassaw** | **2.0 min** | Slide 1 (problem/users) + Slide 2 intro (auth & demo setup) |
| **Liya Belay** | **2.5 min** | Donor flow, F2 GPS location & permission outcomes |
| **Wangari Dereje** | **2.5 min** | Request flow, F3 AI Request Assist (consent/disclosure/validation) |
| **Maedot Berhanu** | **2.5 min** | Slide 3 (architecture, Drift cache) + accessibility & dark theme |
| **Siham Tewekel** | **2.0 min** | Testing, rules tests, CI, user test & honest reflection |
| **Buffer** | **0.5 min** | Transitions before Q&A |

---

## Demo Fallback Checklist

- [ ] Pre-signed-in test account ready on the demo phone (don't waste live time registering).
- [ ] Signed **production** APK installed on the demo phone (after F8).
- [ ] Backup **60–90s screen recording** of the full happy path + offline error state saved locally.
- [ ] Two timed rehearsals completed (target 11:00–11:30).

---

## Online Individual Check Prep (Trace · Place · Change)

Each pair picks one file **they did not write** and answers all three questions:
- **Trace:** *"What happens step-by-step with input X?"*
- **Place:** *"Why does this live in this layer/provider instead of a widget?"*
- **Change:** *"How would you modify it so that ...?"*

| Round | Member | Unfamiliar code to trace |
|---|---|---|
| 1 | Mahder | `lib/data/services/geolocator_location_service.dart` (F2) |
| 1 | Liya | `lib/data/services/template_ai_assist_service.dart` (F3) |
| 1 | Wangari | `lib/data/repositories/cached_blood_request_repository.dart` (#27) |
| 1 | Maedot | `lib/data/repositories/rest_matching_repository.dart` (#29) |
| 1 | Siham | `lib/data/firestore/firestore_donor_repository.dart` (#33) |
| 2 | Everyone | Swap one more file from M1 (`app_router.dart`, `auth_provider.dart`, `respond_providers.dart`). |
