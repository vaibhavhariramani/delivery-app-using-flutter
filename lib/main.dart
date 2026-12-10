import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'app/bindings/root_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';

/// Must be a top-level function (not a method) — this is how the platform
/// wakes the app to hand it a push notification while it's backgrounded or
/// fully closed.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

/// `--dart-define=USE_FIREBASE_EMULATOR=true` runs the app against the local
/// Firebase Emulator Suite with a throwaway `demo-` project, so you can try
/// it (and seed it with `tool/seed/seed_emulator.mjs`) without a Firebase
/// account. Production builds never pass this flag.
const bool useFirebaseEmulator = bool.fromEnvironment('USE_FIREBASE_EMULATOR');
const String emulatorHost = String.fromEnvironment('FIREBASE_EMULATOR_HOST', defaultValue: 'localhost');

const FirebaseOptions _demoOptions = FirebaseOptions(
  apiKey: 'demo-api-key',
  appId: '1:000000000000:web:0000000000000000',
  messagingSenderId: '000000000000',
  projectId: 'demo-local-bazaar',
);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (useFirebaseEmulator) {
    await Firebase.initializeApp(options: _demoOptions);
    await FirebaseAuth.instance.useAuthEmulator(emulatorHost, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(emulatorHost, 8080);
    FirebaseFunctions.instance.useFunctionsEmulator(emulatorHost, 5001);
  } else {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  }
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  await GetStorage.init();
  runApp(const LocalBazaarDeliveryApp());
}

class LocalBazaarDeliveryApp extends StatelessWidget {
  const LocalBazaarDeliveryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Local Bazaar Delivery',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      initialBinding: RootBinding(),
      initialRoute: Routes.splash,
      getPages: AppPages.pages,
    );
  }
}
