// FixMyStreet — Firebase options (generated shape, flutterfire-style).
// Project: fixmycity-57717. Values from `firebase apps:sdkconfig` output.
// Regenerate with: flutterfire configure
//   --project=fixmycity-57717
//   --android-package-name=com.fixmystreet.fixmystreet
//   --ios-bundle-id=com.fixmystreet.fixmystreet
// NOTE: oauthClientId / serverClientId are empty until Google Sign-In is
// enabled in the console and SHA-1 fingerprints are registered. Google
// sign-in will fail until then (see docs/SETUP.md).

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web - '
        'you can reconfigure this by running the FlutterFire CLI again.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDMWDGGq4YF7S2XS6ig_d6o4I8oqZ5oodE',
    appId: '1:643611885293:android:567d3f2ffd8724b511d6e4',
    messagingSenderId: '643611885293',
    projectId: 'fixmycity-57717',
    storageBucket: 'fixmycity-57717.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCg05CwPRH7A2h2jKubc-y0qnS6g646F3k',
    appId: '1:643611885293:ios:00320df0c7e2cd7d11d6e4',
    messagingSenderId: '643611885293',
    projectId: 'fixmycity-57717',
    storageBucket: 'fixmycity-57717.firebasestorage.app',
    iosBundleId: 'com.fixmystreet.fixmystreet',
  );
}
