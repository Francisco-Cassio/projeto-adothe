import 'dart:convert';
import 'dart:js_interop';
import 'google_auth_bridge.dart';

@JS('adotheGoogleSignIn')
external JSPromise<JSString> _adotheGoogleSignIn(
  JSString apiKey,
  JSString authDomain,
  JSString projectId,
  JSString appId,
);

@JS('adotheGoogleSignOut')
external JSPromise<JSBoolean> _adotheGoogleSignOut();

bool get supportsGooglePopup => true;

Future<GoogleSignInBridgeResult> performGoogleSignInPopup({
  required String apiKey,
  required String authDomain,
  required String projectId,
  required String appId,
}) async {
  try {
    final raw = (await _adotheGoogleSignIn(
      apiKey.toJS,
      authDomain.toJS,
      projectId.toJS,
      appId.toJS,
    ).toDart)
        .toDart;

    final data = jsonDecode(raw) as Map<String, dynamic>;
    if (data['ok'] == true) {
      return GoogleSignInBridgeResult(
        ok: true,
        uid: (data['uid'] ?? '').toString(),
        email: (data['email'] ?? '').toString(),
        displayName: (data['displayName'] ?? '').toString(),
        idToken: (data['idToken'] ?? '').toString(),
        refreshToken: (data['refreshToken'] ?? '').toString(),
      );
    }

    return GoogleSignInBridgeResult(
      ok: false,
      errorCode: (data['code'] ?? 'google-auth-error').toString(),
      errorMessage: (data['message'] ?? 'Falha ao autenticar com o Google.')
          .toString(),
    );
  } catch (e) {
    return GoogleSignInBridgeResult(
      ok: false,
      errorCode: 'js-interop-error',
      errorMessage:
          'Recarregue a página (Ctrl+Shift+R) para ativar o login oficial do Google. ($e)',
    );
  }
}

Future<void> performGoogleSignOut() async {
  try {
    await _adotheGoogleSignOut().toDart;
  } catch (_) {}
}
