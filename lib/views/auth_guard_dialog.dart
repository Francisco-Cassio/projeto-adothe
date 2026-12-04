import 'package:flutter/material.dart';
import '../controllers/abrigo_controller.dart';
import '../controllers/auth_controller.dart';

Future<void> mostrarDialogoLoginNecessario(
  BuildContext context, {
  String acao = 'realizar agendamentos',
}) async {
  final irParaLogin = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Row(
        children: [
          Icon(Icons.lock_outline, color: Color(0xFF5B21B6)),
          SizedBox(width: 8),
          Expanded(child: Text('Login necessário')),
        ],
      ),
      content: Text(
        'Você está navegando como visitante. Faça login ou crie uma conta para $acao (visita, doação ou adoção).',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Continuar navegando'),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.pop(ctx, true),
          icon: const Icon(Icons.login, size: 18),
          label: const Text('Fazer Login'),
        ),
      ],
    ),
  );

  if (irParaLogin == true && context.mounted) {
    await AuthController.instance.sair();
    AbrigoController.instance.resetarEstadoSessao();
    if (!context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }
}
