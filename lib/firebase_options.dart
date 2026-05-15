import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB2tfljATcALNLOghALHX3-fRszRUoqis8',
    appId: '1:272923374401:android:338d595ab228b7967427c0',
    messagingSenderId: '272923374401',
    projectId: 'ecommerce-app-cafbf',
    storageBucket: 'ecommerce-app-cafbf.firebasestorage.app',
  );
}
