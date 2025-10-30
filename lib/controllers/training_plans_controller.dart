import 'package:academia_app/models/plano_treino_model.dart';
import 'package:academia_app/services/auth_service.dart';
import 'package:academia_app/services/firestore_service.dart';
import 'package:uuid/uuid.dart'; // Importa o pacote para gerar IDs únicos

class TrainingPlansController {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();
  final Uuid _uuid = const Uuid(); // Instancia o gerador de IDs

  // Obtém o stream de planos de treino do utilizador logado
  Stream<List<PlanoTreinoModel>> getPlanosTreinoStream() {
    final user = _authService.currentUser;
    if (user != null) {
      return _firestoreService.getPlanosTreinoStream(user.uid);
    }
    // Retorna um stream vazio se não houver utilizador
    return Stream.value([]);
  }

  // Adiciona um novo plano de treino
  Future<void> addPlanoTreino(String nome) async {
    final user = _authService.currentUser;
    if (user != null && nome.isNotEmpty) {
      // CORRIGIDO: Gera um ID único e remove o campo 'userId' que não existe no modelo
      final novoPlano = PlanoTreinoModel(id: _uuid.v4(), nome: nome);
      await _firestoreService.addPlanoTreino(user.uid, novoPlano);
    }
  }

  // Apaga um plano de treino
  Future<void> deletePlanoTreino(String planoId) async {
    final user = _authService.currentUser;
    if (user != null) {
      await _firestoreService.deletePlanoTreino(user.uid, planoId);
    }
  }
}
