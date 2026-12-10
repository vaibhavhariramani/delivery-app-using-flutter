<div align="center">

<img src="docs/banner.jpg" alt="Local Bazaar Rider: pick up nearby orders, deliver, get paid" width="100%">

<h3>The open-source delivery partner app for neighbourhood marketplaces.<br>Go online, grab a nearby order, ride it to the customer, watch your earnings grow.</h3>

[![CI](https://img.shields.io/github/actions/workflow/status/vaibhavhariramani/delivery-app-using-flutter/ci.yml?branch=main&label=CI&logo=githubactions&logoColor=white&color=0F9D6C)](https://github.com/vaibhavhariramani/delivery-app-using-flutter/actions/workflows/ci.yml)
[![Latest release](https://img.shields.io/github/v/release/vaibhavhariramani/delivery-app-using-flutter?color=0F9D6C&logo=github)](https://github.com/vaibhavhariramani/delivery-app-using-flutter/releases)
[![Downloads](https://img.shields.io/github/downloads/vaibhavhariramani/delivery-app-using-flutter/total?color=0F9D6C&logo=android&logoColor=white)](https://github.com/vaibhavhariramani/delivery-app-using-flutter/releases)
[![License: MIT](https://img.shields.io/badge/license-MIT-064E3B)](LICENSE)
<br>
[![Flutter 3.50](https://img.shields.io/badge/Flutter-3.50-064E3B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Platforms](https://img.shields.io/badge/platforms-Android%20%C2%B7%20iOS%20%C2%B7%20Web-064E3B)](#-get-the-app)
[![PRs welcome](https://img.shields.io/badge/PRs-welcome-34D399)](CONTRIBUTING.md)
[![Stars](https://img.shields.io/github/stars/vaibhavhariramani/delivery-app-using-flutter?style=flat&color=34D399&logo=github)](https://github.com/vaibhavhariramani/delivery-app-using-flutter/stargazers)

<a href="https://local-bazaar-delivery.web.app"><img src="https://img.shields.io/badge/Try%20the%20web%20demo-0F9D6C?style=for-the-badge&logo=googlechrome&logoColor=white" alt="Try the web demo"></a>
<a href="https://github.com/vaibhavhariramani/delivery-app-using-flutter/releases/latest"><img src="https://img.shields.io/badge/Download%20APK-064E3B?style=for-the-badge&logo=android&logoColor=white" alt="Download APK"></a>
<a href="#-docker"><img src="https://img.shields.io/badge/Run%20with%20Docker-34D399?style=for-the-badge&logo=docker&logoColor=white" alt="Run with Docker"></a>

</div>

---

**Local Bazaar Rider** is the courier side of [Local Bazaar](https://github.com/vaibhavhariramani/local-bazaar), a multi-store marketplace for local shops. Shops mark an order ready, nearby riders get a push alert, the first rider inside the delivery radius claims it, and the shop and customer follow every step live. Built with Flutter, GetX and Firebase, it runs on Android, iOS and the web from one codebase.

## ✨ Features

| | Feature | Why it matters |
| :-: | --- | --- |
| 🟢 | **One-tap go online** | Your location is shared only while you're online, throttled by distance and time to save battery and writes. |
| 📋 | **Nearby deliveries** | See every order that is ready for pickup and unclaimed, with live distance from you. |
| ✅ | **Server-checked accept** | A Cloud Function checks you're inside the delivery radius, so two riders can never claim the same order. |
| 📦 | **Step-by-step status** | Picked up → out for delivery → delivered, visible to the shop and the customer in real time. |
| 🧭 | **Maps hand-off** | Opens the shop or customer in Google Maps or Apple Maps with one tap. |
| 💰 | **Earnings** | Running total, completed deliveries and a full delivery history. |
| 🔔 | **Push alerts** | FCM notifies online riders in range the moment an order is ready. |
| 🔐 | **Self-service onboarding** | Email or Google sign-in, then an in-app application to become a rider. |
| 🌗 | **Dark mode** | Follows the system theme, easy on the eyes on night shifts. |
| 🧪 | **Offline demo** | Runs fully against the Firebase emulators with seeded sample data, no cloud project needed. |

## 📸 Screenshots

Taken with Playwright at 2x from the web build running against the seeded Firebase emulators ([`tool/screenshots`](tool/screenshots/capture.mjs)). The data is the demo seed: a rider in Jaipur, three local shops and a mix of orders.

<div align="center">

| Sign in | Nearby deliveries | Delivery details | Earnings | Profile |
| :-: | :-: | :-: | :-: | :-: |
| <img src="docs/screenshots/sign-in.jpg" width="160" alt="Sign in"> | <img src="docs/screenshots/deliveries.jpg" width="160" alt="Nearby deliveries"> | <img src="docs/screenshots/delivery-details.jpg" width="160" alt="Delivery details"> | <img src="docs/screenshots/earnings.jpg" width="160" alt="Earnings"> | <img src="docs/screenshots/profile.jpg" width="160" alt="Profile"> |

</div>

<details>
<summary><b>🌙 Dark mode</b></summary>
<br>
<div align="center">

| Sign in | Nearby deliveries | Delivery details | Earnings | Profile |
| :-: | :-: | :-: | :-: | :-: |
| <img src="docs/screenshots/sign-in-dark.jpg" width="160" alt="Sign in, dark"> | <img src="docs/screenshots/deliveries-dark.jpg" width="160" alt="Nearby deliveries, dark"> | <img src="docs/screenshots/delivery-details-dark.jpg" width="160" alt="Delivery details, dark"> | <img src="docs/screenshots/earnings-dark.jpg" width="160" alt="Earnings, dark"> | <img src="docs/screenshots/profile-dark.jpg" width="160" alt="Profile, dark"> |

</div>
</details>

<details>
<summary><b>🖥️ Desktop and onboarding</b></summary>
<br>
<div align="center">

<img src="docs/screenshots/desktop-deliveries.jpg" width="720" alt="Deliveries on desktop"><br><br>
<img src="docs/screenshots/desktop-earnings.jpg" width="720" alt="Earnings on desktop"><br><br>
<img src="docs/screenshots/desktop-sign-in.jpg" width="720" alt="Sign in on desktop"><br><br>
<img src="docs/screenshots/apply.jpg" width="240" alt="Apply to become a rider">

</div>
</details>

## 📲 Get the app

| Platform | How | Status |
| --- | --- | --- |
| 🌐 **Web** | [local-bazaar-delivery.web.app](https://local-bazaar-delivery.web.app) | Live, connected to the Local Bazaar Firebase project |
| 🤖 **Android** | APK from [Releases](https://github.com/vaibhavhariramani/delivery-app-using-flutter/releases) | Built by the release workflow on every `v*` tag; no release published yet |
| 🍎 **iOS** | [Build from source](#%EF%B8%8F-build-from-source) | Not on the App Store |
| 🐳 **Docker** | [`ghcr.io/vaibhavhariramani/delivery-app-using-flutter`](#-docker) | Self-contained demo; published from `main` once this setup is merged |

## 🐳 Docker

Web app plus a seeded Firebase emulator backend in one container:

```bash
docker run --rm -p 8602:8602 -p 9099:9099 -p 8080:8080 -p 4000:4000 ghcr.io/vaibhavhariramani/delivery-app-using-flutter
```

Open <http://localhost:8602> and sign in as `rider@example.com` / `demo1234`. The Emulator UI at <http://localhost:4000> shows the data live. Nothing leaves your machine.

To build the image yourself: `docker build -t local-bazaar-rider .`

## 🛠️ Build from source

You need **Flutter 3.50** (Dart 3), plus Android Studio (compile SDK 36, min SDK 23) or Xcode for mobile.

**Try it locally with demo data (no Firebase project needed).** Needs Node.js 20+ and Java 21 for the emulators.

```bash
git clone https://github.com/vaibhavhariramani/delivery-app-using-flutter.git
cd delivery-app-using-flutter
cp tool/ci/firebase_options_stub.dart lib/firebase_options.dart   # placeholder config
flutter pub get

# terminal 1: start the emulators
npx firebase-tools emulators:start --only auth,firestore --project demo-local-bazaar

# terminal 2: seed demo data, then run the app against the emulators
(cd tool/seed && npm install && npm run seed)
flutter run -d chrome --dart-define=USE_FIREBASE_EMULATOR=true
```

Sign in as `rider@example.com` / `demo1234`. On an Android emulator add `--dart-define=FIREBASE_EMULATOR_HOST=10.0.2.2`.

**Connect to your own Firebase project.** Enable Authentication (Email/Password and Google), Firestore, Cloud Functions and Cloud Messaging, then:

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=<your-project-id> --platforms=android,ios,web
flutter run
```

That writes `lib/firebase_options.dart`, `android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist`. They are git-ignored: never commit them. The Firestore rules and Cloud Functions this app calls (`acceptDelivery`, `notifyNearbyRidersOnReadyForPickup`) live in the [admin panel repository](https://github.com/vaibhavhariramani/multi-store-ecommerce-admin); deploy them from there.

**Ship it under your own brand.** Put your app name, store IDs, colours and icon in a `brand.json` and run `dart run tool/brand/apply_brand.dart --brand <folder> --icons`. Your Firebase config and signing key stay in your own CI secrets. See [BRANDING.md](BRANDING.md), which also covers what can and can't be kept private in a shipped app.

**Release builds.**

```bash
flutter build apk --release        # Android APK
flutter build appbundle --release  # Play Store bundle
flutter build web --release        # static site in build/web
```

Release builds sign with a git-ignored `android/key.properties` (see RELEASE.md). Store ID: `com.vaibhav.multistore.rider` (the Local Bazaar branded build uses `com.vaibhav.localbazaar.rider`).

**Checks.** `flutter analyze` (infos only) and `flutter test` pass, and `flutter build web --release` succeeds on Flutter 3.50.2. Android and iOS builds were not run for this README.

<details>
<summary><b>Configuration reference</b></summary>

| Setting | Where | Default |
| --- | --- | --- |
| `USE_FIREBASE_EMULATOR` | `--dart-define` | `false` |
| `FIREBASE_EMULATOR_HOST` | `--dart-define` | `localhost` |
| Firebase client config | `lib/firebase_options.dart` (generated) | none |
| App constants (delivery radius, throttling) | `lib/constants/app_constants.dart` | |
| Brand colour | `lib/theme/app_theme.dart` | `#0F9D6C` |
| App icon | `assets/icons/app_icon_master.png`, then `dart run flutter_launcher_icons` | |

</details>

## 🧭 How it works

```mermaid
sequenceDiagram
    autonumber
    participant Cust as Customer app
    participant Shop as Admin panel (shop)
    participant FS as Cloud Firestore
    participant FN as Cloud Functions
    participant App as Rider app (this repo)

    Cust->>FS: place order
    Shop->>FS: mark ready_for_pickup
    FS-->>FN: order updated
    FN-->>App: FCM push to online riders in range
    App->>FS: share location (Riders/{uid})
    App->>FN: acceptDelivery(orderId)
    FN->>FS: radius check + atomic assign (rider_assigned)
    App->>FS: picked_up → out_for_delivery → delivered
    FS-->>Cust: live status
```

```
lib/
├── main.dart              entry point, emulator switch
├── app/
│   ├── bindings/          app-wide services
│   ├── modules/           splash, auth, onboarding, home (deliveries,
│   │                      earnings, profile), order_detail
│   └── routes/
├── constants/             order statuses, app constants
├── models/                Rider, DeliveryOrder
├── services/              AuthService, RiderService, OrdersService
├── theme/                 light and dark themes
└── utils/                 distance maths
tool/
├── seed/                  seeds the Firebase emulators with demo data
├── screenshots/           Playwright capture for this README
└── ci/                    placeholder Firebase options for CI and Docker
```

**The clever part:** the app never decides on its own who gets an order. Claiming goes through the `acceptDelivery` Cloud Function, which reads the rider's last shared location, checks the shop is inside the delivery radius and assigns the order in a Firestore transaction. Two riders tapping "Accept" at the same instant can't both win, and a rider can't fake a claim from across town, while the app itself stays a thin, reactive GetX client over Firestore streams.

## 🗺️ Roadmap

- [x] Self-service rider onboarding
- [x] Server-checked delivery radius
- [x] FCM alerts for nearby orders
- [x] Dark mode
- [x] Emulator demo, Docker image and CI
- [x] Release signing and the `com.vaibhav.multistore.rider` id
- [ ] In-app account deletion (required by Google Play and the App Store)
- [ ] Order cancellation
- [ ] Per-shop delivery radius
- [ ] Several active deliveries at once in the UI

## 🤝 Contributing

Bug reports, fixes and features are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) and the [Code of Conduct](CODE_OF_CONDUCT.md), then open a pull request against `main`. The emulator setup above means you can work on the app without access to any real Firebase project.

Related repositories: [local-bazaar](https://github.com/vaibhavhariramani/local-bazaar) (platform docs), [admin panel](https://github.com/vaibhavhariramani/multi-store-ecommerce-admin) (shops, rules, Cloud Functions) and [customer app](https://github.com/vaibhavhariramani/multi-store-ecommerce-app). The `single-store` branch holds a simpler delivery app for one store with its own staff.

## 🔐 Privacy & security

- Location is shared only while a rider is online, and only to the rider's own `Riders/{uid}` document.
- No API key, Firebase config file or keystore is committed. CI and Docker use a `demo-` placeholder project that only works against local emulators.
- Access control lives in the shared Firestore rules and Cloud Functions.
- Found a vulnerability? Please report it privately; see [SECURITY.md](SECURITY.md).

## 📄 License

[MIT](LICENSE) © 2026 Vaibhav Hariramani. See [CHANGELOG.md](CHANGELOG.md) for what's new.

---

<div align="center">

**If this project helps you, please give it a ⭐. It helps others find it.**

<a href="https://github.com/vaibhavhariramani/delivery-app-using-flutter/stargazers"><img src="https://img.shields.io/github/stars/vaibhavhariramani/delivery-app-using-flutter?style=for-the-badge&color=0F9D6C&logo=github" alt="Star on GitHub"></a>

Made with ❤️ in 🇮🇳 by [Vaibhav Hariramani](https://github.com/vaibhavhariramani)

</div>
