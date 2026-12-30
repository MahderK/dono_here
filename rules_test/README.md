## Firestore rules tests

Needs Node 24.12 or newer and Java 21. Run from the project root:

```bash
npm --prefix rules_test install
npx -y firebase-tools@14 emulators:exec --only firestore --project demo-donohere "npm --prefix rules_test test"
```

For integration tests, see the root `README.md`.
