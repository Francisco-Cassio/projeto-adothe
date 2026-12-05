import 'package:flutter_test/flutter_test.dart';
import 'package:projeto_adocao/controllers/auth_controller.dart';
import 'package:projeto_adocao/main.dart';

void main() {
  testWidgets('Renderiza tela de autenticação completa do AdoTHE',
      (WidgetTester tester) async {
    await AuthController.instance.sair();
    await tester.pumpWidget(const AdotaTeresinaApp());
    await tester.pump();

    expect(find.text('AdoTHE'), findsOneWidget);
    expect(find.text('Entrar'), findsWidgets);
    expect(find.text('Criar Conta'), findsOneWidget);
    expect(find.text('Esqueci minha senha'), findsOneWidget);
    expect(find.text('Continuar com Google'), findsOneWidget);
    expect(find.text('Entrar sem login (Visitante)'), findsOneWidget);
  });
}
