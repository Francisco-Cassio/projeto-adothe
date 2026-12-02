import 'firebase_http_io.dart'
    if (dart.library.js_interop) 'firebase_http_web.dart' as impl;

class FirebaseHttpResponse {
  final int statusCode;
  final String body;

  const FirebaseHttpResponse(this.statusCode, this.body);
}

Future<FirebaseHttpResponse> firebaseHttpRequest(
  String method,
  String url, {
  Map<String, String>? headers,
  String? body,
}) {
  return impl.performHttpRequest(
    method,
    url,
    headers: headers,
    body: body,
  );
}
