import 'google_auth_bridge.dart';

bool get supportsGooglePopup => false;

Future<GoogleSignInBridgeResult> performGoogleSignInPopup({
  required String apiKey,
  required String authDomain,
  required String projectId,
  required String appId,
}) async {
  return const GoogleSignInBridgeResult(
    ok: false,
    errorCode: 'unsupported-platform',
    errorMessage: 'O popup oficial do Google está disponível no navegador Web.',
  );
}

Future<void> performGoogleSignOut() async {}
