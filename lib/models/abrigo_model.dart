import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class AnimalAdocao {
  final String id;
  final String nome;
  final String especie;
  final String raca;
  final String idade;
  final String sexo;
  final String porte;
  final String descricao;
  final bool vacinado;
  final bool castrado;
  final bool vermifugado;
  final String abrigoId;
  final Color corDestaque;
  final String? fotoAsset;

  const AnimalAdocao({
    required this.id,
    required this.nome,
    required this.especie,
    required this.raca,
    required this.idade,
    required this.sexo,
    required this.porte,
    required this.descricao,
    required this.vacinado,
    required this.castrado,
    required this.vermifugado,
    required this.abrigoId,
    required this.corDestaque,
    this.fotoAsset,
  });
}

class AbrigoAdocao {
  final String id;
  final String nome;
  final String sigla;
  final String zona;
  final String bairro;
  final String endereco;
  final String telefone;
  final String instagram;
  final String horarioFuncionamento;
  final String descricao;
  final double latitude;
  final double longitude;
  final double markerHue;
  final List<String> necessidadesDoacao;
  final List<AnimalAdocao> animaisDisponiveis;

  const AbrigoAdocao({
    required this.id,
    required this.nome,
    required this.sigla,
    required this.zona,
    required this.bairro,
    required this.endereco,
    required this.telefone,
    required this.instagram,
    required this.horarioFuncionamento,
    required this.descricao,
    required this.latitude,
    required this.longitude,
    required this.markerHue,
    required this.necessidadesDoacao,
    required this.animaisDisponiveis,
  });

  LatLng get coordenadas => LatLng(latitude, longitude);
  bool get precisaDoacao => necessidadesDoacao.isNotEmpty;

  Map<String, dynamic> toFirestoreMap() {
    return {
      'id': id,
      'nome': nome,
      'sigla': sigla,
      'zona': zona,
      'bairro': bairro,
      'endereco': endereco,
      'telefone': telefone,
      'instagram': instagram,
      'horarioFuncionamento': horarioFuncionamento,
      'descricao': descricao,
      'latitude': latitude,
      'longitude': longitude,
      'precisaDoacao': precisaDoacao,
      'necessidadesDoacao': necessidadesDoacao,
    };
  }
}

class SolicitacaoAdocao {
  final String id;
  final String userId;
  final String abrigoId;
  final String tipoAgendamento;
  final String nomeAdotante;
  final String telefone;
  final String email;
  final String bairroMoradia;
  final String abrigoNome;
  final String? animalNome;
  final String dataVisita;
  final String observacoes;
  final DateTime criadoEm;

  const SolicitacaoAdocao({
    required this.id,
    this.userId = '',
    required this.abrigoId,
    required this.tipoAgendamento,
    required this.nomeAdotante,
    required this.telefone,
    required this.email,
    required this.bairroMoradia,
    required this.abrigoNome,
    this.animalNome,
    required this.dataVisita,
    required this.observacoes,
    required this.criadoEm,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'abrigoId': abrigoId,
      'tipoAgendamento': tipoAgendamento,
      'nomeAdotante': nomeAdotante,
      'telefone': telefone,
      'email': email,
      'bairroMoradia': bairroMoradia,
      'abrigoNome': abrigoNome,
      'animalNome': animalNome ?? '',
      'dataVisita': dataVisita,
      'observacoes': observacoes,
      'criadoEm': criadoEm.toIso8601String(),
    };
  }

  factory SolicitacaoAdocao.fromMap(Map<String, dynamic> map) {
    final rawAnimal = (map['animalNome'] ?? '').toString().trim();
    final rawDate = (map['criadoEm'] ?? '').toString();
    return SolicitacaoAdocao(
      id: (map['id'] ?? '').toString(),
      userId: (map['userId'] ?? '').toString(),
      abrigoId: (map['abrigoId'] ?? 'abrigo_apipa').toString(),
      tipoAgendamento: (map['tipoAgendamento'] ?? 'Adoção').toString(),
      nomeAdotante: (map['nomeAdotante'] ?? '').toString(),
      telefone: (map['telefone'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      bairroMoradia: (map['bairroMoradia'] ?? 'Teresina - PI').toString(),
      abrigoNome: (map['abrigoNome'] ?? '').toString(),
      animalNome: rawAnimal.isEmpty ? null : rawAnimal,
      dataVisita: (map['dataVisita'] ?? '').toString(),
      observacoes: (map['observacoes'] ?? '').toString(),
      criadoEm: DateTime.tryParse(rawDate) ?? DateTime.now(),
    );
  }
}
