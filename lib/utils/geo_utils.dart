import 'dart:math' as math;
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Utilitários geográficos para cálculos de distância esférica e rotas urbanas.
class GeoUtils {
  GeoUtils._();

  static const double _raioTerraKm = 6371.0;

  /// Calcula a distância geodésica em quilômetros entre dois pontos usando a
  /// Fórmula de Haversine, compensando a curvatura terrestre.
  static double calcularDistanciaHaversineKm(LatLng origem, LatLng destino) {
    final dLat = _grausParaRadianos(destino.latitude - origem.latitude);
    final dLon = _grausParaRadianos(destino.longitude - origem.longitude);

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_grausParaRadianos(origem.latitude)) *
            math.cos(_grausParaRadianos(destino.latitude)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);

    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return _raioTerraKm * c;
  }

  /// Estima o tempo médio de deslocamento urbano em Teresina (velocidade média ~28 km/h).
  static int estimarTempoDeslocamentoMin(double distanciaKm) {
    return math.max(4, (distanciaKm / 28.0 * 60.0).round());
  }

  /// Gera vértices intermediários suavizados para exibição da Polyline no mapa.
  static List<LatLng> interpolarRotaUrbana(LatLng origem, LatLng destino) {
    final midLat1 =
        origem.latitude + (destino.latitude - origem.latitude) * 0.35;
    final midLng1 =
        origem.longitude + (destino.longitude - origem.longitude) * 0.20;
    final midLat2 =
        origem.latitude + (destino.latitude - origem.latitude) * 0.72;
    final midLng2 =
        origem.longitude + (destino.longitude - origem.longitude) * 0.80;

    return [
      origem,
      LatLng(midLat1, midLng1),
      LatLng(midLat2, midLng2),
      destino,
    ];
  }

  static double _grausParaRadianos(double graus) => graus * (math.pi / 180.0);
}
