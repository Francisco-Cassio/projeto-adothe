import 'dart:js_interop';
import 'firebase_http.dart';

@JS('fetch')
external JSPromise<_JSResponse> _fetch(JSString url, _JSRequestInit init);

@JS('Headers')
extension type _JSHeaders._(JSObject _) implements JSObject {
  external factory _JSHeaders();
  external void append(JSString name, JSString value);
}

extension type _JSRequestInit._(JSObject _) implements JSObject {
  external factory _JSRequestInit({
    JSString method,
    JSObject headers,
    JSString body,
    JSString cache,
  });

  external factory _JSRequestInit.withoutBody({
    JSString method,
    JSObject headers,
    JSString cache,
  });
}

extension type _JSResponse._(JSObject _) implements JSObject {
  external JSNumber get status;
  external JSPromise<JSString> text();
}

Future<FirebaseHttpResponse> performHttpRequest(
  String method,
  String url, {
  Map<String, String>? headers,
  String? body,
}) async {
  final jsHeaders = _JSHeaders();
  headers?.forEach((k, v) {
    jsHeaders.append(k.toJS, v.toJS);
  });

  final init = body != null
      ? _JSRequestInit(
          method: method.toJS,
          headers: jsHeaders,
          body: body.toJS,
          cache: 'no-store'.toJS,
        )
      : _JSRequestInit.withoutBody(
          method: method.toJS,
          headers: jsHeaders,
          cache: 'no-store'.toJS,
        );

  final response = await _fetch(url.toJS, init).toDart;
  final text = (await response.text().toDart).toDart;
  return FirebaseHttpResponse(response.status.toDartInt, text);
}
