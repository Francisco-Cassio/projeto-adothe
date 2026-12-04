export 'src/firebase_http.dart';

class FirebaseOptions {
  final String apiKey;
  final String appId;
  final String messagingSenderId;
  final String projectId;
  final String? authDomain;
  final String? storageBucket;
  final String? measurementId;

  const FirebaseOptions({
    required this.apiKey,
    required this.appId,
    required this.messagingSenderId,
    required this.projectId,
    this.authDomain,
    this.storageBucket,
    this.measurementId,
  });
}

class FirebaseApp {
  final String name;
  final FirebaseOptions options;

  const FirebaseApp({
    required this.name,
    required this.options,
  });
}

class Firebase {
  static FirebaseApp? _app;
  static String? authToken;
  static Future<String?> Function()? onRefreshAuthToken;

  static FirebaseApp get app =>
      _app ??
      const FirebaseApp(
        name: '[DEFAULT]',
        options: FirebaseOptions(
          apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
          appId: '1:239135070795:web:f3fce014a29051d3e38bce',
          messagingSenderId: '239135070795',
          projectId: 'adothe-df95d',
          authDomain: 'adothe-df95d.firebaseapp.com',
          storageBucket: 'adothe-df95d.firebasestorage.app',
          measurementId: 'G-ECR7XCK6TH',
        ),
      );

  static Future<FirebaseApp> initializeApp({
    String? name,
    FirebaseOptions? options,
  }) async {
    _app = FirebaseApp(
      name: name ?? '[DEFAULT]',
      options: options ?? app.options,
    );
    return _app!;
  }
}
