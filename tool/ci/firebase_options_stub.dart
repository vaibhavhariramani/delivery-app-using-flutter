// Placeholder used by CI and the Docker demo image, where no real Firebase
// project is configured. It is copied to lib/firebase_options.dart only when
// that file is missing. Run `flutterfire configure` for a real build.
//
// These values are not credentials: the "demo-" project id tells the Firebase
// SDKs and tools that no real project is involved.
import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => const FirebaseOptions(
        apiKey: 'demo-api-key',
        appId: '1:000000000000:web:0000000000000000',
        messagingSenderId: '000000000000',
        projectId: 'demo-local-bazaar',
      );
}
