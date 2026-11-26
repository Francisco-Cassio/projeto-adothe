import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../controllers/abrigo_controller.dart';
import '../controllers/auth_controller.dart';
import '../models/abrigo_model.dart';
import '../services/google_maps_service.dart';
import 'abrigo_detalhe_view.dart';
import 'agendamentos_view.dart';
import 'animais_adocao_view.dart';
import 'auth_guard_dialog.dart';
import 'formulario_adocao_view.dart';
import 'widgets/adocao_widgets.dart';

class HomeMapaView extends StatefulWidget {
  const HomeMapaView({super.key});

  @override
  State<HomeMapaView> createState() => _HomeMapaViewState();
}

class _HomeMapaViewState extends State<HomeMapaView> {
  int _abaAtual = 0;
  GoogleMapController? _mapController;
  final AbrigoController _controller = AbrigoController.instance;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerChanged);
    _controller.inicializarFirestore();
    _controller.atualizarLocalizacaoGps();
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _confirmarLogout() async {
    final email = AuthController.instance.emailUsuario;
    final sair = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sair da conta'),
        content: Text('Conectado como $email.\nDeseja encerrar a sessão?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );

    if (sair == true) {
      await AuthController.instance.sair();
      _controller.resetarEstadoSessao();
      if (!mounted) return;
      Navigator.of(context)
          .pushNamedAndRemoveUntil('/login', (route) => false);
    }
  }

  void _tracarRotaEFocar(AbrigoAdocao abrigo) {
    setState(() => _abaAtual = 0);
    _controller.tracarRotaParaAbrigo(abrigo);
    final camera = _controller.obterCameraParaRota(abrigo);
    _mapController?.animateCamera(CameraUpdate.newCameraPosition(camera));
  }

  Future<void> _abrirBuscaEndereco() async {
    final buscaCtrl = TextEditingController();
    List<EnderecoEncontrado> sugestoes =
        await _controller.buscarEnderecosNoMapa('');
    bool buscando = false;

    if (!mounted) return;
    final escolhido = await showModalBottomSheet<EnderecoEncontrado>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.65,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Buscar endereço ou abrigo em Teresina',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: buscaCtrl,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Ex: Av. Frei Serafim, Ininga, Dirceu, APIPA...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: buscando
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : null,
                  ),
                  onChanged: (valor) async {
                    setModalState(() => buscando = true);
                    final novos =
                        await _controller.buscarEnderecosNoMapa(valor);
                    if (ctx.mounted) {
                      setModalState(() {
                        sugestoes = novos;
                        buscando = false;
                      });
                    }
                  },
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: sugestoes.isEmpty
                      ? Center(
                          child: Text(
                            'Nenhum endereço encontrado.',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        )
                      : ListView.separated(
                          itemCount: sugestoes.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (ctx, index) {
                            final item = sugestoes[index];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(
                                item.abrigo != null
                                    ? Icons.pets
                                    : Icons.place_outlined,
                                color: const Color(0xFF5B21B6),
                              ),
                              title: Text(
                                item.titulo,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13.5,
                                ),
                              ),
                              subtitle: Text(
                                item.subtitulo,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                              onTap: () => Navigator.pop(ctx, item),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    buscaCtrl.dispose();
    if (escolhido != null) {
      if (escolhido.abrigo != null) {
        _controller.limparFiltros();
        _controller.selecionarAbrigo(escolhido.abrigo);
      }
      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(escolhido.coordenadas, 14.5),
      );
    }
  }

  Future<void> _abrirFiltros() async {
    bool apenasDoacaoTemp = _controller.apenasComDoacao;

    final resultado = await showModalBottomSheet<(String, bool)>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.85,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 10),
                    child: Row(
                      children: [
                        Icon(Icons.filter_list, color: Color(0xFF5B21B6)),
                        SizedBox(width: 8),
                        Text(
                          'Filtrar abrigos',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SwitchListTile(
                    secondary: Icon(
                      Icons.volunteer_activism,
                      color: Colors.orange.shade800,
                    ),
                    title: const Text(
                      'Com necessidade de doação',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    subtitle: Text(
                      '${_controller.totalAbrigosComDoacao} abrigos precisam de ração/itens',
                      style: const TextStyle(fontSize: 12),
                    ),
                    value: apenasDoacaoTemp,
                    onChanged: (v) => setModalState(() => apenasDoacaoTemp = v),
                  ),
                  const Divider(height: 1),
                  ...AbrigoController.regioesDisponiveis.map((regiao) {
                    final selecionada =
                        _controller.regiaoSelecionada == regiao;
                    final quantidade = _controller.contarAbrigosNaRegiao(
                      regiao,
                      apenasDoacao: apenasDoacaoTemp,
                    );
                    return ListTile(
                      leading: Icon(
                        regiao == AbrigoController.todasRegioes
                            ? Icons.public
                            : Icons.location_on_outlined,
                        color: selecionada
                            ? const Color(0xFF5B21B6)
                            : Colors.grey.shade600,
                      ),
                      title: Text(
                        regiao,
                        style: TextStyle(
                          fontWeight:
                              selecionada ? FontWeight.bold : FontWeight.normal,
                          color: selecionada
                              ? const Color(0xFF5B21B6)
                              : const Color(0xFF1F2937),
                        ),
                      ),
                      subtitle: Text(
                        quantidade == 1
                            ? '1 abrigo disponível'
                            : '$quantidade abrigos disponíveis',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: selecionada
                          ? const Icon(
                              Icons.check_circle,
                              color: Color(0xFF5B21B6),
                            )
                          : null,
                      onTap: () =>
                          Navigator.pop(ctx, (regiao, apenasDoacaoTemp)),
                    );
                  }),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (resultado != null) {
      _controller.definirApenasComDoacao(resultado.$2);
      _controller.selecionarRegiao(resultado.$1);
      final camera = _controller.obterCameraParaRegiao(resultado.$1);
      _mapController?.animateCamera(CameraUpdate.newCameraPosition(camera));
    }
  }

  void _abrirDetalheAbrigo(AbrigoAdocao abrigo) {
    Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AbrigoDetalheView(abrigo: abrigo),
      ),
    ).then((tracarRota) {
      if (tracarRota == true) {
        final camera = _controller.obterCameraParaRota(abrigo);
        _mapController?.animateCamera(
          CameraUpdate.newCameraPosition(camera),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final estaLogado = AuthController.instance.estaLogado;
    final totalAgendamentos =
        estaLogado ? _controller.solicitacoes.length : 0;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF5B21B6),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/icon/icon.png',
                width: 30,
                height: 30,
                cacheWidth: 60,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.pets, size: 22),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _abaAtual == 0
                    ? 'AdoTHE'
                    : _abaAtual == 1
                        ? 'Animais para Adotar'
                        : 'Meus Agendamentos',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        actions: [
          if (_abaAtual == 0) ...[
            IconButton(
              tooltip: 'Buscar endereço',
              icon: const Icon(Icons.search),
              onPressed: _abrirBuscaEndereco,
            ),
            IconButton(
              tooltip: 'Filtrar abrigos',
              icon: const Icon(Icons.tune),
              onPressed: _abrirFiltros,
            ),
          ] else if (_abaAtual == 2 && estaLogado)
            IconButton(
              tooltip: 'Atualizar agendamentos',
              icon: const Icon(Icons.sync),
              onPressed: _controller.sincronizarComFirestore,
            ),
          if (estaLogado)
            IconButton(
              tooltip: 'Sair',
              icon: const Icon(Icons.logout),
              onPressed: _confirmarLogout,
            )
          else
            TextButton.icon(
              onPressed: () async {
                await AuthController.instance.sair();
                _controller.resetarEstadoSessao();
                if (!context.mounted) return;
                Navigator.of(context)
                    .pushNamedAndRemoveUntil('/login', (route) => false);
              },
              icon: const Icon(Icons.login, color: Colors.white, size: 18),
              label: const Text(
                'Entrar',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: IndexedStack(
        index: _abaAtual,
        children: [
          _buildTelaMapa(),
          AnimaisAdocaoView(onVerAbrigoNoMapa: _tracarRotaEFocar),
          AgendamentosView(onVerRotaNoMapa: _tracarRotaEFocar),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        height: 64,
        selectedIndex: _abaAtual,
        onDestinationSelected: (index) => setState(() => _abaAtual = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Mapa',
          ),
          const NavigationDestination(
            icon: Icon(Icons.pets_outlined),
            selectedIcon: Icon(Icons.pets),
            label: 'Adotar',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: totalAgendamentos > 0,
              label: Text('$totalAgendamentos'),
              child: const Icon(Icons.calendar_month_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: totalAgendamentos > 0,
              label: Text('$totalAgendamentos'),
              child: const Icon(Icons.calendar_month),
            ),
            label: 'Agendamentos',
          ),
        ],
      ),
    );
  }

  Widget _buildTelaMapa() {
    final abrigos = _controller.abrigosFiltrados;
    final markers = abrigos.map((abrigo) {
      return Marker(
        markerId: MarkerId(abrigo.id),
        position: abrigo.coordenadas,
        icon: BitmapDescriptor.defaultMarkerWithHue(abrigo.markerHue),
        infoWindow: InfoWindow(
          title: abrigo.sigla,
          snippet: abrigo.precisaDoacao
              ? '${abrigo.bairro} • Precisa de doações'
              : '${abrigo.bairro} • ${abrigo.animaisDisponiveis.length} pets',
          onTap: () => _abrirDetalheAbrigo(abrigo),
        ),
        onTap: () => _controller.selecionarAbrigo(abrigo),
      );
    }).toSet();

    final abrigoDestaque = _controller.abrigoSelecionado;
    final rotaAtiva = _controller.abrigoComRotaAtiva;
    final filtroAtivo =
        _controller.regiaoSelecionada != AbrigoController.todasRegioes ||
            _controller.apenasComDoacao;

    final textoFiltro = _controller.apenasComDoacao
        ? '${_controller.regiaoSelecionada} • Doações (${abrigos.length})'
        : '${_controller.regiaoSelecionada} (${abrigos.length})';

    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: const CameraPosition(
            target: LatLng(-5.0800, -42.7850),
            zoom: 12.0,
          ),
          mapType: MapType.normal,
          myLocationEnabled: true,
          userLocation: _controller.localizacaoUsuario,
          markers: markers,
          polylines: _controller.polylinesRotaAtiva,
          onMapCreated: (controller) => _mapController = controller,
          onTap: (_) => _controller.selecionarAbrigo(null),
        ),
        Positioned(
          top: 10,
          left: 12,
          right: 12,
          child: Column(
            children: [
              Material(
                elevation: 2,
                borderRadius: BorderRadius.circular(24),
                color: Colors.white.withValues(alpha: 0.95),
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: _abrirFiltros,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _controller.apenasComDoacao
                              ? Icons.volunteer_activism
                              : Icons.filter_alt_outlined,
                          size: 18,
                          color: _controller.apenasComDoacao
                              ? Colors.orange.shade800
                              : const Color(0xFF5B21B6),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            textoFiltro,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                        ),
                        if (filtroAtivo)
                          GestureDetector(
                            onTap: () {
                              _controller.limparFiltros();
                              final camera = _controller.obterCameraParaRegiao(
                                AbrigoController.todasRegioes,
                              );
                              _mapController?.animateCamera(
                                CameraUpdate.newCameraPosition(camera),
                              );
                            },
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4),
                              child: Icon(
                                Icons.close,
                                size: 18,
                                color: Colors.black54,
                              ),
                            ),
                          )
                        else
                          const Icon(
                            Icons.keyboard_arrow_down,
                            size: 20,
                            color: Color(0xFF5B21B6),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (rotaAtiva != null) ...[
                const SizedBox(height: 8),
                Material(
                  elevation: 3,
                  borderRadius: BorderRadius.circular(14),
                  color: const Color(0xFF1A73E8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.directions,
                          color: Colors.white,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Rota até ${rotaAtiva.sigla} • '
                            '${_controller.calcularDistanciaAteAbrigoKm(rotaAtiva).toStringAsFixed(1)} km '
                            '(~${_controller.estimarTempoMinutosAteAbrigo(rotaAtiva)} min)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () => abrirOuCopiarRotaExterna(
                            context,
                            _controller,
                            rotaAtiva,
                          ),
                          child: const Text(
                            'Abrir Maps',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline,
                              decorationColor: Colors.white,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => _controller.tracarRotaParaAbrigo(null),
                          child: const Padding(
                            padding: EdgeInsets.only(left: 4),
                            child: Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        Positioned(
          right: 12,
          bottom: abrigoDestaque != null ? 210 : 20,
          child: Column(
            children: [
              FloatingActionButton.small(
                heroTag: 'zoom_in',
                backgroundColor: Colors.white.withValues(alpha: 0.95),
                elevation: 2,
                onPressed: () =>
                    _mapController?.animateCamera(CameraUpdate.zoomIn()),
                child: const Icon(Icons.add, color: Color(0xFF374151)),
              ),
              const SizedBox(height: 6),
              FloatingActionButton.small(
                heroTag: 'zoom_out',
                backgroundColor: Colors.white.withValues(alpha: 0.95),
                elevation: 2,
                onPressed: () =>
                    _mapController?.animateCamera(CameraUpdate.zoomOut()),
                child: const Icon(Icons.remove, color: Color(0xFF374151)),
              ),
            ],
          ),
        ),
        if (abrigoDestaque != null)
          Positioned(
            left: 12,
            right: 12,
            bottom: 18,
            child: Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: Color(0xFF5B21B6),
                          child: Icon(Icons.pets, color: Colors.white),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                abrigoDestaque.nome,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '${abrigoDestaque.bairro} (${abrigoDestaque.zona}) • '
                                '${_controller.calcularDistanciaAteAbrigoKm(abrigoDestaque).toStringAsFixed(1)} km',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Fechar',
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () => _controller.selecionarAbrigo(null),
                        ),
                      ],
                    ),
                    if (abrigoDestaque.precisaDoacao) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.orange.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.volunteer_activism,
                              size: 15,
                              color: Colors.orange.shade800,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Precisa de doação: ${abrigoDestaque.necessidadesDoacao.first}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.orange.shade900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      alignment: WrapAlignment.end,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _tracarRotaEFocar(abrigoDestaque),
                          icon: const Icon(Icons.alt_route, size: 16),
                          label: const Text('Traçar Rota'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => abrirOuCopiarRotaExterna(
                            context,
                            _controller,
                            abrigoDestaque,
                          ),
                          icon: const Icon(Icons.directions, size: 16),
                          label: const Text('Google Maps'),
                        ),
                        TextButton.icon(
                          onPressed: () => _abrirDetalheAbrigo(abrigoDestaque),
                          icon: const Icon(Icons.pets, size: 16),
                          label: Text(
                            'Ver Animais (${abrigoDestaque.animaisDisponiveis.length})',
                          ),
                        ),
                        FilledButton.icon(
                          onPressed: () {
                            if (!AuthController.instance.podeAgendar) {
                              mostrarDialogoLoginNecessario(
                                context,
                                acao: 'agendar visitas, doações ou adoções',
                              );
                              return;
                            }
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => FormularioAdocaoView(
                                  abrigo: abrigoDestaque,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.calendar_month, size: 16),
                          label: const Text('Agendar'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
