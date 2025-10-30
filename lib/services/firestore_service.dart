import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/exercicio_model.dart';
import '../models/plano_treino_model.dart';
import '../models/usuario_model.dart';
import '../models/historico_treino_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- MÉTODOS DO UTILIZADOR ---
  Stream<DocumentSnapshot> getUserStream(String uid) {
    return _db.collection('usuarios').doc(uid).snapshots();
  }

  Future<UsuarioModel?> getUserData(String uid) async {
    final doc = await _db.collection('usuarios').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UsuarioModel.fromMap(doc.data()!);
    }
    return null;
  }

  Future<void> createUserData(User user, String nome) async {
    await _db.collection('usuarios').doc(user.uid).set({
      'uid': user.uid,
      'nomeCompleto': nome,
      'email': user.email,
      'altura': null,
      'peso': null,
      'role': 'aluno',
    });
  }

  Future<void> updateUserData(UsuarioModel usuario) {
    return _db
        .collection('usuarios')
        .doc(usuario.uid)
        .set(usuario.toMap(), SetOptions(merge: true));
  }

  // NOVO: Método para buscar alunos por nome ou email (para instrutores)
  // Nota: Esta busca básica pode ser lenta para muitos utilizadores.
  // Uma solução mais avançada (e complexa) envolveria indexação ou serviços de busca como Algolia.
  Stream<List<UsuarioModel>> searchAlunos(String query) {
    if (query.isEmpty) {
      return Stream.value([]); // Retorna vazio se a busca estiver vazia
    }
    // Busca por nome OU email que começa com a query (case-insensitive simulado)
    // Atenção: Firestore não suporta busca case-insensitive nativamente de forma simples.
    // Esta abordagem busca por prefixo e depois filtra no cliente, o que pode não ser ideal para grandes datasets.
    String endQuery =
        query.substring(0, query.length - 1) +
        String.fromCharCode(query.codeUnitAt(query.length - 1) + 1);

    var queryNome = _db
        .collection('usuarios')
        .where('role', isEqualTo: 'aluno') // Apenas alunos
        .where('nomeCompletoLowercase', isGreaterThanOrEqualTo: query)
        .where('nomeCompletoLowercase', isLessThan: endQuery);
    // Não podemos adicionar outra condição 'where' em campo diferente (email) diretamente aqui
    // Precisaríamos de duas queries separadas ou uma estrutura de dados diferente.
    // Por simplicidade, vamos buscar apenas por NOME por agora.

    return queryNome.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => UsuarioModel.fromMap(doc.data()!))
          .toList(),
    );
    // Filtro adicional case-insensitive (pode ser pesado no cliente)
    // .where((user) => user.nomeCompleto.toLowerCase().startsWith(query.toLowerCase()))
    // .toList());

    // TODO: Implementar busca por email separadamente ou usar solução mais avançada
  }

  // --- MÉTODOS DOS PLANOS DE TREINO ---
  Stream<List<PlanoTreinoModel>> getPlanosTreinoStream(String uid) {
    return _db
        .collection('usuarios')
        .doc(uid)
        .collection('planosDeTreino')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => PlanoTreinoModel.fromMap(doc.data()!, doc.id))
              .toList(),
        );
  }

  Future<void> addPlanoTreino(String uid, PlanoTreinoModel plano) {
    return _db
        .collection('usuarios')
        .doc(uid)
        .collection('planosDeTreino')
        .doc(plano.id)
        .set(plano.toMap());
  }

  Future<void> deletePlanoTreino(String uid, String planoId) {
    return _db
        .collection('usuarios')
        .doc(uid)
        .collection('planosDeTreino')
        .doc(planoId)
        .delete();
  }

  // --- MÉTODOS DOS EXERCÍCIOS ---
  Stream<List<ExercicioModel>> getExerciciosStream(String uid, String planoId) {
    return _db
        .collection('usuarios')
        .doc(uid)
        .collection('planosDeTreino')
        .doc(planoId)
        .collection('exercicios')
        .orderBy('nome')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ExercicioModel.fromMap(doc.data()!, doc.id))
              .toList(),
        );
  }

  Future<void> addExercicio(
    String uid,
    String planoId,
    ExercicioModel exercicio,
  ) {
    return _db
        .collection('usuarios')
        .doc(uid)
        .collection('planosDeTreino')
        .doc(planoId)
        .collection('exercicios')
        .doc(exercicio.id)
        .set(exercicio.toMap());
  }

  Future<void> deleteExercicio(String uid, String planoId, String exercicioId) {
    return _db
        .collection('usuarios')
        .doc(uid)
        .collection('planosDeTreino')
        .doc(planoId)
        .collection('exercicios')
        .doc(exercicioId)
        .delete();
  }

  Future<void> toggleExercicioStatus(
    String uid,
    String planoId,
    String exercicioId,
    bool novoStatus,
  ) {
    return _db
        .collection('usuarios')
        .doc(uid)
        .collection('planosDeTreino')
        .doc(planoId)
        .collection('exercicios')
        .doc(exercicioId)
        .update({'foiFeito': novoStatus});
  }

  // --- MÉTODOS DO HISTÓRICO ---
  Stream<List<HistoricoTreinoModel>> getHistoricoStream(String uid) {
    return _db
        .collection('usuarios')
        .doc(uid)
        .collection('historicoTreinos')
        .orderBy('dataConclusao', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => HistoricoTreinoModel.fromMap(doc.data()!, doc.id))
              .toList(),
        );
  }

  Future<void> saveTreinoToHistory(String uid, HistoricoTreinoModel historico) {
    return _db
        .collection('usuarios')
        .doc(uid)
        .collection('historicoTreinos')
        .doc(historico.id)
        .set(historico.toMap());
  }
}
