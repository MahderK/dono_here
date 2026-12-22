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
