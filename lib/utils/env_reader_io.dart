import 'dart:io';

Future<String?> readLocalEnvJson() async {
  try {
    final file = File('env.json');
    if (await file.exists()) {
      return await file.readAsString();
    }
  } catch (_) {}
  return null;
}
