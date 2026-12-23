// Firebase configuration generated from the registered Android app's
// google-services.json. Values are copied from the official Firebase file;
// do not edit them manually. Re-run FlutterFire configuration when adding
// another platform or changing Firebase projects.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions are not configured for web. '
        'Register the web app and run FlutterFire configuration.',
      );
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform. '
          'Android is currently registered; configure each additional '
          'platform with FlutterFire before use.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBEZ2wxOktDKwwJLl-hYm4-KaYbsIxk3AE',
    appId: '1:511094344664:android:44302b64640264addac0ad',
    messagingSenderId: '511094344664',
    projectId: 'sos-py-final-2027',
    storageBucket: 'sos-py-final-2027.firebasestorage.app',
  );
}
