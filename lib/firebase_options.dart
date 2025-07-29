import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDr9YaE8UMpHejpTKjNwyL-V0KL_YRZMiU',
    authDomain: 'grabpaq.firebaseapp.com',
    projectId: 'grabpaq',
    storageBucket: 'grabpaq.appspot.com',
    messagingSenderId: '555698710784',
    appId: '1:555698710784:web:d447206da174e9da306be5',
    measurementId: 'G-KEKK108W4E',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDr9YaE8UMpHejpTKjNwyL-V0KL_YRZMiU',
    appId: '1:555698710784:android:d447206da174e9da306be5',
    messagingSenderId: '555698710784',
    projectId: 'grabpaq',
    storageBucket: 'grabpaq.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDr9YaE8UMpHejpTKjNwyL-V0KL_YRZMiU',
    appId: '1:555698710784:ios:d447206da174e9da306be5',
    messagingSenderId: '555698710784',
    projectId: 'grabpaq',
    storageBucket: 'grabpaq.appspot.com',
    iosBundleId: 'com.id.grab_pack',
  );
}
