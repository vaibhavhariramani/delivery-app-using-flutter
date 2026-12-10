# Ecom Delivery (single-store)

A Flutter app for the delivery riders of a single store. Riders sign in, see
the orders assigned to them, open an order's details and items, and follow a
live map with their location, the drop location and the driving route.

This is the **single-store** branch. The repo's `main` branch is a separate
multi-store delivery-partner app (GetX) built for marketplaces with many shops.

| Branch | App | For |
| --- | --- | --- |
| `main` | Delivery partner app (multi-store, GetX) | Marketplaces: riders pick up nearby orders from many shops |
| `single-store` | Ecom Delivery (this branch) | One store with its own delivery staff |

## Features

- Email and password sign-in with Firebase Authentication
- Assigned orders (`Orders` where `deliveryBoy == <rider uid>` and `status == "Order Accepted"`), updated in real time
- Completed deliveries history (`status == "Order Completed"`)
- Order details with customer, payment and item information (`Items` where `orderID == <order id>`)
- Live tracking: rider location, destination marker and driving route (Google Maps and Directions APIs)
- One-tap directions to the delivery address
- Push notifications with Firebase Cloud Messaging

## Tech stack

Flutter and Dart, Firebase (Auth, Cloud Firestore, Cloud Messaging), `google_maps_flutter`,
`google_map_polyline`, `location` and `geolocator`.

## Run it yourself

### 1. Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart 3)
- A Firebase project (the free Spark plan is enough)
- A Google Maps API key with the Maps SDK for Android/iOS and the Directions API enabled

### 2. Connect your Firebase project

```bash
npm install -g firebase-tools
dart pub global activate flutterfire_cli
firebase login
flutterfire configure --project=<your-project-id> --platforms=android,ios,web
```

This writes `lib/firebase_options.dart`, `android/app/google-services.json` and
`ios/Runner/GoogleService-Info.plist`. They are git-ignored on purpose: each
developer generates their own. In the Firebase console, enable
**Authentication → Email/Password** and create a **Cloud Firestore** database.

### 3. Add your Google Maps key

Replace `YOUR_GOOGLE_MAPS_API_KEY` in:

- `android/app/src/main/AndroidManifest.xml` (`com.google.android.geo.API_KEY`)
- `ios/Runner/AppDelegate.swift` (`GMSServices.provideAPIKey`)
- `lib/live_tracking.dart` (`kGoogleApiKey` and `GoogleMapPolyline`)

Restrict the key in Google Cloud Console to your Android package / iOS bundle
ID before you ship. Don't commit a real key to a public fork.

### 4. Create a rider and an order to test with

1. In **Authentication**, add a user with email and password. Copy its UID.
2. In **Firestore**, add a document to `Orders` with at least
   `deliveryBoy: "<rider uid>"`, `status: "Order Accepted"`, `address`, `total`
   and `booking` (the order id). Add matching documents to `Items` with
   `orderID: "<order id>"`, `name`, `price`, `quantity` and `image`.
3. Sign in on the app with the rider's email and password.

### 5. Run

```bash
flutter pub get
flutter run
```

## Make it yours

- **App name:** `android:label` in `AndroidManifest.xml` and `CFBundleDisplayName` in `ios/Runner/Info.plist`
- **Package / bundle ID:** `applicationId` and `namespace` in `android/app/build.gradle`, `PRODUCT_BUNDLE_IDENTIFIER` in the Xcode project, then re-run `flutterfire configure`
- **Icons:** replace the launcher icons under `android/app/src/main/res` and `ios/Runner/Assets.xcassets`

## Project structure

- `lib/main.dart`: entry point, splash and auth routing
- `lib/login.dart`, `lib/home.dart`: rider sign-in and assigned orders
- `lib/order_details.dart`: order details, opens live tracking
- `lib/live_tracking.dart`: real-time map with route
- `lib/data.dart`, `lib/data_provider.dart`: models and Firestore queries

## Contributing

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE) © 2026 Vaibhav Hariramani. You can use, change and ship this
code, including commercially; keep the copyright and license notice in your copy.
