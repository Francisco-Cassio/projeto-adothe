import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/abrigo_model.dart';

class TeresinaAbrigosRepository {
  TeresinaAbrigosRepository._();
  static final TeresinaAbrigosRepository instance =
      TeresinaAbrigosRepository._();

  final List<SolicitacaoAdocao> _solicitacoes = [];

  List<SolicitacaoAdocao> get solicitacoes => List.unmodifiable(_solicitacoes);

  void adicionarSolicitacao(SolicitacaoAdocao solicitacao) {
    _solicitacoes.removeWhere((s) => s.id == solicitacao.id);
    _solicitacoes.insert(0, solicitacao);
  }

  void removerSolicitacao(String id) {
    _solicitacoes.removeWhere((s) => s.id == id);
  }

  void substituirSolicitacoes(List<SolicitacaoAdocao> novas) {
    _solicitacoes
      ..clear()
      ..addAll(novas);
  }

  static const List<AbrigoAdocao> abrigosTeresina = [
    AbrigoAdocao(
      id: 'abrigo_apipa',
      nome: 'APIPA - Associação Piauiense de Proteção e Amor aos Animais',
      sigla: 'APIPA',
      zona: 'Zona Leste',
      bairro: 'Morros / Santa Isabel',
      endereco: 'Rua Trinta e Oito, Lot. Recanto dos Pássaros, Teresina - PI',
      telefone: '(86) 98846-3020',
      instagram: '@apipaoficial',
      horarioFuncionamento: 'Seg a Sáb • 08h30 às 17h00',
      descricao:
          'Uma das maiores e mais tradicionais ONGs de proteção animal do Piauí. '
          'Abriga mais de 300 cães e gatos resgatados de abandono e maus-tratos em Teresina, '
          'promovendo feiras de adoção responsável, castração e atendimento veterinário.',
      latitude: -5.0642,
      longitude: -42.7485,
      markerHue: BitmapDescriptor.hueGreen,
      necessidadesDoacao: [
        'Ração para cães e gatos adultos/filhotes',
        'Sachês úmidos e medicamentos veterinários',
        'Água sanitária, desinfetante e panos de limpeza',
      ],
      animaisDisponiveis: [
        AnimalAdocao(
          id: 'PET-01',
          nome: 'Poti',
          especie: 'Cachorro',
          raca: 'SRD (Vira-lata Caramelo)',
          idade: '1 ano e 4 meses',
          sexo: 'Macho',
          porte: 'Médio',
          descricao:
              'Resgatado próximo às margens do Rio Poti. Muito dócil, brincalhão, '
              'adora passear de coleira e convive super bem com crianças e outros cães.',
          vacinado: true,
          castrado: true,
          vermifugado: true,
          abrigoId: 'abrigo_apipa',
          corDestaque: Color(0xFFD97706),
          fotoAsset: 'assets/pets/poti.jpg',
        ),
        AnimalAdocao(
          id: 'PET-02',
          nome: 'Cajuína',
          especie: 'Gato',
          raca: 'SRD (Siamês Mestiça)',
          idade: '8 meses',
          sexo: 'Fêmea',
          porte: 'Pequeno',
          descricao:
              'Gatinha carinhosa, tranquila e acostumada com caixa de areia. '
              'Ideal para apartamentos telados em Teresina.',
          vacinado: true,
          castrado: true,
          vermifugado: true,
          abrigoId: 'abrigo_apipa',
          corDestaque: Color(0xFF0D9488),
          fotoAsset: 'assets/pets/cajuina.jpg',
        ),
        AnimalAdocao(
          id: 'PET-03',
          nome: 'Opala',
          especie: 'Cachorro',
          raca: 'SRD (Pelagem Preta)',
          idade: '2 anos',
          sexo: 'Fêmea',
          porte: 'Médio',
          descricao:
              'Protetora, atenta e muito companheira. Já está castrada, vacinada '
              'e pronta para ganhar uma família.',
          vacinado: true,
          castrado: true,
          vermifugado: true,
          abrigoId: 'abrigo_apipa',
          corDestaque: Color(0xFF4F46E5),
          fotoAsset: 'assets/pets/opala.jpg',
        ),
      ],
    ),
    AbrigoAdocao(
      id: 'abrigo_gepda',
      nome: 'GEPDA - Grupo de Estudo e Proteção dos Direitos dos Animais',
      sigla: 'GEPDA / Lar do Nando',
      zona: 'Zona Sul',
      bairro: 'São Pedro',
      endereco: 'Rua Magalhães Filho, 2140 - São Pedro, Teresina - PI',
      telefone: '(86) 99945-1180',
      instagram: '@gepda_pi',
      horarioFuncionamento: 'Ter a Dom • 09h00 às 16h30',
      descricao:
          'Atua no resgate de animais em situação de risco na Zona Sul e Centro de Teresina, '
          'educação ambiental e incentivo à adoção consciente com acompanhamento pós-adoção.',
      latitude: -5.1145,
      longitude: -42.8012,
      markerHue: BitmapDescriptor.hueOrange,
      necessidadesDoacao: [
        'Ração Golden / Special Dog para cães idosos',
        'Areia higiênica para gatos',
        'Coleiras, guias e comedouros de alumínio',
      ],
      animaisDisponiveis: [
        AnimalAdocao(
          id: 'PET-04',
          nome: 'Lampião',
          especie: 'Cachorro',
          raca: 'Podengo / SRD',
          idade: '3 anos',
          sexo: 'Macho',
          porte: 'Médio',
          descricao:
              'Cãozinho extremamente leal e sociável. Foi resgatado no bairro Piçarra '
              'e hoje está 100% saudável esperando um lar.',
          vacinado: true,
          castrado: true,
          vermifugado: true,
          abrigoId: 'abrigo_gepda',
          corDestaque: Color(0xFFEA580C),
          fotoAsset: 'assets/pets/lampiao.jpg',
        ),
        AnimalAdocao(
          id: 'PET-05',
          nome: 'Teresinha',
          especie: 'Gato',
          raca: 'SRD (Tricolor)',
          idade: '6 meses',
          sexo: 'Fêmea',
          porte: 'Pequeno',
          descricao:
              'Filhote tricolor super esperta, ronrona no colo e adora brincar com bolinhas.',
          vacinado: true,
          castrado: false,
          vermifugado: true,
          abrigoId: 'abrigo_gepda',
          corDestaque: Color(0xFFDB2777),
          fotoAsset: 'assets/pets/teresinha.jpg',
        ),
      ],
    ),
    AbrigoAdocao(
      id: 'abrigo_protetores_the',
      nome: 'Abrigo Protetores Independentes de Teresina',
      sigla: 'APITHE',
      zona: 'Zona Leste',
      bairro: 'Ininga / Fátima',
      endereco: 'Av. Universitária, 1450 - Ininga, Teresina - PI',
      telefone: '(86) 99421-7789',
      instagram: '@protetoresthe',
      horarioFuncionamento: 'Seg a Sáb • 09h00 às 18h00',
      descricao:
          'Rede colaborativa próxima ao campus da UFPI que acolhe cães e gatos comunitários '
          'e organiza feiras quinzenais de adoção na Av. Raul Lopes e Parque Potycabana.',
      latitude: -5.0615,
      longitude: -42.7892,
      markerHue: BitmapDescriptor.hueAzure,
      necessidadesDoacao: [
        'Tapetes higiênicos e jornais',
        'Ração para filhotes desmamados',
        'Voluntários para passeio nos finais de semana',
      ],
      animaisDisponiveis: [
        AnimalAdocao(
          id: 'PET-06',
          nome: 'Raul',
          especie: 'Cachorro',
          raca: 'Fila Mestiço',
          idade: '1 ano e 8 meses',
          sexo: 'Macho',
          porte: 'Grande',
          descricao:
              'Encontrado perto da Av. Raul Lopes. Apesar do porte grande, é um gigante '
              'gentil, ótimo para casas com quintal amplo.',
          vacinado: true,
          castrado: true,
          vermifugado: true,
          abrigoId: 'abrigo_protetores_the',
          corDestaque: Color(0xFF2563EB),
          fotoAsset: 'assets/pets/raul.jpg',
        ),
        AnimalAdocao(
          id: 'PET-07',
          nome: 'Mel',
          especie: 'Cachorro',
          raca: 'Poodle / SRD',
          idade: '4 anos',
          sexo: 'Fêmea',
          porte: 'Pequeno',
          descricao:
              'Cadelinha calma, silenciosa e muito afetuosa. Ideal para companhia em apartamento.',
          vacinado: true,
          castrado: true,
          vermifugado: true,
          abrigoId: 'abrigo_protetores_the',
          corDestaque: Color(0xFF9333EA),
          fotoAsset: 'assets/pets/mel.jpg',
        ),
      ],
    ),
    AbrigoAdocao(
      id: 'abrigo_geracao_zoonoses',
      nome: 'Gerência de Zoonoses de Teresina (GEZOON / FMS)',
      sigla: 'GEZOON',
      zona: 'Zona Norte',
      bairro: 'Parque Brasil / Mocambinho',
      endereco: 'Rua Minas Gerais, s/n - Matadouro / Zona Norte, Teresina - PI',
      telefone: '(86) 3215-9144',
      instagram: '@fmsteresina',
      horarioFuncionamento: 'Seg a Sex • 07h30 às 13h30',
      descricao:
          'Unidade pública da Fundação Municipal de Saúde de Teresina que realiza '
          'vacinação antirrábica, triagem e disponibiliza animais sadios resgatados para adoção cidadã.',
      latitude: -5.0490,
      longitude: -42.8165,
      markerHue: BitmapDescriptor.hueViolet,
      necessidadesDoacao: [],
      animaisDisponiveis: [
        AnimalAdocao(
          id: 'PET-08',
          nome: 'Bento',
          especie: 'Cachorro',
          raca: 'SRD',
          idade: '11 meses',
          sexo: 'Macho',
          porte: 'Médio',
          descricao:
              'Jovem, cheio de energia, vacinado contra raiva e vermifugado pela equipe da GEZOON.',
          vacinado: true,
          castrado: true,
          vermifugado: true,
          abrigoId: 'abrigo_geracao_zoonoses',
          corDestaque: Color(0xFF059669),
          fotoAsset: 'assets/pets/bento.jpg',
        ),
        AnimalAdocao(
          id: 'PET-09',
          nome: 'Luna',
          especie: 'Gato',
          raca: 'SRD (Frajola)',
          idade: '1 ano',
          sexo: 'Fêmea',
          porte: 'Pequeno',
          descricao:
              'Gata pelagem preta e branca (frajola), muito limpa, castrada e dócil.',
          vacinado: true,
          castrado: true,
          vermifugado: true,
          abrigoId: 'abrigo_geracao_zoonoses',
          corDestaque: Color(0xFF0284C7),
          fotoAsset: 'assets/pets/luna.jpg',
        ),
      ],
    ),
    AbrigoAdocao(
      id: 'abrigo_hv_ufpi',
      nome: 'Projeto Adote um Amigo - HVU / UFPI',
      sigla: 'HVU-UFPI',
      zona: 'Zona Leste',
      bairro: 'Socopo / Campus UFPI',
      endereco:
          'Campus Universitário Ministro Petrônio Portella, Socopo - Teresina, PI',
      telefone: '(86) 3215-5741',
      instagram: '@ufpioficial',
      horarioFuncionamento: 'Seg a Sex • 08h00 às 17h00',
      descricao:
          'Iniciativa de extensão universitária e voluntariado próxima ao Hospital Veterinário '
          'Universitário (HVU/UFPI) que apoia a reabilitação, castração e adoção de cães e gatos.',
      latitude: -5.0518,
      longitude: -42.7832,
      markerHue: BitmapDescriptor.hueCyan,
      necessidadesDoacao: [
        'Ração medicamentosa e hipercalórica',
        'Gaze, soro fisiológico e ataduras',
        'Lares temporários para pós-operatório',
      ],
      animaisDisponiveis: [
        AnimalAdocao(
          id: 'PET-10',
          nome: 'Mandacaru',
          especie: 'Gato',
          raca: 'SRD (Amarelo Tigrado)',
          idade: '1 ano e 2 meses',
          sexo: 'Macho',
          porte: 'Médio',
          descricao:
              'Gato amarelo super sociável que adora receber carinho de estudantes no campus.',
          vacinado: true,
          castrado: true,
          vermifugado: true,
          abrigoId: 'abrigo_hv_ufpi',
          corDestaque: Color(0xFFD97706),
          fotoAsset: 'assets/pets/mandacaru.jpg',
        ),
      ],
    ),
    AbrigoAdocao(
      id: 'abrigo_patinhas_dirceu',
      nome: 'Casa Patinhas do Dirceu - Resgate e Adoção',
      sigla: 'Patinhas Dirceu',
      zona: 'Zona Sudeste',
      bairro: 'Itararé / Dirceu Arcoverde',
      endereco: 'Av. Principal do Dirceu I, Quadra 42 - Itararé, Teresina - PI',
      telefone: '(86) 99518-4410',
      instagram: '@patinhasdodirceu',
      horarioFuncionamento: 'Seg a Sáb • 08h00 às 17h30',
      descricao:
          'Abrigo comunitário referência no Grande Dirceu (Zona Sudeste de Teresina). '
          'Focado no acolhimento de ninhadas abandonadas e feiras de adoção na Praça Cultural do Dirceu.',
      latitude: -5.1068,
      longitude: -42.7540,
      markerHue: BitmapDescriptor.hueRose,
      necessidadesDoacao: [
        'Ração para filhotes (cães e gatos)',
        'Vermífugos e antipulgas',
        'Caminhas e toalhas usadas em bom estado',
      ],
      animaisDisponiveis: [
        AnimalAdocao(
          id: 'PET-11',
          nome: 'Thor',
          especie: 'Cachorro',
          raca: 'Pastor Mestiço',
          idade: '2 anos e 6 meses',
          sexo: 'Macho',
          porte: 'Grande',
          descricao:
              'Excelente cão companheiro, obediente, adora correr e brincar com bola.',
          vacinado: true,
          castrado: true,
          vermifugado: true,
          abrigoId: 'abrigo_patinhas_dirceu',
          corDestaque: Color(0xFFB91C1C),
          fotoAsset: 'assets/pets/thor.jpg',
        ),
        AnimalAdocao(
          id: 'PET-12',
          nome: 'Nina',
          especie: 'Cachorro',
          raca: 'SRD',
          idade: '5 meses',
          sexo: 'Fêmea',
          porte: 'Pequeno',
          descricao:
              'Filhotinha resgatada no Dirceu I, muito alegre, vacinada e pronta para adoção responsável.',
          vacinado: true,
          castrado: false,
          vermifugado: true,
          abrigoId: 'abrigo_patinhas_dirceu',
          corDestaque: Color(0xFFEC4899),
          fotoAsset: 'assets/pets/nina.jpg',
        ),
      ],
    ),
  ];

  List<AnimalAdocao> listarTodosAnimais() {
    return abrigosTeresina
        .expand((abrigo) => abrigo.animaisDisponiveis)
        .toList();
  }

  AbrigoAdocao obterAbrigoPorId(String id) {
    return abrigosTeresina.firstWhere(
      (a) => a.id == id,
      orElse: () => abrigosTeresina.first,
    );
  }
}
