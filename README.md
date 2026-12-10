# Delivery Partner App (multi-store, Flutter + Firebase)

A GetX-based Flutter app for the delivery riders of a multi-store marketplace: go online, see nearby deliveries, accept one, navigate to the shop and customer, confirm pickup/delivery, and track earnings.

It powers the rider app of [Local Bazaar](https://github.com/vaibhavhariramani/local-bazaar) platform and shares one Firebase project with the Admin panel and Client app. See that repo's `docs/architecture/` for the cross-app data model and order lifecycle this app participates in.

## Branches

| Branch | App | For |
| --- | --- | --- |
| `main` | Delivery partner app (multi-store, GetX), this README | Marketplaces: riders pick up nearby orders from many shops |
| `single-store` | Ecom Delivery (single-store) | One store with its own delivery staff. See that branch's README |

## What's actually implemented

Every item below is real, working code — not aspirational. (An earlier version of this README claimed FCM alerts and turn-by-turn navigation that didn't exist in code at all; this one only lists what's true today.)

- **Sign in** — email/password or Google, against an existing rider account (`Users/{uid}.userType == 'RIDER'`). A brand-new account (no `Users` doc yet, from either sign-up or a first-time Google sign-in) goes through in-app onboarding instead of being rejected — see `lib/app/modules/onboarding/`. Staff can still provision a rider account directly the old way, too.
- **Online/offline toggle** — going online starts sharing location (`Riders/{uid}`, movement-threshold + max-interval throttled, see `lib/services/rider_service.dart`) and surfaces you in the nearby-deliveries feed and push notifications.
- **Available deliveries feed** — orders that are `ready_for_pickup` and unclaimed, with live distance from your last known location.
- **Accept a delivery** — calls the `acceptDelivery` Cloud Function, which authoritatively checks you're within the platform's delivery radius (default 50km) before assigning the order to you — this isn't just a client-side check. See `docs/architecture/DELIVERY_RADIUS.md` in the master repo.
- **Pickup / delivery confirmation** — advances the order through `rider_assigned → picked_up → out_for_delivery → delivered`.
- **Navigate** — opens the shop's or customer's location in the device's default maps app (Google Maps / Apple Maps) rather than a custom in-app map — more reliable than reimplementing turn-by-turn.
- **Earnings** — running total and completed-delivery count (`Riders/{uid}.totalEarnings`/`completedDeliveries`, incremented atomically alongside the delivery-confirmation write), plus delivery history.
- **Real push notifications** — the `notifyNearbyRidersOnReadyForPickup` Cloud Function actually sends FCM to online, in-radius riders when a new order becomes available (foreground messages surface as an in-app banner; background/terminated get a system notification).
- **Profile** — rider info, vehicle type, log out.

## Not yet built

- Cancellation flow (no app can cancel an order yet, in any of the three apps).
- Per-shop delivery radius override (currently platform-wide only).
- Multiple simultaneous active deliveries UX (the data model supports it; the UI hasn't been stress-tested for a rider juggling more than one).

## Architecture

GetX, structured the same way as the Admin panel and Client app:

```
lib/
  app/
    bindings/        # RootBinding — app-wide service registration
    modules/         # splash, auth, home (+ deliveries/earnings/profile tabs), order_detail
    routes/
  constants/         # order_status.dart, app_constants.dart
  models/            # Rider, RiderStatus, DeliveryOrder, ShopLocation
  services/          # AuthService, RiderService, OrdersService — GetxService singletons
  theme/
```

## Firebase

The app needs a Firebase project with Authentication (Email/Password and Google),
Cloud Firestore, Cloud Functions and Cloud Messaging. Local Bazaar's live
deployment uses its own project; to run your own copy:

```bash
npm install -g firebase-tools
dart pub global activate flutterfire_cli
firebase login
flutterfire configure --project=<your-project-id> --platforms=android,ios,web
```

This writes `lib/firebase_options.dart`, `android/app/google-services.json` and
`ios/Runner/GoogleService-Info.plist`. They are git-ignored on purpose: each
developer generates their own, and no keys are committed to this repo.

The Firestore security rules and the Cloud Functions this app calls
(`acceptDelivery`, `notifyNearbyRidersOnReadyForPickup`) live in the
multi-store admin panel's repo, which is the single source of truth for the
shared project. Deploy them from there.

## Running locally

```bash
flutter pub get
flutter run
```

Requires a `Users/{uid}` document with `userType: 'RIDER'` to sign in as — there's no in-app way to create one (by design; see "Sign in" above).

## Contributing

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE) © 2026 Vaibhav Hariramani. You can use, change and ship this
code, including commercially; keep the copyright and license notice in your copy.
