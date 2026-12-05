import 'package:flutter_test/flutter_test.dart';
import 'package:projeto_adocao/controllers/abrigo_controller.dart';
import 'package:projeto_adocao/controllers/auth_controller.dart';

void main() {
  group('AbrigoController (MVC)', () {
    final controller = AbrigoController.instance;

    setUp(() {
      controller.limparFiltros();
      controller.tracarRotaParaAbrigo(null);
    });

    test('Filtra abrigos por região de Teresina e por necessidade de doação', () {
      expect(controller.abrigosFiltrados.length, 6);

      controller.selecionarRegiao('Zona Leste');
      expect(
        controller.abrigosFiltrados.every((a) => a.zona == 'Zona Leste'),
        true,
      );

      controller.limparFiltros();
      controller.definirApenasComDoacao(true);
      expect(controller.abrigosFiltrados.length, 5);
      expect(
        controller.abrigosFiltrados.every((a) => a.precisaDoacao),
        true,
      );
    });

    test('Gera polyline ativa ao traçar rota até um abrigo', () {
      final abrigo = controller.todosAbrigos.first;
      expect(controller.polylinesRotaAtiva.isEmpty, true);

      controller.tracarRotaParaAbrigo(abrigo);
      expect(controller.abrigoComRotaAtiva, abrigo);
      expect(controller.polylinesRotaAtiva.length, 1);
      expect(controller.polylinesRotaAtiva.first.points.length >= 2, true);
    });
  });

  group('AuthController (Modo Visitante vs Autenticado)', () {
    final auth = AuthController.instance;

    test('Modo visitante permite acessar o app mas bloqueia agendamentos', () async {
      await auth.sair();
      expect(auth.podeAcessarApp, false);
      expect(auth.podeAgendar, false);

      auth.entrarComoVisitante();
      expect(auth.modoVisitante, true);
      expect(auth.podeAcessarApp, true);
      expect(auth.podeAgendar, false);

      await auth.sair();
      expect(auth.modoVisitante, false);
    });
  });
}
