import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../controllers/abrigo_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../models/abrigo_model.dart';
import '../abrigo_detalhe_view.dart';
import '../auth_guard_dialog.dart';
import '../formulario_adocao_view.dart';

Future<void> abrirOuCopiarRotaExterna(
  BuildContext context,
  AbrigoController controller,
  AbrigoAdocao abrigo,
) async {
  final abriu = await controller.abrirRotaExternaGoogleMaps(abrigo);
  if (!context.mounted) return;
  if (!abriu) {
    final url = controller.gerarUrlRotaGoogleMaps(abrigo);
    await Clipboard.setData(ClipboardData(text: url));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Link da rota no Google Maps copiado!'),
      ),
    );
  }
}

class PetFotoAvatar extends StatelessWidget {
  final AnimalAdocao animal;
  final double? size;
  final double borderRadius;
  final double iconSize;

  const PetFotoAvatar({
    super.key,
    required this.animal,
    this.size,
    this.borderRadius = 12,
    this.iconSize = 32,
  });

  Widget _buildFallback() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: animal.corDestaque,
        borderRadius:
            borderRadius > 0 ? BorderRadius.circular(borderRadius) : null,
      ),
      child: Icon(Icons.pets, color: Colors.white, size: iconSize),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (animal.fotoAsset == null) {
      return _buildFallback();
    }

    final img = Image.asset(
      animal.fotoAsset!,
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _buildFallback(),
    );

    if (borderRadius <= 0) return img;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: img,
    );
  }
}

class PetSaudeBadge extends StatelessWidget {
  final String texto;
  final Color cor;

  const PetSaudeBadge({
    super.key,
    required this.texto,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, size: 13, color: cor),
          const SizedBox(width: 4),
          Text(
            texto,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: cor,
            ),
          ),
        ],
      ),
    );
  }
}

void mostrarDialogoDetalhesPet({
  required BuildContext context,
  required AnimalAdocao animal,
  required AbrigoAdocao abrigo,
  void Function(AbrigoAdocao abrigo)? onVerAbrigoNoMapa,
}) {
  final distKm =
      AbrigoController.instance.calcularDistanciaAteAbrigoKm(abrigo);

  showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: PetFotoAvatar(
                      animal: animal,
                      borderRadius: 0,
                      iconSize: 64,
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: CircleAvatar(
                      backgroundColor: Colors.black54,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${animal.nome} (${animal.especie})',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${animal.raca} • ${animal.idade} • ${animal.sexo} • Porte ${animal.porte}',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (animal.vacinado)
                          const PetSaudeBadge(
                            texto: 'Vacinado',
                            cor: Colors.deepPurple,
                          ),
                        if (animal.castrado)
                          const PetSaudeBadge(
                            texto: 'Castrado',
                            cor: Colors.indigo,
                          ),
                        if (animal.vermifugado)
                          const PetSaudeBadge(
                            texto: 'Vermifugado',
                            cor: Colors.green,
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      animal.descricao,
                      style: const TextStyle(fontSize: 13.5, height: 1.4),
                    ),
                    if (onVerAbrigoNoMapa != null) ...[
                      const SizedBox(height: 12),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          Navigator.pop(ctx);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AbrigoDetalheView(abrigo: abrigo),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.deepPurple.shade50,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                size: 18,
                                color: Color(0xFF5B21B6),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${abrigo.sigla} • ${abrigo.bairro} (${distKm.toStringAsFixed(1)} km)',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF3B0764),
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                size: 18,
                                color: Color(0xFF5B21B6),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        if (onVerAbrigoNoMapa != null) ...[
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(ctx);
                              onVerAbrigoNoMapa(abrigo);
                            },
                            icon: const Icon(Icons.map_outlined, size: 18),
                            label: const Text('Mapa'),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: SizedBox(
                            height: 46,
                            child: FilledButton.icon(
                              onPressed: () {
                                Navigator.pop(ctx);
                                if (!AuthController.instance.podeAgendar) {
                                  mostrarDialogoLoginNecessario(
                                    context,
                                    acao: 'solicitar adoção',
                                  );
                                  return;
                                }
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => FormularioAdocaoView(
                                      abrigo: abrigo,
                                      animalSelecionado: animal,
                                      tipoInicial: 'Adoção',
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.favorite, size: 18),
                              label: Text(
                                onVerAbrigoNoMapa != null
                                    ? 'Adotar ${animal.nome}'
                                    : 'Quero Adotar ${animal.nome}',
                              ),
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
      ),
    ),
  );
}
