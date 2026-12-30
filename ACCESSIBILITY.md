# Accessibility audit — DonoHere

Updated for the Final Submission (**F7**, Issue `#66`). Items verified by
automated tests are listed with the exact test file; manual on-device TalkBack
walk-through is explicitly marked **not checked with TalkBack** where it has
not yet been performed on a physical phone.

**Automated checks:** `test/accessibility_test.dart` (`meetsGuideline` for tap
targets, labels, and contrast in both light and dark themes; `360 px` and
`900 px` widths at `TextScaler.linear(2.0)`)  
**Manual TalkBack check:** **Not yet checked with TalkBack** on a physical device.  
**Screens audited:** Sign In / Register, Home (Open Requests), Donor Profile, Create Request, Nearby Donors, Request Detail, My Requests.

| # | Screen | Check | Status / What was found | Who is affected | Severity | Fix | Fixed and checked with TalkBack? |
|---|---|---|---|---|---|---|---|
| 1 | Home (`home_screen.dart`) | 360 px width & 200% text scale | Signed-in user name sat inside `AppBar.actions`, risking overflow/clipping at 360 px and large text. | Low-vision & narrow-phone users | makes use harder | Added ellipsis on `AppBar` title and moved `"Signed in as <name>"` below the `AppBar` with wrapping/ellipsis (`home_screen.dart`). | Fixed; verified at 360 px / 900 px & 200% text scale in `test/accessibility_test.dart`. **Not checked with TalkBack.** |
| 2 | Request Detail (`request_detail_screen.dart`) | 360 px width & 200% text scale | `_InfoRow` used a fixed `width: 160` label column, risking clipping/overflow at 360 px and 200% text scale. | Low-vision & narrow-phone users | makes use harder | Replaced fixed width with responsive `Expanded(flex: 2)` / `Expanded(flex: 3)` (`request_detail_screen.dart`). | Fixed; verified at 360 px / 900 px & 200% text scale in `test/accessibility_test.dart`. **Not checked with TalkBack.** |
| 3 | Donor Profile (`donor_profile_screen.dart`) | Icon-only button labels | Only `IconButton` in `lib/` is `Clear date` (already had `tooltip: 'Clear date'`). | Screen-reader users | minor | Added explicit `Semantics(label: 'Clear last donation date', button: true)` and a test asserting every `IconButton` has a non-empty tooltip. | Fixed; automated check in `test/accessibility_test.dart`. **Not checked with TalkBack.** |
| 4 | App-wide (`app_theme.dart`, `app.dart`) | Dark theme & contrast | Only light theme existed in M2. | Light-sensitive & low-vision users | makes use harder | Added `AppTheme.light` and `AppTheme.dark` (`ThemeMode.system`) in `lib/core/theme/app_theme.dart` and wired them into `lib/app.dart`. | Fixed; contrast verified in both themes via `textContrastGuideline`. **Not checked with TalkBack.** |
| 5 | All data-backed screens | Loading / error / empty semantics | Shared `LoadingStateView`, `ErrorStateView`, `EmptyStateView`, and `StaleCacheBanner` wrap content with `Semantics(liveRegion: true)` / labels. | Screen-reader users | makes use harder | Verified with `androidTapTargetGuideline`, `labeledTapTargetGuideline`, and `textContrastGuideline` in both light and dark themes. | Implemented & tested automatically. **Not checked with TalkBack.** |
| 6 | App-wide | Startup loading screen (`app.dart`) | Unlabelled `CircularProgressIndicator` during auth initialization. | Screen-reader users | minor | Replaced with `LoadingStateView(label: 'Starting Dono Here...')`. | Fixed. **Not checked with TalkBack.** |
| 7 | App-wide | Language support (Amharic / `l10n`) | UI strings remain in English only (`PreferencesService` reserves `settings.preferred_locale`). | Non-English speakers | makes use harder | Deferred honestly until after dark-theme/a11y core polish (not claimed as done). | **Not yet** |

**Problems the automated tests reported:**
- Verified via `test/accessibility_test.dart`: tap targets, labelled tap targets, and text contrast pass in both light and dark themes; no overflow on `HomeScreen` or `RequestDetailScreen` at 360 px and 900 px with 200% text scale.

**Problems only TalkBack or the large font showed:**
- **Not checked with TalkBack on a physical device yet.** Large-font (200%) checks were run via `TextScaler.linear(2.0)` in widget tests. Complete the team TalkBack walk-through before tagging `final` if a device is available.

## Use my current location (Donor Profile)

The button has a visible text label, and result messages are announced as a live region. The area can always be chosen manually. Both location buttons have a minimum height of 48dp.
