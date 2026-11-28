import 'package:flutter/material.dart';
import '../controllers/abrigo_controller.dart';
import '../models/abrigo_model.dart';
import 'widgets/adocao_widgets.dart';

class AnimaisAdocaoView extends StatefulWidget {
  final void Function(AbrigoAdocao abrigo) onVerAbrigoNoMapa;

  const AnimaisAdocaoView({
    super.key,
    required this.onVerAbrigoNoMapa,
  });

  @override
  State<AnimaisAdocaoView> createState() => _AnimaisAdocaoViewState();
}

class _AnimaisAdocaoViewState extends State<AnimaisAdocaoView> {
  final TextEditingController _buscaCtrl = TextEditingController();
  String _termoBusca = '';
  String _porteSelecionado = 'Todos';

  static const List<String> _portes = [
    'Todos',
    'Pequeno',
    'Médio',
    'Grande',
  ];

  @override
  void dispose() {
    _buscaCtrl.dispose();
    super.dispose();
  }

  List<AnimalAdocao> _filtrarAnimais(
    List<AnimalAdocao> todos,
    AbrigoController controller,
  ) {
    final termo = _termoBusca.trim().toLowerCase();
    return todos.where((animal) {
      final batePorte =
          _porteSelecionado == 'Todos' || animal.porte == _porteSelecionado;
      if (!batePorte) return false;
      if (termo.isEmpty) return true;

      final abrigo = controller.obterAbrigoPorId(animal.abrigoId);
      final texto = [
        animal.nome,
        animal.especie,
        animal.raca,
        animal.porte,
        animal.sexo,
        abrigo.sigla,
        abrigo.bairro,
        abrigo.zona,
      ].join(' ').toLowerCase();

      return texto.contains(termo);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AbrigoController.instance;
    final animais = _filtrarAnimais(controller.todosAnimais, controller);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: TextField(
            controller: _buscaCtrl,
            decoration: InputDecoration(
              hintText: 'Buscar por nome, espécie, porte ou abrigo...',
              prefixIcon: const Icon(Icons.search, size: 20),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              suffixIcon: _termoBusca.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _buscaCtrl.clear();
                        setState(() => _termoBusca = '');
                      },
                    )
                  : null,
            ),
            onChanged: (valor) => setState(() => _termoBusca = valor),
          ),
        ),
        SizedBox(
          height: 38,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            scrollDirection: Axis.horizontal,
            itemCount: _portes.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final porte = _portes[index];
              final selecionado = _porteSelecionado == porte;
              return ChoiceChip(
                label: Text(
                  porte == 'Todos' ? 'Todos os portes' : 'Porte $porte',
                  style: const TextStyle(fontSize: 12),
                ),
                selected: selecionado,
                visualDensity: VisualDensity.compact,
                onSelected: (_) => setState(() => _porteSelecionado = porte),
              );
            },
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: animais.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 52,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Nenhum animal encontrado para esse filtro.',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.76,
                  ),
                  itemCount: animais.length,
                  itemBuilder: (context, index) {
                    final animal = animais[index];
                    final abrigo = controller.obterAbrigoPorId(animal.abrigoId);

                    return Card(
                      clipBehavior: Clip.antiAlias,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: InkWell(
                        onTap: () => mostrarDialogoDetalhesPet(
                          context: context,
                          animal: animal,
                          abrigo: abrigo,
                          onVerAbrigoNoMapa: widget.onVerAbrigoNoMapa,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  PetFotoAvatar(
                                    animal: animal,
                                    borderRadius: 0,
                                    iconSize: 40,
                                  ),
                                  Positioned(
                                    top: 8,
                                    left: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black54,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        animal.especie,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(9),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    animal.nome,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${animal.idade} • ${animal.sexo}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on,
                                        size: 12,
                                        color: Color(0xFF00796B),
                                      ),
                                      const SizedBox(width: 3),
                                      Expanded(
                                        child: Text(
                                          abrigo.sigla,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF00796B),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
