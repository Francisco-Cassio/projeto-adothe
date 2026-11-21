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

bool get suportaGoogleNativoAndroid => false;

Future<AndroidGoogleAuthResult> solicitarTokenGoogleAndroid(
  String webClientId,
) async {
  return const AndroidGoogleAuthResult(
    ok: false,
    errorCode: 'unsupported-platform',
    errorMessage: 'Login nativo Google disponível apenas no Android.',
  );
}

Future<void> desconectarGoogleAndroid() async {}
