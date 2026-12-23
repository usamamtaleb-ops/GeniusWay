// Firebase project geniusway-e88b2.
// Android uses the web app's keys for now, so the installed app reads and
// writes the same real database as the website. Registering a dedicated
// Android app in Firebase (package com.geniusway.geniusway, with the signing
// key's SHA-1) and running `flutterfire configure` later gives Android its
// own app id; that is also what Google sign-in inside the APK needs.
// iOS is still a placeholder.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return web;
    }
  }

  // Web app "GeniusWay Web" in Firebase project geniusway-e88b2.
  // These values are public by design; access is controlled by
  // firestore.rules and the Authentication settings.
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyA3qRAFw1SnVf9bPxE9f2H3O8CPi8AwYXs',
    appId: '1:483021343205:web:8371a004fb5882c029070c',
    messagingSenderId: '483021343205',
    projectId: 'geniusway-e88b2',
    authDomain: 'geniusway-e88b2.firebaseapp.com',
    storageBucket: 'geniusway-e88b2.firebasestorage.app',
    measurementId: 'G-8SC4M9Q9XZ',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA3qRAFw1SnVf9bPxE9f2H3O8CPi8AwYXs',
    appId: '1:483021343205:web:8371a004fb5882c029070c',
    messagingSenderId: '483021343205',
    projectId: 'geniusway-e88b2',
    authDomain: 'geniusway-e88b2.firebaseapp.com',
    storageBucket: 'geniusway-e88b2.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: 'REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'REPLACE_ME',
    iosBundleId: 'com.geniusway.geniusway',
  );
}
