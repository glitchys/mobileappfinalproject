import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError('This app supports Android and iOS only.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDzCu20K8dJVCTuL0Po9MJo7AnvYWYoB8A',
    appId: '1:405826060948:android:8b872c68839abcd472ea81',
    messagingSenderId: '405826060948',
    projectId: 'flutterfinalproj-8b483',
    storageBucket: 'flutterfinalproj-8b483.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAKycJiAut_eEScOqoPQDnZv6Fj2aqIMtw',
    appId: '1:405826060948:ios:1d02a8c15d5b956d72ea81',
    messagingSenderId: '405826060948',
    projectId: 'flutterfinalproj-8b483',
    storageBucket: 'flutterfinalproj-8b483.firebasestorage.app',
    iosBundleId: 'com.studenttasks.studentTaskManager',
  );
}
