# Accessibility audit — DonoHere

Honest first-pass audit for Milestone 2 (Issue #37), cross-checked with the
UI states audit in Issue #34 (PR #47). Items not yet tested on a physical
device with TalkBack or at 200% font scale are explicitly marked **Not yet**.

**Device:** Code review & widget tests only (**Not yet** audited on physical Android device with TalkBack)  
**Screens audited (code pass):** Sign In / Register, Home (Open Requests), Donor Profile, Create Request, Nearby Donors, Request Detail, My Requests  
**Checks:** labels, focus order, contrast, touch targets, text scale 200%, colour as the only signal, language support.

| # | Screen | Check | Status / What goes wrong | Who is affected | Severity | Fix | Fixed and checked with TalkBack? |
|---|---|---|---|---|---|---|---|
| 1 | All data-backed screens | Semantics labels on loading, error, and empty states | Shared `LoadingStateView`, `ErrorStateView`, and `EmptyStateView` wrap content with `Semantics(liveRegion: true)` / `Semantics(label: ...)` (PR #47). | Screen-reader users | makes use harder | Implemented in `lib/core/widgets/async_state_views.dart` | Implemented in code; **Not yet** checked with TalkBack |
| 2 | Sign In / Register | Error announcements | `authState.errorMessage` wrapped in `Semantics(liveRegion: true)` (PR #47); loading spinner sized to 20x20 inside button. | Screen-reader users | makes use harder | Implemented in `lib/features/auth/presentation/screens/sign_in_screen.dart` | Implemented in code; **Not yet** checked with TalkBack |
| 3 | Home (Matching Requests) | Offline/stale banner announcements | `StaleCacheBanner` uses `Semantics(liveRegion: true)` (PR #46 / #45). | Screen-reader users | makes use harder | Implemented in `lib/core/widgets/stale_cache_banner.dart` | Implemented in code; **Not yet** checked with TalkBack |
| 4 | Home & Request Detail | Text scale 200% layout overflow | **Not yet** verified at 200% font scale (`Row` labels such as `_InfoRow` fixed `width: 160` in `request_detail_screen.dart` and `AppBar` user name text in `home_screen.dart` may clip or wrap awkwardly). | Low-vision users | makes use harder | Test at 200% text scale and make row labels flexible if they overflow | **Not yet** |
| 5 | All screens | Colour as the only signal | Status chips and urgency labels include text alongside colour, and errors include both icon and text. Still verify contrast ratios across badges/banners on device. | Colour-blind & low-vision users | minor | Keep text+icon pairing; audit Material 3 seed contrast in both themes | **Not yet** |
| 6 | All screens | Touch targets (min 48x48 dp) | Standard Material buttons/ListTiles meet 48dp by default; `IconButton` clear date in Donor Profile and chips/action buttons need on-device verification. | Motor-impaired users | minor | Verify all interactive targets on device | **Not yet** |
| 7 | App-wide | Dark theme & high contrast | `lib/app.dart` defines light theme only; no `darkTheme` configured yet. | Light-sensitive & low-vision users | makes use harder | Add `darkTheme` in `lib/app.dart` and test contrast | **Not yet** |
| 8 | App-wide | Language support (English / Amharic) | UI strings are hardcoded in English; `PreferencesService` reserves `settings.preferred_locale` (PR #45) but `l10n` / ARB files are not implemented yet. | Non-English speakers | makes use harder | Add Flutter `l10n` with Amharic & English ARB strings | **Not yet** |

**Problems the automated tests reported:**
- Widget tests in `test/core/widgets/async_state_views_test.dart` pass for `LoadingStateView`, `ErrorStateView`, and `EmptyStateView`.
- No automated contrast/touch-target (`meetsGuideline`) accessibility tests exist yet.

**Problems only TalkBack or the large font showed:**
- **Not yet tested on device.** Complete a TalkBack walk-through and 200% font-scale check on at least two screens before the final release submission.

## Use my current location (Donor Profile)

The button has a visible text label, and result messages are announced as a live region. The area can always be chosen manually. Touch target size has not been measured on a device.
