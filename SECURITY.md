# Security policy

## Supported versions

Only the latest release and the `main` branch receive security fixes.

## Reporting a vulnerability

Please **do not open a public issue**. Report it privately instead:

- use [GitHub private vulnerability reporting](https://github.com/vaibhavhariramani/delivery-app-using-flutter/security/advisories/new), or
- contact the maintainer through the details on [their GitHub profile](https://github.com/vaibhavhariramani).

Include what you found, how to reproduce it and the impact you expect. You
should get a reply within a week. Once a fix is out you are welcome to be
credited in the release notes.

## How this repository handles secrets

- No Firebase config, API key, keystore or service account is committed.
  `lib/firebase_options.dart`, `google-services.json` and
  `GoogleService-Info.plist` are git-ignored and generated per developer with
  `flutterfire configure`.
- CI, the Docker demo and the screenshot tooling use a placeholder project
  (`demo-local-bazaar`) that only works against the local Firebase emulators.
- Release builds read their Firebase config and signing key from GitHub
  repository secrets.
- Access control lives in the Firestore security rules and Cloud Functions of
  the shared Local Bazaar backend, which are maintained in the
  [admin panel repository](https://github.com/vaibhavhariramani/VDS-Admin-Panel-Ecommerce-App/tree/getx-architecture).
