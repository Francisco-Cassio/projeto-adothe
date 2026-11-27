import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../data/teresina_abrigos_data.dart';
import '../models/abrigo_model.dart';
import '../services/firestore_service.dart';
import '../services/google_maps_service.dart';
import 'auth_controller.dart';

class AbrigoController extends ChangeNotifier {
  AbrigoController._();
  static final AbrigoController instance = AbrigoController._();

  static const String todasRegioes = 'Todas as regiões';

  static const List<String> regioesDisponiveis = [
    todasRegioes,
    'Zona Leste',
    'Zona Sul',
    'Zona Norte',
    'Zona Sudeste',
  ];

  final GoogleMapsService _mapsService = GoogleMapsService.instance;
  final FirestoreService _firestoreService = FirestoreService.instance;
  final TeresinaAbrigosRepository _repository =
      TeresinaAbrigosRepository.instance;

  String _regiaoSelecionada = todasRegioes;
  bool _apenasComDoacao = false;
  AbrigoAdocao? _abrigoSelecionado;
  AbrigoAdocao? _abrigoComRotaAtiva;

  bool _carregandoFirestore = false;
  bool _firestoreConectado = false;
  bool _inicializado = false;

  String get regiaoSelecionada => _regiaoSelecionada;
  bool get apenasComDoacao => _apenasComDoacao;
  AbrigoAdocao? get abrigoSelecionado => _abrigoSelecionado;
  AbrigoAdocao? get abrigoComRotaAtiva => _abrigoComRotaAtiva;
  bool get carregandoFirestore => _carregandoFirestore;
  bool get firestoreConectado => _firestoreConectado;

  LatLng get localizacaoUsuario => _mapsService.localizacaoUsuario;
  List<AbrigoAdocao> get todosAbrigos =>
      TeresinaAbrigosRepository.abrigosTeresina;

  Future<void> inicializarFirestore() async {
    if (!AuthController.instance.estaLogado) return;
    if (_inicializado) return;
    _inicializado = true;
    await sincronizarComFirestore(sincronizarAbrigos: true);
  }

  void resetarEstadoSessao() {
    _inicializado = false;
    _abrigoSelecionado = null;
    _abrigoComRotaAtiva = null;
    _firestoreConectado = false;
    _repository.substituirSolicitacoes([]);
    notifyListeners();
  }

  Future<void> sincronizarComFirestore({bool sincronizarAbrigos = false}) async {
    _carregandoFirestore = true;
    notifyListeners();

    try {
      if (sincronizarAbrigos) {
        await _firestoreService.sincronizarAbrigosSeVazio(todosAbrigos);
      }
      final auth = AuthController.instance;
      final remotos = await _firestoreService.listarAgendamentos(
        userId: auth.uidUsuario,
        email: auth.emailUsuario,
      );
      _repository.substituirSolicitacoes(remotos);
      _firestoreConectado = true;
    } catch (_) {
      _firestoreConectado = false;
    } finally {
      _carregandoFirestore = false;
      notifyListeners();
    }
  }

  List<AbrigoAdocao> _filtrarAbrigos({String? regiao, bool? apenasDoacao}) {
    final regiaoAlvo = regiao ?? _regiaoSelecionada;
    final filtrarDoacao = apenasDoacao ?? _apenasComDoacao;
    return todosAbrigos.where((a) {
      final bateRegiao = regiaoAlvo == todasRegioes || a.zona == regiaoAlvo;
      final bateDoacao = !filtrarDoacao || a.precisaDoacao;
      return bateRegiao && bateDoacao;
    }).toList();
  }

  List<AbrigoAdocao> get abrigosFiltrados => _filtrarAbrigos();

  int contarAbrigosNaRegiao(String regiao, {bool? apenasDoacao}) {
    return _filtrarAbrigos(regiao: regiao, apenasDoacao: apenasDoacao).length;
  }

  int get totalAbrigosComDoacao =>
      todosAbrigos.where((a) => a.precisaDoacao).length;

  CameraPosition obterCameraParaRegiao(String regiao) {
    final lista = _filtrarAbrigos(regiao: regiao);

    if (regiao == todasRegioes || lista.isEmpty) {
      return const CameraPosition(
        target: LatLng(-5.0800, -42.7850),
        zoom: 12.0,
      );
    }

    double somaLat = 0;
    double somaLng = 0;
    for (final abrigo in lista) {
      somaLat += abrigo.latitude;
      somaLng += abrigo.longitude;
    }
    return CameraPosition(
      target: LatLng(somaLat / lista.length, somaLng / lista.length),
      zoom: lista.length == 1 ? 14.0 : 13.0,
    );
  }

  Future<void> atualizarLocalizacaoGps() async {
    final atualizou = await _mapsService.carregarLocalizacaoReal();
    if (atualizou) {
      notifyListeners();
    }
  }

  CameraPosition obterCameraParaRota(AbrigoAdocao abrigo) {
    final origem = _mapsService.localizacaoUsuario;
    final destino = abrigo.coordenadas;
    final centroLat = (origem.latitude + destino.latitude) / 2;
    final centroLng = (origem.longitude + destino.longitude) / 2;
    final distKm = calcularDistanciaAteAbrigoKm(abrigo);
    final zoom = distKm < 3.0
        ? 12.3
        : distKm < 6.0
            ? 12.0
            : 11.7;
    return CameraPosition(
      target: LatLng(centroLat, centroLng),
      zoom: zoom,
    );
  }

  Set<Polyline> get polylinesRotaAtiva {
    final destino = _abrigoComRotaAtiva;
    if (destino == null) return const <Polyline>{};
    return {
      Polyline(
        polylineId: PolylineId('rota_${destino.id}'),
        points: _mapsService.gerarPontosRota(
          _mapsService.localizacaoUsuario,
          destino.coordenadas,
        ),
        color: const Color(0xFF1A73E8),
        width: 5,
      ),
    };
  }

  List<AnimalAdocao> get todosAnimais => _repository.listarTodosAnimais();
  List<SolicitacaoAdocao> get solicitacoes => _repository.solicitacoes;

  AbrigoAdocao obterAbrigoPorId(String id) {
    return _repository.obterAbrigoPorId(id);
  }

  double calcularDistanciaAteAbrigoKm(AbrigoAdocao abrigo) {
    return _mapsService.calcularDistanciaKm(
      _mapsService.localizacaoUsuario,
      abrigo.coordenadas,
    );
  }

  int estimarTempoMinutosAteAbrigo(AbrigoAdocao abrigo) {
    final dist = calcularDistanciaAteAbrigoKm(abrigo);
    return _mapsService.estimarTempoMinutos(dist);
  }

  String gerarUrlRotaGoogleMaps(AbrigoAdocao abrigo) {
    return _mapsService.gerarUrlRotaGoogleMaps(abrigo.coordenadas);
  }

  Future<bool> abrirRotaExternaGoogleMaps(AbrigoAdocao abrigo) {
    return _mapsService.abrirRotaNoGoogleMaps(abrigo.coordenadas);
  }

  Future<List<EnderecoEncontrado>> buscarEnderecosNoMapa(String consulta) {
    return _mapsService.buscarEnderecos(consulta, todosAbrigos);
  }

  void selecionarRegiao(String regiao) {
    _regiaoSelecionada = regiao;
    _abrigoSelecionado = null;
    notifyListeners();
  }

  void definirApenasComDoacao(bool valor) {
    _apenasComDoacao = valor;
    _abrigoSelecionado = null;
    notifyListeners();
  }

  void limparFiltros() {
    _regiaoSelecionada = todasRegioes;
    _apenasComDoacao = false;
    _abrigoSelecionado = null;
    notifyListeners();
  }

  void selecionarAbrigo(AbrigoAdocao? abrigo) {
    _abrigoSelecionado = abrigo;
    notifyListeners();
  }

  void tracarRotaParaAbrigo(AbrigoAdocao? abrigo) {
    _abrigoComRotaAtiva = abrigo;
    if (abrigo != null) {
      _abrigoSelecionado = abrigo;
    }
    notifyListeners();
  }

  Future<void> removerSolicitacao(String id) async {
    _repository.removerSolicitacao(id);
    notifyListeners();

    try {
      await _firestoreService.excluirAgendamento(id);
      _firestoreConectado = true;
    } catch (_) {
      _firestoreConectado = false;
    }
    notifyListeners();
  }

  Future<void> registrarSolicitacaoAdocao({
    required String nomeAdotante,
    required String telefone,
    required String bairroMoradia,
    required AbrigoAdocao abrigo,
    required String dataVisita,
    String tipoAgendamento = 'Adoção',
    String observacoes = '',
    AnimalAdocao? animal,
  }) async {
    final codigoUnico =
        DateTime.now().microsecondsSinceEpoch.toRadixString(36).toUpperCase();
    final sufixo = codigoUnico.substring(codigoUnico.length - 6);
    final auth = AuthController.instance;
    final bairroLimpo = bairroMoradia.trim();
    final bairroFormatado = bairroLimpo.toLowerCase().contains('teresina')
        ? bairroLimpo
        : '$bairroLimpo, Teresina - PI';

    final nova = SolicitacaoAdocao(
      id: 'SOL-$sufixo',
      userId: auth.uidUsuario,
      abrigoId: abrigo.id,
      tipoAgendamento: tipoAgendamento,
      nomeAdotante: nomeAdotante.trim(),
      telefone: telefone.trim(),
      email: auth.emailUsuario,
      bairroMoradia: bairroFormatado,
      abrigoNome: abrigo.nome,
      animalNome: animal?.nome,
      dataVisita: dataVisita.trim(),
      observacoes: observacoes.trim(),
      criadoEm: DateTime.now(),
    );

    _repository.adicionarSolicitacao(nova);
    notifyListeners();

    try {
      await _firestoreService.salvarAgendamento(nova);
      _firestoreConectado = true;
    } catch (_) {
      _firestoreConectado = false;
    }
    notifyListeners();
  }
}
