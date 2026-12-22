import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';
import 'app_config.dart';

class FirebaseBootstrapResult {
  const FirebaseBootstrapResult({
    required this.initialized,
    required this.usingEmulators,
    this.errorMessage,
  });

  final bool initialized;
  final bool usingEmulators;
  final String? errorMessage;
}

/// Initializes Firebase safely without crashing when local FlutterFire config
/// (`google-services.json` / `firebase_options.dart`) is not yet generated.
abstract final class FirebaseBootstrap {
  static const String _emulatorHost = String.fromEnvironment(
    'EMULATOR_HOST',
    defaultValue: '10.0.2.2',
  );

  static Future<FirebaseBootstrapResult> initialize(AppConfig config) async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      final useEmulators = config.useEmulators && !kReleaseMode;
      if (useEmulators) {
        await FirebaseAuth.instance.useAuthEmulator(_emulatorHost, 9099);
        FirebaseFirestore.instance.useFirestoreEmulator(_emulatorHost, 8080);
      }

      // App Check starts in debug/monitor mode for dev/staging and Play Integrity for prod.
      // Wrapped separately so missing debug-token registration never blocks auth/Firestore in dev.
      try {
        await FirebaseAppCheck.instance.activate(
          providerAndroid: config.environment == AppEnvironment.prod
              ? const AndroidPlayIntegrityProvider()
              : const AndroidDebugProvider(),
        );
      } catch (appCheckError) {
        debugPrint('App Check activation skipped: $appCheckError');
      }

      return FirebaseBootstrapResult(
        initialized: true,
        usingEmulators: useEmulators,
      );
    } catch (error) {
      debugPrint('Firebase initialization skipped or failed: $error');
      return FirebaseBootstrapResult(
        initialized: false,
        usingEmulators: false,
        errorMessage: 'Firebase is not yet configured for this environment. Run flutterfire configure.',
      );
    }
  }
}
