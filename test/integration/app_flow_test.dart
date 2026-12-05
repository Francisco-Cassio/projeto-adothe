import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projeto_adocao/controllers/auth_controller.dart';
import 'package:projeto_adocao/main.dart';

void main() {
  testWidgets(
      'Fluxo integrado: Login -> Modo Visitante -> Navegação e bloqueio de agendamento',
      (WidgetTester tester) async {
    await AuthController.instance.sair();
    await tester.pumpWidget(const AdotaTeresinaApp());
    await tester.pumpAndSettle();

    expect(find.text('AdoTHE'), findsOneWidget);
    expect(find.text('Esqueci minha senha'), findsOneWidget);
    expect(find.text('Continuar com Google'), findsOneWidget);

    final botaoVisitante = find.text('Entrar sem login (Visitante)');
    expect(botaoVisitante, findsOneWidget);
    await tester.ensureVisible(botaoVisitante);
    await tester.tap(botaoVisitante);
    await tester.pumpAndSettle();

    expect(find.text('Mapa'), findsOneWidget);
    expect(find.text('Adotar'), findsOneWidget);
    expect(find.text('Agendamentos'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);

    await tester.tap(find.text('Adotar'));
    await tester.pumpAndSettle();
    expect(find.text('Animais para Adotar'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);

    await tester.tap(find.text('Agendamentos'));
    await tester.pumpAndSettle();
    expect(find.text('Modo Visitante'), findsOneWidget);
    expect(find.text('Fazer Login ou Criar Conta'), findsOneWidget);
  });
}
