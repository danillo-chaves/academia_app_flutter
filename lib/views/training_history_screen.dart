import 'package:academia_app/models/historico_treino_model.dart';
import 'package:academia_app/services/auth_service.dart';
import 'package:academia_app/services/firestore_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // CORRIGIDO: Removido o '.' extra do caminho do pacote

class TrainingHistoryScreen extends StatefulWidget {
  const TrainingHistoryScreen({super.key});

  @override
  State<TrainingHistoryScreen> createState() => _TrainingHistoryScreenState();
}

class _TrainingHistoryScreenState extends State<TrainingHistoryScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Faça login para ver o seu histórico.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Histórico de Treinos')),
      body: StreamBuilder<List<HistoricoTreinoModel>>(
        stream: _firestoreService.getHistoricoStream(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erro: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'Nenhum treino concluído ainda.\nFinalize um treino para vê-lo aqui!',
                textAlign: TextAlign.center,
              ),
            );
          }

          final historico = snapshot.data!;
          return ListView.builder(
            itemCount: historico.length,
            itemBuilder: (context, index) {
              final treino = historico[index];
              final dataFormatada = DateFormat(
                'd \'de\' MMMM, y',
                'pt_BR',
              ).format(treino.dataConclusao);

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text(
                    treino.nomePlano,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('Concluído em: $dataFormatada'),
                  trailing: const Icon(Icons.history),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
