// GENERATED FILE — replace all placeholder values below with the real ones
// from your Firebase Console.
//
// How to get these values:
//  1. Go to https://console.firebase.google.com → Project: veylo-6013e
//  2. Project Settings (gear icon) → General → "Your apps" → select your Android app
//  3. Copy each field from the "SDK setup and configuration" section.
//
// Alternatively run:
//   dart pub global activate flutterfire_cli
//   flutterfire configure --project=veylo-6013e
// and this file will be auto-generated correctly.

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
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // ─── Android ──────────────────────────────────────────────────────────────
  // Replace ALL values below with the ones from your google-services.json
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD0mySbYwC4QnF4tQC44TAISMfhUkJEMhU',           // google-services.json → api_key[0].current_key
    appId: '1:989430001140:android:5ac112d4af5631ec24dda1',             // google-services.json → mobilesdk_app_id
    messagingSenderId: '989430001140',      // google-services.json → project_number
    projectId: 'veylo-6013e',                 // ✅ already known from Firebase Console URL
    storageBucket: 'veylo-6013e.firebasestorage.app', // usually projectId + .appspot.com
  );

  // ─── iOS (fill in later when you add iOS app) ─────────────────────────────
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: 'YOUR_IOS_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'veylo-6013e',
    storageBucket: 'veylo-6013e.appspot.com',
    iosBundleId: 'com.example.serviceMarketplace',
  );

  // ─── Web ──────────────────────────────────────────────────────────────────
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBNF1C2YUlqvqZSnGyOeOTv1QzQeygWd8Y',
    appId: '1:989430001140:web:9a6861cf36b1371c24dda1',
    messagingSenderId: '989430001140',
    projectId: 'veylo-6013e',
    storageBucket: 'veylo-6013e.firebasestorage.app',
    authDomain: 'veylo-6013e.firebaseapp.com',
    measurementId: 'G-510CVC20L3',
  );

  // ─── macOS ────────────────────────────────────────────────────────────────
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'YOUR_MACOS_API_KEY',
    appId: 'YOUR_MACOS_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'veylo-6013e',
    storageBucket: 'veylo-6013e.appspot.com',
    iosBundleId: 'com.example.serviceMarketplace',
  );

  // ─── Windows ──────────────────────────────────────────────────────────────
  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'YOUR_WINDOWS_API_KEY',
    appId: 'YOUR_WINDOWS_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'veylo-6013e',
    storageBucket: 'veylo-6013e.appspot.com',
  );
}
