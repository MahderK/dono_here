# User Test Report — DonoHere

> **Status: NOT COMPLETED.** The two external tester sessions were not run before the final deadline (30 December 2026), so the tester, task and problem sections below are intentionally left blank. No results have been invented. This is recorded as **not done** in `MILESTONE.md`.
>
> The sections below are kept as the template to fill in with real tester consent and observations. The appendix records an internal device check by team members; it is **not** a substitute for external testing.

---

## 1. Testers Recruited (2 External Testers)

| # | Name / Initials | Role | Date | Device & OS | Consent given? |
|---|---|---|---|---|---|
| 1 | *[To be completed]* | Donor | *[YYYY-MM-DD]* | *[Device / Android or iOS version]* | *[Yes / No]* |
| 2 | *[To be completed]* | Requester | *[YYYY-MM-DD]* | *[Device / Android or iOS version]* | *[Yes / No]* |

---

## 2. Three Concrete Tasks & Outcomes

### Tester 1 (Donor)
1. **Register / Sign in & set up Donor Profile (blood type, area, availability, visibility):**  
   - *Outcome:* *[To be completed]*
2. **Browse open requests on Home & open a compatible Request Detail:**  
   - *Outcome:* *[To be completed]*
3. **Respond to a request & verify duplicate-response protection / offline reopen:**  
   - *Outcome:* *[To be completed]*

### Tester 2 (Requester)
1. **Register / Sign in & post a new Blood Request:**  
   - *Outcome:* *[To be completed]*
2. **Open Nearby Donors for the request (REST matching service):**  
   - *Outcome:* *[To be completed]*
3. **View My Requests & mark a request Fulfilled:**  
   - *Outcome:* *[To be completed]*

---

## 3. Two Problems Found

### Problem 1
- **What went wrong:** *[To be completed from tester observation]*
- **Severity:** *[Blocker / Major / Minor]*
- **How reproduced:** *[Step-by-step reproduction]*

### Problem 2
- **What went wrong:** *[To be completed from tester observation]*
- **Severity:** *[Blocker / Major / Minor]*
- **How reproduced:** *[Step-by-step reproduction]*

---

## 4. What We Changed (or Honest Reason If Unfixed)

- **Problem 1:** *[PR link + re-test result, or honest reason why unfixed]*
- **Problem 2:** *[PR link + re-test result, or honest reason why unfixed]*

---

## Appendix: Verified Internal Device Check (Reference Only — Not External Testers)

Recorded in `MILESTONE.md` §5 on **2026-12-27** (`fix/m2-findings`, commit `232fc58`) using a **Samsung SM A065F** (`android-arm64`, Android 16 / API 36) against live Firebase (`dono-here-8e9dc`) and `tools/matching_server.dart`:

- **Tasks verified:** Saved Donor Profile (`O+`, `Bole`, available & visible), created Blood Request (`Tikur Anbessa Hospital`, `Bole`, `O+`, `2` units, `Critical`), viewed 3 ranked matches in **Nearby Donors**, force-closed & reopened in Airplane mode, and retried **Nearby Donors** after reconnecting.
- **Known issues already observed in the codebase (`MILESTONE.md`, `RELEASE.md`, `ACCESSIBILITY.md`):**
  1. **`StaleCacheBanner` does not appear in Airplane mode:** Firestore's `Settings(persistenceEnabled: true)` serves cached reads without throwing, so the `Cached*Repository` `catch` fallback is not triggered on Airplane mode alone (`MILESTONE.md` §5). *Unfixed by design / documented; Drift fallback path is covered by unit tests.*
  2. **200% font-scale / TalkBack device audit not yet completed:** `ACCESSIBILITY.md` flags potential `Row` label clipping at 200% text scale (`_InfoRow` width `160` in `request_detail_screen.dart`), and `darkTheme` is still missing in `lib/app.dart` on `main` (addressed in open PR #72). Re-checked on 30 December 2026 at `main` commit `2430ba0`: `grep -rn darkTheme lib` and `grep -rn themeMode lib` both find nothing, so it is still missing until PR #72 merges.*
