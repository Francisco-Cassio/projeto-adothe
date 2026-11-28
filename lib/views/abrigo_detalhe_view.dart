import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../controllers/abrigo_controller.dart';
import '../controllers/auth_controller.dart';
import '../models/abrigo_model.dart';
import 'auth_guard_dialog.dart';
import 'formulario_adocao_view.dart';
import 'widgets/adocao_widgets.dart';

class AbrigoDetalheView extends StatelessWidget {
  final AbrigoAdocao abrigo;

  const AbrigoDetalheView({super.key, required this.abrigo});

  void _abrirAgendamento(
    BuildContext context, {
    AnimalAdocao? animal,
    required String tipoInicial,
    required String acao,
  }) {
    if (!AuthController.instance.podeAgendar) {
      mostrarDialogoLoginNecessario(context, acao: acao);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormularioAdocaoView(
          abrigo: abrigo,
          animalSelecionado: animal,
          tipoInicial: tipoInicial,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AbrigoController.instance;
    final distKm = controller.calcularDistanciaAteAbrigoKm(abrigo);
    final tempoMin = controller.estimarTempoMinutosAteAbrigo(abrigo);

    return Scaffold(
      appBar: AppBar(title: Text(abrigo.sigla)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 190,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: abrigo.coordenadas,
                  zoom: 15.0,
                ),
                markers: {
                  Marker(
                    markerId: MarkerId(abrigo.id),
                    position: abrigo.coordenadas,
                    icon: BitmapDescriptor.defaultMarkerWithHue(
                      abrigo.markerHue,
                    ),
                    infoWindow: InfoWindow(
                      title: abrigo.sigla,
                      snippet: abrigo.bairro,
                    ),
                  ),
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => abrirOuCopiarRotaExterna(
                    context,
                    controller,
                    abrigo,
                  ),
                  icon: const Icon(Icons.directions),
                  label: const Text('Abrir no Google Maps'),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () {
                  controller.tracarRotaParaAbrigo(abrigo);
                  Navigator.pop(context, true);
                },
                icon: const Icon(Icons.alt_route),
                label: const Text('Traçar Rota'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            abrigo.nome,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              Chip(
                label: Text(abrigo.zona),
                avatar: const Icon(Icons.place, size: 16),
              ),
              Chip(
                label: Text('${distKm.toStringAsFixed(1)} km • ~$tempoMin min'),
                avatar: const Icon(Icons.directions_car, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(abrigo.descricao, style: const TextStyle(color: Colors.black87)),
          const Divider(height: 24),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.location_on, color: Colors.deepPurple),
            title: Text(abrigo.endereco),
            subtitle: Text(
              'Coordenadas: ${abrigo.latitude.toStringAsFixed(4)}, ${abrigo.longitude.toStringAsFixed(4)}',
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.access_time, color: Colors.deepPurple),
            title: Text(abrigo.horarioFuncionamento),
            subtitle: Text('Contato: ${abrigo.telefone} • ${abrigo.instagram}'),
          ),
          if (abrigo.precisaDoacao) ...[
            const Divider(height: 24),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.volunteer_activism,
                        color: Colors.orange.shade800,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Necessidades de Doação',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange.shade900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...abrigo.necessidadesDoacao.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: 16,
                            color: Colors.orange.shade800,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item,
                              style: const TextStyle(fontSize: 13.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.orange.shade100,
                        foregroundColor: Colors.orange.shade900,
                      ),
                      onPressed: () => _abrirAgendamento(
                        context,
                        tipoInicial: 'Doação',
                        acao: 'agendar uma doação',
                      ),
                      icon: const Icon(Icons.card_giftcard),
                      label: const Text('Agendar Entrega de Doação'),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const Divider(height: 24),
          const Text(
            'Animais para Adoção neste Abrigo',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Toque na foto para ampliar e ver mais detalhes',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 10),
          ...abrigo.animaisDisponiveis.map(
            (animal) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: InkWell(
                onTap: () => mostrarDialogoDetalhesPet(
                  context: context,
                  animal: animal,
                  abrigo: abrigo,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          PetFotoAvatar(animal: animal, size: 84),
                          Positioned(
                            right: 4,
                            bottom: 4,
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Icon(
                                Icons.zoom_in,
                                size: 13,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${animal.nome} (${animal.especie})',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                FilledButton.tonal(
                                  style: FilledButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () => _abrirAgendamento(
                                    context,
                                    animal: animal,
                                    tipoInicial: 'Adoção',
                                    acao: 'solicitar adoção',
                                  ),
                                  child: const Text('Adotar'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${animal.raca} • ${animal.idade} • ${animal.sexo}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.deepPurple.shade800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              animal.descricao,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Colors.grey.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => _abrirAgendamento(
              context,
              tipoInicial: 'Visita',
              acao: 'agendar uma visita',
            ),
            icon: const Icon(Icons.calendar_month),
            label: const Text('Agendar Visita ao Abrigo'),
          ),
        ],
      ),
    );
  }
}
