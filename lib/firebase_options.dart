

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
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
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

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAvYDVrlmiQgACNQWWjqnr4w1C4IzMOezo',
    appId: '1:19592355175:web:f1b16dfcb9ead78f4f23c2',
    messagingSenderId: '19592355175',
    projectId: 'forsa-taniaa-47e09',
    authDomain: 'forsa-taniaa-47e09.firebaseapp.com',
    storageBucket: 'forsa-taniaa-47e09.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAEzDyGFGa__bcNhSoetTOU41dgY1XYb8g',
    appId: '1:19592355175:android:bcbd7fe6d625a0a44f23c2',
    messagingSenderId: '19592355175',
    projectId: 'forsa-taniaa-47e09',
    storageBucket: 'forsa-taniaa-47e09.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDbUNkhr12M2HltOnsLeqILJ9e4Oz7fSW0',
    appId: '1:19592355175:ios:0ed5a1c3425d73b04f23c2',
    messagingSenderId: '19592355175',
    projectId: 'forsa-taniaa-47e09',
    storageBucket: 'forsa-taniaa-47e09.firebasestorage.app',
    iosBundleId: 'com.example.flutterApplication1',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDbUNkhr12M2HltOnsLeqILJ9e4Oz7fSW0',
    appId: '1:19592355175:ios:0ed5a1c3425d73b04f23c2',
    messagingSenderId: '19592355175',
    projectId: 'forsa-taniaa-47e09',
    storageBucket: 'forsa-taniaa-47e09.firebasestorage.app',
    iosBundleId: 'com.example.flutterApplication1',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyAvYDVrlmiQgACNQWWjqnr4w1C4IzMOezo',
    appId: '1:19592355175:web:20f210a11062df0b4f23c2',
    messagingSenderId: '19592355175',
    projectId: 'forsa-taniaa-47e09',
    authDomain: 'forsa-taniaa-47e09.firebaseapp.com',
    storageBucket: 'forsa-taniaa-47e09.firebasestorage.app',
  );
}
