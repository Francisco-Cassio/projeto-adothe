import 'dart:io';

Future<bool> abrirUrlExterna(String url) async {
  try {
    if (Platform.isWindows) {
      await Process.start('cmd', ['/c', 'start', '', url], runInShell: true);
      return true;
    }
    if (Platform.isMacOS) {
      await Process.start('open', [url]);
      return true;
    }
    if (Platform.isLinux) {
      await Process.start('xdg-open', [url]);
      return true;
    }
    if (Platform.isAndroid) {
      await Process.start(
        'am',
        ['start', '-a', 'android.intent.action.VIEW', '-d', url],
      );
      return true;
    }
  } catch (_) {}
  return false;
}
