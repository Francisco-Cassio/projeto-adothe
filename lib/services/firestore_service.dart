import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/abrigo_model.dart';

class FirestoreService {
  FirestoreService._();
  static final FirestoreService instance = FirestoreService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _agendamentosCol =>
      _firestore.collection('agendamentos');

  CollectionReference<Map<String, dynamic>> get _abrigosCol =>
      _firestore.collection('abrigos');

  Future<List<SolicitacaoAdocao>> listarAgendamentos({
    required String userId,
    required String email,
  }) async {
    final snapshot = await _agendamentosCol.get();
    final uidNorm = userId.trim();
    final emailNorm = email.trim().toLowerCase();

    final lista = snapshot.docs
        .map((doc) => SolicitacaoAdocao.fromMap(doc.data()))
        .where((item) {
          if (uidNorm.isNotEmpty && item.userId.isNotEmpty) {
            return item.userId == uidNorm;
          }
          if (emailNorm.isNotEmpty && item.email.isNotEmpty) {
            return item.email.trim().toLowerCase() == emailNorm;
          }
          return false;
        })
        .toList();
    lista.sort((a, b) => b.criadoEm.compareTo(a.criadoEm));
    return lista;
  }

  Future<void> salvarAgendamento(SolicitacaoAdocao solicitacao) async {
    await _agendamentosCol.doc(solicitacao.id).set(solicitacao.toMap());
  }

  Future<void> excluirAgendamento(String id) async {
    await _agendamentosCol.doc(id).delete();
  }

  Future<void> sincronizarAbrigosSeVazio(List<AbrigoAdocao> abrigos) async {
    final snapshot = await _abrigosCol.get();
    if (snapshot.docs.isNotEmpty) return;
    for (final abrigo in abrigos) {
      await _abrigosCol.doc(abrigo.id).set(abrigo.toFirestoreMap());
    }
  }
}
