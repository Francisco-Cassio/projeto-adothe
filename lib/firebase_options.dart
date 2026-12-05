import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'utils/env_loader.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return mobile;
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        return web;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions não está configurado para esta plataforma.',
        );
    }
  }

  static FirebaseOptions get web => FirebaseOptions(
        apiKey: EnvConfig.firebaseApiKey,
        appId: '1:239135070795:web:f3fce014a29051d3e38bce',
        messagingSenderId: '239135070795',
        projectId: 'adothe-df95d',
        authDomain: 'adothe-df95d.firebaseapp.com',
        storageBucket: 'adothe-df95d.firebasestorage.app',
        measurementId: 'G-ECR7XCK6TH',
      );

  static FirebaseOptions get mobile => FirebaseOptions(
        apiKey: EnvConfig.firebaseApiKey,
        appId: '1:239135070795:web:f3fce014a29051d3e38bce',
        messagingSenderId: '239135070795',
        projectId: 'adothe-df95d',
        storageBucket: 'adothe-df95d.firebasestorage.app',
      );
}
