import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android: return android;
      case TargetPlatform.iOS: return ios;
      default:
        throw UnsupportedError('DefaultFirebaseOptions are not supported for this platform.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDpG_WjNHCQXJMxe12Yjk3LDt82G766syY',
    appId: '1:662543825200:web:bf06dcb5463c94ec0e70f5',
    messagingSenderId: '662543825200',
    projectId: 'my-app-26d42',
    authDomain: 'my-app-26d42.firebaseapp.com',
    storageBucket: 'my-app-26d42.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDpG_WjNHCQXJMxe12Yjk3LDt82G766syY',
    appId: '1:662543825200:android:bf06dcb5463c94ec0e70f5', // Replace this if different in Console
    messagingSenderId: '662543825200',
    projectId: 'my-app-26d42',
    storageBucket: 'my-app-26d42.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDpG_WjNHCQXJMxe12Yjk3LDt82G766syY',
    appId: '1:662543825200:ios:bf06dcb5463c94ec0e70f5', // Placeholder
    messagingSenderId: '662543825200',
    projectId: 'my-app-26d42',
    storageBucket: 'my-app-26d42.firebasestorage.app',
    iosBundleId: 'com.rithan.lostfound.lost_found_app',
  );
}
