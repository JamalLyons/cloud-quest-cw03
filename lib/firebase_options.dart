// Generated for the iOS and Android apps with: flutterfire configure --project=my-product-app-e359e
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;

class DefaultFirebaseOptions {
  static const projectId = 'my-product-app-e359e';

  static FirebaseOptions get currentPlatform {
    if (defaultTargetPlatform == TargetPlatform.android) return android;
    return ios;
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDl1ZiJs4Xxdm9VwvflKxI2fwOb2l9Xzt0',
    appId: '1:726196252378:android:fec493d091ae0d57e03fe3',
    messagingSenderId: '726196252378',
    projectId: projectId,
    storageBucket: 'my-product-app-e359e.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAZpxiZmZ1La4meiYl8yKYKN59yuXysXz4',
    appId: '1:726196252378:ios:956e80f9503e45a9e03fe3',
    messagingSenderId: '726196252378',
    projectId: projectId,
    storageBucket: 'my-product-app-e359e.firebasestorage.app',
    iosBundleId: 'edu.gsu.mad.cloudQuest',
  );
}
