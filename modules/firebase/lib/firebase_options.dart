import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

/// Replaced by `flutterfire configure`. Until then the app runs without
/// Firebase.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => throw UnsupportedError(
    'Run "flutterfire configure" to connect this app with Firebase',
  );
}
