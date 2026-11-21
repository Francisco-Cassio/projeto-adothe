import 'package:firebase_core/firebase_core.dart';

Future<String?> readLocalEnvJson() async {
  try {
    final res = await firebaseHttpRequest('GET', 'env.json');
    if (res.statusCode == 200 && res.body.trimLeft().startsWith('{')) {
      return res.body;
    }
  } catch (_) {}
  return null;
}
