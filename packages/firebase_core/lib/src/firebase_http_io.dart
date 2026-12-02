import 'dart:convert';
import 'dart:io';
import 'firebase_http.dart';

Future<FirebaseHttpResponse> performHttpRequest(
  String method,
  String url, {
  Map<String, String>? headers,
  String? body,
}) async {
  final client = HttpClient();
  client.connectionTimeout = const Duration(seconds: 8);
  try {
    final uri = Uri.parse(url);
    final request = await client.openUrl(method, uri);
    headers?.forEach((k, v) {
      request.headers.set(k, v);
    });
    if (body != null) {
      final bytes = utf8.encode(body);
      request.contentLength = bytes.length;
      request.add(bytes);
    }
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();
    return FirebaseHttpResponse(response.statusCode, responseBody);
  } finally {
    client.close(force: true);
  }
}
