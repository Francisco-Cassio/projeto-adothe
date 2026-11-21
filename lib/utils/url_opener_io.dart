import 'dart:io';
import 'package:flutter/services.dart';

const MethodChannel _urlChannel =
    MethodChannel('br.com.moura.projeto_adocao/url_opener');

Future<bool> abrirUrlExterna(String url) async {
  try {
    if (Platform.isAndroid) {
      final abriu = await _urlChannel.invokeMethod<bool>(
        'openUrl',
        {'url': url},
      );
      return abriu == true;
    }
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
  } catch (_) {}
  return false;
}

Future<(double, double)?> obterLocalizacaoGpsAtual() async {
  try {
    if (Platform.isAndroid) {
      final raw = await _urlChannel
          .invokeMethod<Map<Object?, Object?>>('getCurrentLocation');
      if (raw != null) {
        final lat = (raw['lat'] as num?)?.toDouble();
        final lng = (raw['lng'] as num?)?.toDouble();
        if (lat != null && lng != null) {
          return (lat, lng);
        }
      }
    }
  } catch (_) {}
  return null;
}
