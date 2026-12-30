
## Running the rules and integration tests

Rules tests (needs Node, Java and the Firebase CLI):

```bash
npm --prefix rules_test install
firebase emulators:exec --only firestore --project demo-donohere "npm --prefix rules_test test"
```

Integration tests on an iOS simulator:

```bash
firebase emulators:start --only auth,firestore          # terminal 1
dart run tools/matching_server.dart --port 8081         # terminal 2
flutter test integration_test/stories_test.dart -d <device-id> \
  --dart-define=USE_FIREBASE_EMULATOR=true \
  --dart-define=FIREBASE_EMULATOR_HOST=localhost
```

For the REST-unavailable test, add `--dart-define=EXPECT_REST_DOWN=true --dart-define=MATCHING_API_BASE_URL=http://localhost:1`.
The tests wipe emulator data after each test. They refuse to run without the emulator flag.
