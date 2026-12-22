# DonoHere

An app that helps blood donation services and donors to coordinate and request donations so that the process is more efficient and accessible.

## Configuration

### Matching service (REST)

The matching service base URL is read at build time with `--dart-define`:

```bash
flutter run --dart-define=MATCHING_API_BASE_URL=http://10.0.2.2:8080
```

The default is `http://10.0.2.2:8080`, which is the Android emulator's route to
the host machine. Use `http://localhost:8080` for the iOS simulator or desktop,
or the deployed service URL for a real build. See #28 for the endpoint contract.

### Firebase (Auth + Cloud Firestore)

This project uses only free-tier Firebase services (Spark plan, no payment card required):
- **Authentication:** Email/Password sign-in
- **Cloud Firestore:** collections `users`, `donorProfiles`, `bloodRequests`, and `requestResponses`

#### Initial setup (one-time per Firebase project)

1. Install the Firebase CLI and FlutterFire CLI:
   ```bash
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   ```
2. Log in and select/create the Spark-plan Firebase project (replace `<your-firebase-project-id>`):
   ```bash
   firebase login
   firebase use --add <your-firebase-project-id>
   ```
3. Enable **Email/Password** in Firebase Console -> Authentication -> Sign-in method.
4. Generate and commit the FlutterFire config for Android/iOS (never commit service-account keys or personal credentials):
   ```bash
   flutterfire configure --project=<your-firebase-project-id> --platforms=android,ios
   ```
5. Deploy Firestore security rules and composite indexes from the repo:
   ```bash
   firebase deploy --only firestore:rules,firestore:indexes
   ```

#### Local emulator (optional)

To test rules and queries locally without touching production data:
```bash
firebase emulators:start --only auth,firestore
```
