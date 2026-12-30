# Privacy policy and data safety — DonoHere

Updated for the Final Submission (**F9**, Issue `#68`), cross-checked against
`firestore.rules`, `lib/data/firestore/`, `lib/data/local/`,
`lib/data/services/geolocator_location_service.dart` (F2),
`lib/data/services/template_ai_assist_service.dart` (F3), and
`android/app/src/main/AndroidManifest.xml`.

## Privacy policy

1. **Who we are.**  
   **DonoHere** is a student-built blood donation coordination app developed by
   five Software Engineering students: Mahder Kassaw, Liya Belay, Wangari
   Dereje, Maedot Berhanu, and Siham Tewekel (`MahderK/dono_here`).  
   Contact for privacy questions: `mahderkassaw@gmail.com` / `maedotbbbfzw@gmail.com`.

2. **What the app collects.**
   - **Account details:** your full name, email address, phone number, and role
     (`donor` or `requester`).
   - **Donor profile (optional, if you choose to be a donor):** your blood type,
     approximate area/neighborhood (e.g., Bole), approximate coordinates,
     optional last donation date, availability status, and visibility toggle.
   - **Blood requests (if you post one):** hospital name, approximate area,
     blood type needed, units needed, urgency level, request status, and
     approximate coordinates.
   - **Donor responses (if you respond to a request):** which request you
     responded to, your donor profile ID, and the response status.

3. **Why.**
   - To authenticate you and keep you signed in.
   - To show compatible, available blood donors to requesters and matching open
     blood requests to donors.
   - To let requesters coordinate responses and mark requests fulfilled.

4. **Where it is stored, and who can see it.**
   - **Cloud backend (Firebase Authentication & Cloud Firestore):**
     - `users/{userId}`: readable by signed-in users; only you can create or
       update your own document. Self-elevation to `admin` is blocked by
       `firestore.rules`.
     - `donorProfiles/{profileId}`: always readable/editable by you; other
       signed-in users can read your profile **only** when both `isVisible` and
       `isAvailable` are `true`. Exact coordinates are rounded to ~1 km for
       other users in `FirestoreDonorRepository`.
     - `bloodRequests/{requestId}`: readable by signed-in users; only the
       requester who created it can update or delete it.
     - `requestResponses/{responseId}`: readable by signed-in users; donors can
       create/update/delete their own responses, and the request owner can
       update the response status (`pending`, `accepted`, `declined`).
     - All other Firestore paths are denied by default.
   - **On your device (local cache, PR #45):**
     - Drift SQLite database (`dono_here_cache`) caches recent open/requester
       blood requests and donor profiles with `cachedAt` timestamps for offline
       fallback.
     - `shared_preferences` stores only lightweight flags (`session.is_signed_in`,
       `session.current_user_id`, `settings.preferred_locale`).

5. **What leaves the phone without being stored.**
   - Matching queries sent to the REST matching API (`AppConfig.matchingApiBaseUrl`)
     contain request matching parameters (blood type, area, coordinates) to return
     ranked donor suggestions. In the `production` flavour this is the HTTPS URL
     `https://dono-here.onrender.com` (supplied at build time via
     `--dart-define=MATCHING_API_BASE_URL=...`); in the `development` flavour it
     defaults to `http://10.0.2.2:8081` on the local machine/emulator. Exact
     server-side logging depends on the REST service deployment (Render free Web
     Service built from `Dockerfile`).
   - Request Assist drafts an outreach message on the device from blood type, units, hospital, urgency and area. Nothing is sent or stored by this feature. "Use text" copies the message to your clipboard.

6. **How to delete it.**
   - You can delete your own `donorProfiles`, `bloodRequests`, and
     `requestResponses` directly under the current `firestore.rules`.
   - **Gap (not yet):** `firestore.rules` currently denies deleting
     `users/{userId}` (`allow delete: if false`) and there is not yet an
     in-app "Delete Account" button. To request full account deletion before
     that feature ships, contact the team email above.
   - Local cache (`dono_here_cache` and `shared_preferences`) is cleared by
     clearing app storage or uninstalling the app.

7. **Changes.**  
   Updates to this policy are committed to `PRIVACY.md` in the project
   repository and noted in milestone/release documentation.

---

## Data-safety table

| Data | Collected? | Why | Shared with a third party? | Optional for the user? | Encrypted in transit? | Can the user delete it? | Where in the code |
|---|---|---|---|---|---|---|---|
| Full name, email, phone number, role | Yes | Account creation & coordination | Stored in Firebase (Google) | No (required to register) | Yes (HTTPS/TLS via Firebase) | Not yet in app (`users` delete blocked in `firestore.rules`) | `lib/domain/models/user.dart`, `lib/data/firestore/firestore_user_repository.dart`, `firestore.rules` |
| Blood type, area, ~1 km rounded coordinates, availability, visibility | Yes | Match donors with blood requests | Stored in Firebase (Google); sent to matching REST service | Yes (donors only; visibility toggle available) | Yes (HTTPS/TLS via Firebase and production REST); **Not yet** for local `http://` dev REST URL | Yes (rule allows owner delete on `donorProfiles`; UI button not yet) | `lib/domain/models/donor_profile.dart`, `lib/data/firestore/firestore_donor_repository.dart`, `firestore.rules` |
| Approximate location (device) | Only if you tap the button and allow it | Suggest your donor area | Saved coordinates go to Firebase (Google) | Yes (area can be chosen manually) | Yes (HTTPS/TLS via Firebase) | Yes (owner can delete `donorProfiles`; UI button not yet) | `lib/features/donor/presentation/providers/donor_profile_providers.dart` |
| Last donation date | Yes | Track donor eligibility | Stored in Firebase (Google) | Yes (optional field) | Yes (HTTPS/TLS via Firebase) | Yes (can clear in Donor Profile form) | `lib/features/donor/presentation/donor_profile_screen.dart` |
| Blood request details (hospital, area, blood type, units, urgency, status, coords) | Yes | Publish blood needs to compatible donors | Stored in Firebase (Google) | Yes (requesters only) | Yes (HTTPS/TLS via Firebase) | Yes (rule allows owner delete on `bloodRequests`; UI button not yet) | `lib/domain/models/blood_request.dart`, `lib/data/firestore/firestore_blood_request_repository.dart`, `firestore.rules` |
| Request response (request ID, donor ID, status) | Yes | Coordinate donor offers | Stored in Firebase (Google) | Yes | Yes (HTTPS/TLS via Firebase) | Yes (rule allows donor delete on `requestResponses`; UI button not yet) | `lib/domain/models/request_response.dart`, `lib/data/firestore/firestore_request_response_repository.dart`, `firestore.rules` |
| Password | Handled by Firebase Auth | Authentication | Processed by Firebase Auth (Google); never stored in Firestore | No | Yes (HTTPS/TLS) | Account deletion UI not yet | `lib/features/auth/presentation/providers/auth_provider.dart` |
| Request Assist input and draft | No (processed on device) | Help the requester write an outreach message | No | Yes (only after consent) | Not applicable (not transmitted) | Nothing is stored | `lib/data/services/template_ai_assist_service.dart` |

**Stays on the phone (not collected):**
- Cached blood requests and donor profiles in Drift SQLite (`dono_here_cache`, PR #45).
- Session/locale flags in `shared_preferences` (`session.is_signed_in`, `session.current_user_id`, `settings.preferred_locale`, PR #45).

**What is NOT collected:**
- Precise or background GPS location.
- Contacts, call logs, SMS, photos, camera, microphone, or advertising IDs.
- Payment/financial details or medical records beyond user-entered blood type and optional last donation date.

**Permissions and why each is needed:**

| Permission (from merged signed production `AndroidManifest.xml`) | Used for | Data it gives the app |
|---|---|---|
| `ACCESS_COARSE_LOCATION` | Suggesting your donor area, only when you tap "Use my current location" | Approximate location, rounded to ~1 km when saved |
| `INTERNET` *(declared in `android/app/src/main/AndroidManifest.xml` so it is present in every build flavour)* | Firebase Auth/Firestore and REST matching API requests | Network access only |
| `ACCESS_NETWORK_STATE` *(merged from AndroidX/Firebase plugins)* | Checking connectivity for network error handling | Network availability flag only; no user data |
| `READ_GSERVICES` *(merged from Firebase/Google Play services)* | Reading Google Services configuration on the device | Device configuration only; no user data |
| `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` *(merged from AndroidX Core)* | Protecting dynamically registered broadcast receivers | No user data |

Verified with `aapt2 dump permissions` on signed `app-production-release.apk` (`com.donohere.app`, version 1.0.0+1, cert SHA-256 `6ef56fcd…`); no other dangerous permissions are requested.
