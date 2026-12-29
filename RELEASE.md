# Releasing the Local Bazaar delivery (rider) app

Store ID (Android `applicationId` and iOS bundle id): **`com.vaibhav.multistore.rider`**.
It is permanent once the first build is uploaded to Play or App Store Connect.

## 1. One-time: register the ID with Firebase

The Firebase config files are not in git (they are git-ignored), so every
machine that builds the app has to generate them. The app does not compile
without `lib/firebase_options.dart`, and the Android build fails without a
`google-services.json` that lists this package.

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=vaibhav-s-ecommerce-app \
  --android-package-name=com.vaibhav.multistore.rider --ios-bundle-id=com.vaibhav.multistore.rider
```

The first run registers the new Android and iOS apps in Firebase. Every run
writes `lib/firebase_options.dart`, `android/app/google-services.json` and
`ios/Runner/GoogleService-Info.plist`. Do not commit them.

After the upload key exists (step 2), add its SHA-1 and SHA-256 to the
Android app in Firebase console > Project settings, and later the Play App
Signing key's fingerprints too (Play Console > Setup > App signing).

## 2. One-time: Android upload key

No release keystore exists yet. Create one and keep it **out of git**
(`*.jks` and `key.properties` are already ignored):

```bash
keytool -genkey -v -keystore ~/keys/com.vaibhav.multistore.rider-upload.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Then create `android/key.properties`:

```properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=C:/Users/<you>/keys/com.vaibhav.multistore.rider-upload.jks
```

Without this file, release builds are signed with the debug key and Play
will reject them. Back the keystore and passwords up somewhere safe: losing
them means asking Google for an upload-key reset.

## 3. Every release

1. Bump `version:` in `pubspec.yaml`. The part after `+` is the build
   number (Android `versionCode`, iOS build) and must go up on every upload,
   e.g. `1.0.0+1` -> `1.0.1+2`.
2. `flutter test`
3. Android: `flutter build appbundle --release`, upload
   `build/app/outputs/bundle/release/app-release.aab` to Play Console.
4. iOS (on a Mac): `flutter build ipa --release`, upload with Xcode or
   Transporter. Signing team is set in Xcode.

## Store listing checklist

- Privacy policy URL (required by both stores; the app collects name, phone,
  address and location)
- Play Data safety form and App Store privacy labels
- Account deletion: in the app under Profile > Delete account; both stores also want a web page
- Screenshots, short and full description, app icon 512x512, feature graphic
