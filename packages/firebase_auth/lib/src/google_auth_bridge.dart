import 'google_auth_bridge_stub.dart'
    if (dart.library.js_interop) 'google_auth_bridge_web.dart' as impl;

class GoogleSignInBridgeResult {
  final bool ok;
  final String? uid;
  final String? email;
  final String? displayName;
  final String? idToken;
  final String? refreshToken;
  final String? errorCode;
  final String? errorMessage;

  const GoogleSignInBridgeResult({
    required this.ok,
    this.uid,
    this.email,
    this.displayName,
    this.idToken,
    this.refreshToken,
    this.errorCode,
    this.errorMessage,
  });
}

bool get supportsGooglePopup => impl.supportsGooglePopup;

Future<GoogleSignInBridgeResult> performGoogleSignInPopup({
  required String apiKey,
  required String authDomain,
  required String projectId,
  required String appId,
}) {
  return impl.performGoogleSignInPopup(
    apiKey: apiKey,
    authDomain: authDomain,
    projectId: projectId,
    appId: appId,
  );
}

Future<void> performGoogleSignOut() => impl.performGoogleSignOut();
