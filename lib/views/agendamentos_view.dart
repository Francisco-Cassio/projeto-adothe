import 'package:flutter/material.dart';
import '../controllers/abrigo_controller.dart';
import '../controllers/auth_controller.dart';
import '../models/abrigo_model.dart';
import 'widgets/adocao_widgets.dart';

class AgendamentosView extends StatelessWidget {
  final void Function(AbrigoAdocao abrigo) onVerRotaNoMapa;

  const AgendamentosView({
    super.key,
    required this.onVerRotaNoMapa,
  });

  Color _corTipo(String tipo) {
    switch (tipo) {
      case 'Doação':
        return Colors.orange.shade800;
      case 'Visita':
        return Colors.blue.shade700;
      default:
        return const Color(0xFF5B21B6);
    }
  }

  IconData _iconeTipo(String tipo) {
    switch (tipo) {
      case 'Doação':
        return Icons.volunteer_activism;
      case 'Visita':
        return Icons.calendar_today;
      default:
        return Icons.pets;
    }
  }

  Future<void> _confirmarCancelamento(
    BuildContext context,
    AbrigoController controller,
    SolicitacaoAdocao item,
  ) async {
    final detalhePet =
        item.animalNome != null ? ' para ${item.animalNome}' : '';
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancelar agendamento?'),
        content: Text(
          'Deseja realmente cancelar este agendamento de '
          '${item.tipoAgendamento.toLowerCase()}$detalhePet em ${item.abrigoNome}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Voltar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.redAccent,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sim, cancelar'),
          ),
        ],
      ),
    );

    if (confirmar != true || !context.mounted) return;
    await controller.removerSolicitacao(item.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Agendamento cancelado.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!AuthController.instance.estaLogado) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: Colors.deepPurple.shade50,
                child: const Icon(
                  Icons.lock_outline,
                  size: 36,
                  color: Color(0xFF5B21B6),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Modo Visitante',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Você está navegando sem login e pode visualizar todos os abrigos e animais. Para agendar visitas, doações ou adoções, entre com sua conta.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontSize: 13.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () async {
                  await AuthController.instance.sair();
                  AbrigoController.instance.resetarEstadoSessao();
                  if (!context.mounted) return;
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil('/login', (route) => false);
                },
                icon: const Icon(Icons.login),
                label: const Text('Fazer Login ou Criar Conta'),
              ),
            ],
          ),
        ),
      );
    }

    final controller = AbrigoController.instance;
    final agendamentos = controller.solicitacoes;

    return Column(
      children: [
        if (!controller.firestoreConectado && !controller.carregandoFirestore)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            color: Colors.orange.shade50,
            child: Row(
              children: [
                Icon(
                  Icons.cloud_off_outlined,
                  size: 16,
                  color: Colors.orange.shade900,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Sem conexão — exibindo agendamentos deste dispositivo',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.orange.shade900,
                    ),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: controller.sincronizarComFirestore,
                  child: Text(
                    'Atualizar',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange.shade900,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (controller.carregandoFirestore)
          const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: RefreshIndicator(
            onRefresh: controller.sincronizarComFirestore,
            child: agendamentos.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      const SizedBox(height: 80),
                      Icon(
                        Icons.event_note_outlined,
                        size: 64,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Nenhum agendamento registrado',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Selecione um abrigo no mapa para agendar uma adoção, visita ou entrega de doação.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: agendamentos.length,
                    itemBuilder: (context, index) {
                      final item = agendamentos[index];
                      final abrigo = controller.obterAbrigoPorId(item.abrigoId);
                      final cor = _corTipo(item.tipoAgendamento);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: cor.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          _iconeTipo(item.tipoAgendamento),
                                          size: 14,
                                          color: cor,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          item.tipoAgendamento,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: cor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    tooltip: 'Cancelar agendamento',
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 20,
                                      color: Colors.redAccent,
                                    ),
                                    onPressed: () => _confirmarCancelamento(
                                      context,
                                      controller,
                                      item,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.abrigoNome,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14.5,
                                ),
                              ),
                              if (item.animalNome != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'Pet de interesse: ${item.animalNome}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF5B21B6),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.event,
                                    size: 15,
                                    color: Colors.black54,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    item.dataVisita,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.person_outline,
                                    size: 15,
                                    color: Colors.black54,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      '${item.nomeAdotante} • ${item.telefone}',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (item.bairroMoradia.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on_outlined,
                                      size: 15,
                                      color: Colors.black54,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        item.bairroMoradia,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              if (item.observacoes.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  item.observacoes,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade700,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                              const Divider(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () => onVerRotaNoMapa(abrigo),
                                    icon: const Icon(Icons.alt_route, size: 18),
                                    label: const Text('Traçar Rota'),
                                  ),
                                  const SizedBox(width: 6),
                                  FilledButton.tonalIcon(
                                    onPressed: () => abrirOuCopiarRotaExterna(
                                      context,
                                      controller,
                                      abrigo,
                                    ),
                                    icon: const Icon(
                                      Icons.directions,
                                      size: 18,
                                    ),
                                    label: const Text('Google Maps'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
