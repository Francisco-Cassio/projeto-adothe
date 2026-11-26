import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/abrigo_model.dart';
import '../utils/env_loader.dart';
import '../utils/geo_utils.dart';
import '../utils/url_opener.dart';

class EnderecoEncontrado {
  final String titulo;
  final String subtitulo;
  final LatLng coordenadas;
  final AbrigoAdocao? abrigo;

  const EnderecoEncontrado({
    required this.titulo,
    required this.subtitulo,
    required this.coordenadas,
    this.abrigo,
  });
}

class GoogleMapsService {
  GoogleMapsService._();
  static final GoogleMapsService instance = GoogleMapsService._();

  static String get apiKey => EnvConfig.googleMapsApiKey;
  static const LatLng centroTeresina = LatLng(-5.0892, -42.8016);

  LatLng _localizacaoUsuario = const LatLng(-5.0892, -42.8096);

  LatLng get localizacaoUsuario => _localizacaoUsuario;

  Future<bool> carregarLocalizacaoReal() async {
    final coords = await obterLocalizacaoGpsAtual();
    if (coords != null) {
      _localizacaoUsuario = LatLng(coords.$1, coords.$2);
      return true;
    }
    return false;
  }

  static const Map<String, LatLng> _locaisTeresina = {
    'Av. Frei Serafim, Centro': LatLng(-5.0865, -42.8045),
    'Ininga / UFPI - Zona Leste': LatLng(-5.0569, -42.7905),
    'Fátima - Zona Leste': LatLng(-5.0705, -42.7915),
    'Noivos / Av. João XXIII': LatLng(-5.0815, -42.7795),
    'Dirceu Arcoverde / Itararé - Zona Sudeste': LatLng(-5.1072, -42.7525),
    'São Pedro / Piçarra - Zona Sul': LatLng(-5.1145, -42.8012),
    'Mocambinho / Poti Velho - Zona Norte': LatLng(-5.0415, -42.8255),
    'Morros / Santa Isabel - Zona Leste': LatLng(-5.0642, -42.7485),
    'Parque Piauí - Zona Sul': LatLng(-5.1420, -42.7920),
    'Shopping Rio Poty, Cabral': LatLng(-5.0758, -42.7950),
  };

  double calcularDistanciaKm(LatLng origem, LatLng destino) {
    return GeoUtils.calcularDistanciaHaversineKm(origem, destino);
  }

  int estimarTempoMinutos(double distanciaKm) {
    return GeoUtils.estimarTempoDeslocamentoMin(distanciaKm);
  }

  List<LatLng> gerarPontosRota(LatLng origem, LatLng destino) {
    return GeoUtils.interpolarRotaUrbana(origem, destino);
  }

  /// Busca endereços, bairros e abrigos combinando correspondência local imediata
  /// e consulta à API oficial Google Maps Geocoding em Teresina - PI.
  Future<List<EnderecoEncontrado>> buscarEnderecos(
    String consulta,
    List<AbrigoAdocao> abrigos,
  ) async {
    final termo = consulta.trim().toLowerCase();
    final resultados = <EnderecoEncontrado>[];

    for (final abrigo in abrigos) {
      final texto =
          '${abrigo.sigla} ${abrigo.nome} ${abrigo.bairro} ${abrigo.endereco} ${abrigo.zona}'
              .toLowerCase();
      if (termo.isEmpty || texto.contains(termo)) {
        resultados.add(
          EnderecoEncontrado(
            titulo: abrigo.sigla,
            subtitulo: '${abrigo.endereco} (${abrigo.zona})',
            coordenadas: abrigo.coordenadas,
            abrigo: abrigo,
          ),
        );
      }
    }

    for (final entry in _locaisTeresina.entries) {
      if (termo.isNotEmpty && entry.key.toLowerCase().contains(termo)) {
        resultados.add(
          EnderecoEncontrado(
            titulo: entry.key,
            subtitulo: 'Teresina - PI',
            coordenadas: entry.value,
          ),
        );
      }
    }

    if (termo.length >= 3) {
      try {
        final query = Uri.encodeComponent('$consulta, Teresina - PI, Brasil');
        final url =
            'https://maps.googleapis.com/maps/api/geocode/json?address=$query&language=pt-BR&key=$apiKey';
        final res = await firebaseHttpRequest('GET', url);
        if (res.statusCode == 200 && res.body.isNotEmpty) {
          final decoded = jsonDecode(res.body) as Map<String, dynamic>;
          final items = decoded['results'] as List<dynamic>?;
          if (items != null) {
            for (final raw in items.take(3)) {
              final map = raw as Map<String, dynamic>;
              final formatted = (map['formatted_address'] ?? '').toString();
              final loc = ((map['geometry'] as Map<String, dynamic>?)?[
                      'location']) as Map<String, dynamic>?;
              final lat = (loc?['lat'] as num?)?.toDouble();
              final lng = (loc?['lng'] as num?)?.toDouble();
              if (lat != null && lng != null && formatted.isNotEmpty) {
                resultados.add(
                  EnderecoEncontrado(
                    titulo: formatted,
                    subtitulo: 'Google Maps Geocoding',
                    coordenadas: LatLng(lat, lng),
                  ),
                );
              }
            }
          }
        }
      } catch (_) {}
    }

    return resultados;
  }

  /// Gera URL oficial do Google Maps omitindo `origin` para que o aplicativo
  /// utilize automaticamente a localização GPS atual do usuário.
  String gerarUrlRotaGoogleMaps(LatLng destino) {
    return 'https://www.google.com/maps/dir/?api=1'
        '&destination=${destino.latitude},${destino.longitude}'
        '&travelmode=driving';
  }

  Future<bool> abrirRotaNoGoogleMaps(LatLng destino) {
    final url = gerarUrlRotaGoogleMaps(destino);
    return abrirUrlExterna(url);
  }
}
