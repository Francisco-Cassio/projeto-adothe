import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:projeto_adocao/data/teresina_abrigos_data.dart';
import 'package:projeto_adocao/models/abrigo_model.dart';
import 'package:projeto_adocao/utils/geo_utils.dart';
import 'package:projeto_adocao/utils/validators.dart';

void main() {
  group('Modelos de Domínio (AbrigoAdocao e SolicitacaoAdocao)', () {
    test('Serializa e desserializa SolicitacaoAdocao preservando campos', () {
      final original = SolicitacaoAdocao(
        id: 'SOL-101',
        userId: 'uid_abc123',
        abrigoId: 'abrigo_apipa',
        tipoAgendamento: 'Adoção',
        nomeAdotante: 'Francisco Cássio',
        telefone: '(86) 99999-1111',
        email: 'cassio@exemplo.com',
        bairroMoradia: 'Ininga, Teresina - PI',
        abrigoNome: 'APIPA',
        animalNome: 'Poti',
        dataVisita: 'Sábado às 10:00',
        observacoes: 'Adoção responsável',
        criadoEm: DateTime(2026, 12, 5, 14, 0),
      );

      final mapa = original.toMap();
      final restaurado = SolicitacaoAdocao.fromMap(mapa);

      expect(restaurado.id, 'SOL-101');
      expect(restaurado.userId, 'uid_abc123');
      expect(restaurado.abrigoId, 'abrigo_apipa');
      expect(restaurado.tipoAgendamento, 'Adoção');
      expect(restaurado.animalNome, 'Poti');
      expect(restaurado.bairroMoradia, 'Ininga, Teresina - PI');
    });

    test('Todos os abrigos de Teresina possuem coordenadas válidas', () {
      const abrigos = TeresinaAbrigosRepository.abrigosTeresina;
      expect(abrigos.length, 6);
      for (final abrigo in abrigos) {
        expect(abrigo.latitude < -5.0, true);
        expect(abrigo.longitude < -42.7, true);
        expect(abrigo.animaisDisponiveis.isNotEmpty, true);
      }
    });
  });

  group('Utilitários Geográficos e Validadores', () {
    test('Calcula distância Haversine positiva em Teresina', () {
      const centro = LatLng(-5.0892, -42.8096);
      const ininga = LatLng(-5.0569, -42.7905);
      final km = GeoUtils.calcularDistanciaHaversineKm(centro, ininga);
      expect(km > 3.5 && km < 5.0, true);
      expect(GeoUtils.estimarTempoDeslocamentoMin(km) >= 4, true);
    });

    test('Valida e-mail, senha e campos obrigatórios corretamente', () {
      expect(AppValidators.validarEmail('') != null, true);
      expect(AppValidators.validarEmail('invalido') != null, true);
      expect(AppValidators.validarEmail('usuario@ifpi.edu.br'), null);

      expect(AppValidators.validarSenha('123') != null, true);
      expect(AppValidators.validarSenha('123456'), null);

      expect(
        AppValidators.validarConfirmacaoSenha('abc', '123456') != null,
        true,
      );
      expect(AppValidators.validarConfirmacaoSenha('123456', '123456'), null);
    });
  });
}
