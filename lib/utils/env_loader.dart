import 'dart:convert';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'env_reader_stub.dart'
    if (dart.library.io) 'env_reader_io.dart'
    if (dart.library.js_interop) 'env_reader_web.dart' as reader;

/// Carregador híbrido de variáveis de ambiente:
/// prioriza `--dart-define-from-file=env.json` e faz fallback automático
/// para o arquivo `env.json` local (ignorado pelo Git) em desenvolvimento.
class EnvConfig {
  EnvConfig._();

  static String _firebaseApiKey =
      const String.fromEnvironment('FIREBASE_API_KEY');
  static String _googleMapsApiKey =
      const String.fromEnvironment('GOOGLE_MAPS_API_KEY');
  static String _googleWebClientId =
      const String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');

  static String get firebaseApiKey => _firebaseApiKey;
  static String get googleMapsApiKey => _googleMapsApiKey;
  static String get googleWebClientId => _googleWebClientId;

  static Future<void> ensureLoaded() async {
    if (_firebaseApiKey.isEmpty ||
        _googleMapsApiKey.isEmpty ||
        _googleWebClientId.isEmpty) {
      final raw = await reader.readLocalEnvJson();
      if (raw != null && raw.isNotEmpty) {
        try {
          final map = jsonDecode(raw) as Map<String, dynamic>;
          final fb = (map['FIREBASE_API_KEY'] ?? '').toString().trim();
          final gm = (map['GOOGLE_MAPS_API_KEY'] ?? '').toString().trim();
          final gwc = (map['GOOGLE_WEB_CLIENT_ID'] ?? '').toString().trim();

          if (_firebaseApiKey.isEmpty &&
              fb.isNotEmpty &&
              !fb.startsWith('SUA_')) {
            _firebaseApiKey = fb;
          }
          if (_googleMapsApiKey.isEmpty &&
              gm.isNotEmpty &&
              !gm.startsWith('SUA_')) {
            _googleMapsApiKey = gm;
          }
          if (_googleWebClientId.isEmpty &&
              gwc.isNotEmpty &&
              !gwc.startsWith('SEU_')) {
            _googleWebClientId = gwc;
          }
        } catch (_) {}
      }
    }

    if (GoogleMap.defaultApiKey.isEmpty && _googleMapsApiKey.isNotEmpty) {
      GoogleMap.defaultApiKey = _googleMapsApiKey;
    }
  }
}
