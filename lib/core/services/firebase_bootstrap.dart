import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Starts Firebase when native configuration is present. A missing
/// google-services file keeps the app in an explicit local preview mode.
abstract final class FirebaseBootstrap {
  static bool isConfigured = false;

  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      isConfigured = true;
      if (!kIsWeb) {
        await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
          !kDebugMode,
        );
      }
    } catch (error) {
      debugPrint('OpsCare preview mode: Firebase is not configured ($error)');
    }
  }

  static void recordFlutterError(FlutterErrorDetails details) {
    if (isConfigured) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    }
  }

  static void recordError(
    Object error,
    StackTrace stack, {
    bool fatal = false,
  }) {
    if (isConfigured) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: fatal);
    }
  }
}
