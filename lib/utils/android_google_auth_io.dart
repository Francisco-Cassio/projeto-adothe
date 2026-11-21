import 'dart:io';
import 'package:flutter/services.dart';

class AndroidGoogleAuthResult {
  final bool ok;
  final String? idToken;
  final String? errorCode;
  final String? errorMessage;

  const AndroidGoogleAuthResult({
    required this.ok,
    this.idToken,
    this.errorCode,
    this.errorMessage,
  });
}

const MethodChannel _googleAuthChannel =
    MethodChannel('br.com.moura.projeto_adocao/google_auth');

bool get suportaGoogleNativoAndroid => Platform.isAndroid;

Future<AndroidGoogleAuthResult> solicitarTokenGoogleAndroid(
  String webClientId,
) async {
  if (!Platform.isAndroid) {
    return const AndroidGoogleAuthResult(
      ok: false,
      errorCode: 'unsupported-platform',
      errorMessage: 'Login nativo Google disponível apenas no Android.',
    );
  }
  try {
    final raw = await _googleAuthChannel.invokeMethod<Map<Object?, Object?>>(
      'signIn',
      {'webClientId': webClientId},
    );
    if (raw != null && raw['ok'] == true) {
      final token = (raw['idToken'] ?? '').toString();
      if (token.isNotEmpty) {
        return AndroidGoogleAuthResult(ok: true, idToken: token);
      }
    }
    return AndroidGoogleAuthResult(
      ok: false,
      errorCode: (raw?['code'] ?? 'google-auth-error').toString(),
      errorMessage:
          (raw?['message'] ?? 'Não foi possível entrar com o Google.')
              .toString(),
    );
  } catch (e) {
    return AndroidGoogleAuthResult(
      ok: false,
      errorCode: 'channel-error',
      errorMessage: 'Falha ao abrir Login com Google no Android: $e',
    );
  }
}

Future<void> desconectarGoogleAndroid() async {
  if (!Platform.isAndroid) return;
  try {
    await _googleAuthChannel.invokeMethod<bool>('signOut');
  } catch (_) {}
}
