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
  apiKey: "AIzaSyADw5eQpQRQiawtYoC_n14VIeZJM1WcIBo",
  authDomain: "insta-wash01.firebaseapp.com",
  databaseURL: "https://insta-wash01-default-rtdb.firebaseio.com",
  projectId: "insta-wash01",
  storageBucket: "insta-wash01.appspot.com",
  messagingSenderId: "397876177539",
  appId: "1:397876177539:web:7e8e31b678320cb230c9b6",
  measurementId: "G-PEVXGV7NXB"
  );

  static const FirebaseOptions android = FirebaseOptions(
  apiKey: "AIzaSyADw5eQpQRQiawtYoC_n14VIeZJM1WcIBo",
  authDomain: "insta-wash01.firebaseapp.com",
  databaseURL: "https://insta-wash01-default-rtdb.firebaseio.com",
  projectId: "insta-wash01",
  storageBucket: "insta-wash01.appspot.com",
  messagingSenderId: "397876177539",
  appId: "1:397876177539:web:7e8e31b678320cb230c9b6",
  measurementId: "G-PEVXGV7NXB"
  );

  static const FirebaseOptions ios = FirebaseOptions(
  apiKey: "AIzaSyADw5eQpQRQiawtYoC_n14VIeZJM1WcIBo",
  authDomain: "insta-wash01.firebaseapp.com",
  databaseURL: "https://insta-wash01-default-rtdb.firebaseio.com",
  projectId: "insta-wash01",
  storageBucket: "insta-wash01.appspot.com",
  messagingSenderId: "397876177539",
  appId: "1:397876177539:web:7e8e31b678320cb230c9b6",
  measurementId: "G-PEVXGV7NXB"
  );
}
