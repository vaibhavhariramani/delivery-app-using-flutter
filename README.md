<div align="center">

<img src="docs/banner.jpg" alt="Local Bazaar rider app" width="100%">

# Local Bazaar · Delivery Partner App

**Pick up nearby orders, deliver, get paid.**<br>
The rider app for a multi-store marketplace: go online, accept deliveries near you, navigate to the shop and the customer, and track your earnings.

[![Live](https://img.shields.io/badge/live-local--bazaar--delivery-0F9D6C?logo=firebase&logoColor=white)](https://local-bazaar-delivery.web.app) 
[![License: MIT](https://img.shields.io/badge/license-MIT-F4A261.svg)](LICENSE) 
[![PRs welcome](https://img.shields.io/badge/PRs-welcome-E76F51.svg)](CONTRIBUTING.md)
<br>
[![Flutter](https://img.shields.io/badge/Flutter-3.29-02569B?logo=flutter&logoColor=white)](https://flutter.dev) 
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev) 
[![Firebase](https://img.shields.io/badge/Firebase-Firestore%20·%20Functions%20·%20FCM-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com) 
[![GetX](https://img.shields.io/badge/state-GetX-8E7DBE)](https://pub.dev/packages/get) 
[![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20iOS%20%7C%20Web-264653)](#-build-for-android)

<a href="https://local-bazaar-delivery.web.app"><img src="https://img.shields.io/badge/▶%20Open%20the%20rider%20app-0F9D6C?style=for-the-badge" alt="Open the rider app"></a>
<a href="https://github.com/vaibhavhariramani/local-bazaar"><img src="https://img.shields.io/badge/Local%20Bazaar%20platform-264653?style=for-the-badge&logo=github&logoColor=white" alt="Local Bazaar platform"></a>
<a href="CONTRIBUTING.md"><img src="https://img.shields.io/badge/Contribute-E76F51?style=for-the-badge&logo=github&logoColor=white" alt="Contribute"></a>

</div>

---

A GetX-based Flutter app for the delivery riders of a multi-store marketplace. Riders go online, see orders that are ready for pickup near them, accept one, navigate to the shop and then the customer, confirm each step and watch their earnings grow.

It is the rider app of the [Local Bazaar](https://github.com/vaibhavhariramani/local-bazaar) platform and shares one Firebase project with the [admin panel](https://github.com/vaibhavhariramani/VDS-Admin-Panel-Ecommerce-App/tree/getx-architecture) and the [customer app](https://github.com/vaibhavhariramani/Ecommerce-App-using-Flutter-and-Firebase/tree/getx_Architecture).

## ✨ Features

Everything below exists in the code today.

| | Feature | What it does |
| :-: | --- | --- |
| 🔐 | **Sign in** | Email and password or Google. A first-time account goes through in-app rider onboarding. |
| 🟢 | **Go online** | Shares your location to `Riders/{uid}`, throttled by distance and time, so you show up for nearby orders. |
| 📋 | **Nearby deliveries** | Orders that are ready for pickup and unclaimed, with live distance from you. |
| ✅ | **Accept safely** | The `acceptDelivery` Cloud Function checks on the server that you are inside the delivery radius (50 km by default). |
| 📦 | **Step-by-step status** | `rider_assigned → picked_up → out_for_delivery → delivered`, visible to the shop and the customer. |
| 🧭 | **Navigate** | Opens the shop or customer location in Google Maps or Apple Maps. |
| 💰 | **Earnings** | Running total, completed deliveries and delivery history. |
| 🔔 | **Push alerts** | FCM messages to online riders in range when a new order is ready. |
| 👤 | **Profile** | Rider details, vehicle type and sign out. |
| 🌗 | **Dark mode** | Follows the system theme. |

## 📸 Screenshots

Captured from the live web build at [local-bazaar-delivery.web.app](https://local-bazaar-delivery.web.app) on 2026-12-10.

<div align="center">

| Sign in |
| :-: |
| <img src="docs/screenshots/sign-in-mobile.jpg" width="240" alt="Rider sign-in"> |

</div>

The deliveries feed, order detail and earnings screens are not shown yet: capturing them needs a signed-in rider account and orders that are ready for pickup.

## 👥 Who it's for

- **Delivery riders** who pick up orders from local shops on a marketplace.
- **Marketplace operators** running Local Bazaar together with the admin and customer apps.
- **Developers** who want a working example of location sharing, Cloud Functions dispatch and FCM in a Flutter rider app.

## 🏗 Architecture

```mermaid
sequenceDiagram
    autonumber
    participant Shop as Admin panel (shop)
    participant FS as Cloud Firestore
    participant FN as Cloud Functions
    participant App as Rider app (this repo)
    participant Cust as Customer app

    Cust->>FS: place order (status: placed)
    Shop->>FS: mark ready_for_pickup
    FS-->>FN: onDocumentUpdated
    FN-->>App: FCM to online riders in range
    App->>FS: share location (Riders/{uid})
    App->>FN: acceptDelivery(orderId)
    FN->>FS: radius check, assign rider (rider_assigned)
    App->>FS: picked_up → out_for_delivery → delivered
    FS-->>Cust: live order status
```

```
lib/
  app/
    bindings/   RootBinding: app-wide services
    modules/    splash, auth, onboarding, home (deliveries, earnings,
                profile tabs), order_detail
    routes/
  constants/    order_status.dart, app_constants.dart
  models/       Rider, DeliveryOrder
  services/     AuthService, RiderService, OrdersService (GetxService singletons)
  theme/  utils/
```

## 🧰 Tech stack

| Layer | Technology |
|---|---|
| App | Flutter, Dart 3, GetX, get_storage |
| Backend | Firebase Authentication, Cloud Firestore, Cloud Functions, Cloud Messaging |
| Location | `geolocator`, `url_launcher` for the maps hand-off |
| Hosting | Firebase Hosting (site `local-bazaar-delivery`) |

## ✅ Prerequisites

- Flutter 3.29 with Dart 3 (see compatibility below).
- Android Studio with an Android SDK (compile SDK 36), or Xcode for iOS.
- Node.js, the Firebase CLI (`npm install -g firebase-tools`) and the FlutterFire CLI (`dart pub global activate flutterfire_cli`).
- A Firebase project with the Local Bazaar rules and functions deployed (see below).

## 🎯 Flutter and Dart compatibility

| | Version |
|---|---|
| Dart SDK constraint (`pubspec.yaml`) | `>=3.0.6 <4.0.0` |
| Flutter | 3.29 (3.50 needs a `google_fonts` upgrade, see below) |
| Android | `minSdkVersion 23`, `compileSdk 36`, `targetSdkVersion 36` |

**Checked on 2026-12-10** (with a placeholder `firebase_options.dart`, because the real one is git-ignored):

- ✅ `flutter build web --release` succeeds with Flutter 3.29.2.
- ❌ With Flutter 3.50.2 the build fails inside `google_fonts` 4.0.4, the version in `pubspec.lock`. Running `flutter pub upgrade google_fonts` should fix it, but that has not been tested yet.
- Android and iOS builds were not run for this check.

## 🔥 Firebase setup

The app needs Authentication (Email/Password and Google), Cloud Firestore, Cloud Functions and Cloud Messaging.

```bash
npm install -g firebase-tools
dart pub global activate flutterfire_cli
firebase login
flutterfire configure --project=<your-project-id> --platforms=android,ios,web
```

This writes `lib/firebase_options.dart`, `android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist`. They are git-ignored on purpose: every developer generates their own, and no keys are committed to this repo. **The app does not compile until you run this step.**

The Firestore rules and the Cloud Functions this app calls (`acceptDelivery`, `notifyNearbyRidersOnReadyForPickup`) live in the [admin panel repository](https://github.com/vaibhavhariramani/VDS-Admin-Panel-Ecommerce-App/tree/getx-architecture), which is the single source of truth for the shared project. Deploy them from there.

## ⚙️ Environment configuration

There is no `.env` file and no `--dart-define` setting. Configuration lives in:

| File | What it holds | Commit it? |
|---|---|---|
| `lib/firebase_options.dart` | Firebase client config | No, generate it |
| `android/app/google-services.json` | Firebase Android config | No, generate it |
| `ios/Runner/GoogleService-Info.plist` | Firebase iOS config | No, generate it |
| `.firebaserc` | Firebase project and Hosting target | Yes |
| `lib/constants/app_constants.dart` | App-wide constants | Yes |

## 💻 Run locally

```bash
git clone https://github.com/vaibhavhariramani/delivery-app-using-flutter.git
cd delivery-app-using-flutter
flutterfire configure --project=<your-project-id>
flutter pub get
flutter run
```

Run the tests:

```bash
flutter test
```

## 🤖 Build for Android

```bash
flutter build apk --release
flutter build appbundle --release
```

The Android package is currently `com.vaibhav.deliveryapp`. The move to `com.vaibhav.localbazaar.rider` with release signing from a git-ignored `key.properties` is in an open pull request. Until it is merged, release builds use the debug key and must not be uploaded to Google Play.

The app asks for location permission at runtime through `geolocator` when a rider goes online.

## 🌐 Run on the web

```bash
flutter build web --release
firebase deploy --only hosting:local-bazaar-delivery
```

The web build is mainly for testing and for dispatchers on a desktop. Location only updates while the browser tab is in the foreground, because browsers have no background location.

## 🎨 Branding

- **Name:** `name`/`description` in `pubspec.yaml`, the app title in `lib/main.dart`, `web/index.html`, `web/manifest.json`, `android:label` in `AndroidManifest.xml` and `ios/Runner/Info.plist`.
- **Colours:** `lib/theme/app_theme.dart` (brand green `#0F9D6C`).
- **Icon:** replace `assets/icons/app_icon_master.png`, then run `dart run flutter_launcher_icons` (also generates the web icons).
- **Package name:** `dart run change_app_package_name:main com.your.app`.

## 🤝 Contributing

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## 🗺️ Roadmap

- [x] Self-service rider onboarding
- [x] Server-checked delivery radius
- [x] FCM alerts for nearby orders
- [ ] Release signing and the `com.vaibhav.localbazaar.rider` id (in review)
- [ ] In-app account deletion
- [ ] Order cancellation
- [ ] Per-shop delivery radius
- [ ] CI workflow

## ⚠️ Known limitations

- No order cancellation flow in any of the three Local Bazaar apps.
- The delivery radius is platform-wide; there is no per-shop override.
- Juggling several active deliveries at once is supported by the data model but has not been tested in the UI.
- No in-app account deletion yet, which Google Play and the App Store require.
- There is no CI workflow in this repository.

## 🔗 Related projects

- [local-bazaar](https://github.com/vaibhavhariramani/local-bazaar): platform overview, order lifecycle and delivery-radius docs.
- [VDS-Admin-Panel-Ecommerce-App](https://github.com/vaibhavhariramani/VDS-Admin-Panel-Ecommerce-App/tree/getx-architecture) (`getx-architecture`): merchant admin panel, Firestore rules and Cloud Functions.
- [Ecommerce-App-using-Flutter-and-Firebase](https://github.com/vaibhavhariramani/Ecommerce-App-using-Flutter-and-Firebase/tree/getx_Architecture) (`getx_Architecture`): customer app.

### Branches

| Branch | App |
|---|---|
| `main` | Multi-store delivery partner app (this README). |
| `single-store` | Delivery app for one store with its own delivery staff. See that branch's README. |

## 📄 Licence and security

- **Licence:** [MIT](LICENSE) © 2026 Vaibhav Hariramani. You can use, change and ship this code, including commercially, as long as you keep the copyright and licence notice.
- **Security:** please do not open public issues for vulnerabilities. Contact the maintainer privately through [LinkedIn](https://www.linkedin.com/in/vaibhav-hariramani/).

---

<div align="center">
  Made with ❤️ in 🇮🇳 by <a href="https://github.com/vaibhavhariramani">Vaibhav Hariramani</a>
</div>
