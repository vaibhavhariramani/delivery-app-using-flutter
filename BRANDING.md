# Branding and configuration

This repository is the open-source multi-store rider app. Anyone can ship
it under their own name: the code stays shared, and each operator keeps
their brand and their production config separate from it.

| What | Where it lives | Public? |
|---|---|---|
| App code | this repo | yes |
| Brand: name, store IDs, colours, icon | a brand folder with `brand.json` (default: [`brand/`](brand/brand.json)) | yes, it's harmless to publish |
| Firebase client config | `lib/firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist` | git-ignored. Kept in your CI secrets or a private folder |
| Real secrets: service-account keys, payment/SMS/email keys | server side only (Cloud Functions secrets, CI secrets) | never in the app or any repo |
| Release signing key | `android/key.properties` + keystore | git-ignored, CI secrets |

[Local Bazaar](https://github.com/vaibhavhariramani/local-bazaar) is built
exactly this way: its brand folder is public in that repo, and its Firebase
config and signing key are GitHub Actions secrets there.

## Apply a brand

```bash
dart run tool/brand/apply_brand.dart --brand path/to/my-brand --icons
```

It rewrites the Android `applicationId`/namespace (and moves
`MainActivity.kt`), the iOS bundle id, the app name on Android, iOS and the
web, the web manifest, the launcher icons and the colours used by the theme
(via the generated `lib/brand/brand_config.dart`). You can run it again at
any time, and running it with no `--brand` restores the default brand.

`brand.json`:

```json
{
  "appName": "My Delivery",
  "shortName": "My Delivery",
  "description": "Rider app for My Town's local shops.",
  "operatorName": "My Town Deliveries Ltd",
  "androidApplicationId": "com.mytown.rider",
  "iosBundleId": "com.mytown.rider",
  "primaryColor": "#0F9D6C",
  "primaryColorDark": "#34C98E",
  "accentColor": "#F5A623",
  "icon": "icon.png"
}
```

`privacyPolicyUrl` is optional too: when set, the app links to it from sign-up
and Profile. Google Play and the App Store both require one.

`icon` is optional (a square PNG, 1024x1024, next to `brand.json`), and so
are `shortName`, `description` and `operatorName`. Store IDs are permanent
once you upload a build to Google Play or the App Store, so choose them
before your first release.

## Connect your Firebase project

Either generate the config on your machine:

```bash
flutterfire configure --project=<your-project> \
  --android-package-name=<androidApplicationId> --ios-bundle-id=<iosBundleId>
```

or keep the three files in a private folder (or CI secrets) and let the
brand script copy them into place:

```bash
dart run tool/brand/apply_brand.dart --brand my-brand --firebase ../my-private-config
```

They land in git-ignored paths, so `git status` stays clean.

## What "private" can and can't mean for a mobile app

Firebase *client* config (the `apiKey`, app id and project id in
`firebase_options.dart`) is compiled into every APK, IPA and web bundle you
ship. Anyone who installs the app can extract it, and no build setup can
prevent that. Keeping it out of the public repo stops casual reuse, but it
is an identifier, not a password. What actually protects your project:

1. **Security rules.** Firestore and Storage rules decide what each signed-in
   user may read and write. They are the real access control.
2. **Firebase App Check** (Play Integrity on Android, App Attest on iOS,
   reCAPTCHA Enterprise on the web), enforced for Firestore, Functions and
   Storage, so only your genuine signed builds can call the backend.
3. **API key restrictions** in Google Cloud console: limit the Android key to
   your package name plus signing-certificate SHA-1, the iOS key to your
   bundle id, and the browser key to your domains, and allow only the APIs
   the app uses.
4. **Keep real secrets on the server.** Service-account JSON, payment, SMS and
   email provider keys belong in Cloud Functions secrets (Secret Manager) or CI
   secrets, never in Flutter code, `--dart-define` values or assets, because
   all of those can be read out of a release build.

## CI

The [release workflow](.github/workflows/release.yml) writes the Firebase
config and signing key from repository secrets. A downstream repo (like
local-bazaar) checks this repo out, runs the brand script with its own brand
folder, writes its own secrets and builds. Your secrets never have to be in
this repository.
