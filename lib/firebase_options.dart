import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// Firebase client options. The Web values come from the registered LOOM Web
/// app. They are public app identifiers, not service-account credentials.
class DefaultFirebaseOptions {
  static FirebaseOptions? get currentPlatform {
    if (!kIsWeb && defaultTargetPlatform != TargetPlatform.android) {
      return null;
    }
    if (kIsWeb) {
      return const FirebaseOptions(
        apiKey: 'AIzaSyDfuzlU7ygNWYxOTRsYplMHLSC4_Ce3xbU',
        appId: '1:159810338637:web:b0748fd2c4e9370f714104',
        authDomain: 'loom-ef0c7.firebaseapp.com',
        messagingSenderId: '159810338637',
        projectId: 'loom-ef0c7',
        storageBucket: 'loom-ef0c7.firebasestorage.app',
        measurementId: 'G-YS7C21FJPJ',
      );
    }

    const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
    const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
    const messagingSenderId = String.fromEnvironment(
      'FIREBASE_MESSAGING_SENDER_ID',
    );
    const androidAppId = String.fromEnvironment('FIREBASE_ANDROID_APP_ID');
    const appId = androidAppId;

    if (apiKey.isEmpty ||
        projectId.isEmpty ||
        messagingSenderId.isEmpty ||
        appId.isEmpty) {
      return null;
    }

    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: messagingSenderId,
      projectId: projectId,
    );
  }
}
