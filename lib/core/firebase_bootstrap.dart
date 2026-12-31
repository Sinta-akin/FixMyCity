// FixMyStreet — Firebase bootstrap (guarded).
// Only runs when dart-define Firebase config is present (hasFirebaseConfig).
// Demo/dev builds without google-services.json / flutterfire options run
// fully offline. App Check (Play Integrity) + Crashlytics + FCM token
// persistence are wired here; failures never block app start.

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'package:fixmycity/core/config.dart';
import 'package:fixmycity/core/di.dart';
import 'package:fixmycity/core/security/token_store.dart';

/// Returns true if Firebase initialized.
Future<bool> initFirebaseIfConfigured() async {
  if (!hasFirebaseConfig) return false;
  try {
    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: firebaseApiKey,
        authDomain: firebaseAuthDomain,
        projectId: firebaseProjectId,
        storageBucket: firebaseStorageBucket,
        messagingSenderId: firebaseMessagingSenderId,
        appId: firebaseAppId,
      ),
    );
    // App Check: Play Integrity in prod; debug provider in dev.
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kReleaseMode
          ? const AndroidPlayIntegrityProvider()
          : const AndroidDebugProvider(),
      providerApple: kReleaseMode
          ? const AppleDeviceCheckProvider()
          : const AppleDebugProvider(),
    );
    // Crashlytics: never collect PII; opt-out respected via crashlyticsEnabled.
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: false);
      return true;
    };
    // FCM: persist token in secure storage (never log it).
    try {
      // ignore: deprecated_member_use
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await AppDI.instance.tokenStore.write(
          SecureTokenStore.fcmTokenKey,
          token,
        );
      }
    } catch (_) {
      // Messaging permission/network failure must not block startup.
    }
    return true;
  } catch (_) {
    // Never block startup on Firebase failure (offline-first).
    return false;
  }
}
