import 'package:academia_app/models/plano_treino_model.dart';
import 'package:academia_app/models/usuario_model.dart';
import 'package:academia_app/services/firestore_service.dart';
import 'package:academia_app/views/plan_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart'; // Importa o Uuid

class InstructorStudentDetailsScreen extends StatelessWidget {
  final UsuarioModel aluno;
  final FirestoreService _firestoreService = FirestoreService();
  // Adiciona o Uuid para gerar IDs
  final Uuid _uuid = const Uuid();

  InstructorStudentDetailsScreen({super.key, required this.aluno});

  // Função para mostrar o diálogo de adicionar plano
  void _showAddPlanoDialog(BuildContext context) {
    final TextEditingController nomePlanoController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Novo Plano para ${aluno.nomeCompleto.split(' ').first}'),
          content: TextField(
            controller: nomePlanoController,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: "Ex: Treino A - Foco Peito",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                // Marca como async
                final nomePlano = nomePlanoController.text.trim();
                if (nomePlano.isNotEmpty) {
                  final novoPlano = PlanoTreinoModel(
                    // Gera um ID único para o novo plano
                    id: _uuid.v4(),
                    nome: nomePlano,
                    // userId: aluno.uid, // O modelo não tem mais userId
                  );
                  // Chama o serviço para adicionar o plano PARA O ALUNO específico
                  await _firestoreService.addPlanoTreino(aluno.uid, novoPlano);
                  Navigator.pop(context); // Fecha o diálogo
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Plano "${novoPlano.nome}" adicionado para ${aluno.nomeCompleto.split(' ').first}!',
                      ),
                    ),
                  );
                }
              },
              child: const Text('Salvar Plano'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final primeiroNomeAluno = aluno.nomeCompleto.split(' ').first;

    return Scaffold(
      appBar: AppBar(title: Text('Planos de $primeiroNomeAluno')),
      body: StreamBuilder<List<PlanoTreinoModel>>(
        stream: _firestoreService.getPlanosTreinoStream(aluno.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Erro ao carregar planos: ${snapshot.error}'),
            );
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('Este aluno ainda não tem planos de treino.'),
            );
          }

          final planos = snapshot.data!;
          return ListView.builder(
            itemCount: planos.length,
            itemBuilder: (context, index) {
              final plano = planos[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  title: Text(plano.nome),
                  trailing: Row(
                    // Usa Row para adicionar botão de apagar
                    mainAxisSize: MainAxisSize.min, // Encolhe a Row
                    children: [
                      IconButton(
                        // Botão para apagar plano
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                        ),
                        tooltip: 'Apagar Plano',
                        onPressed: () async {
                          // Confirmação antes de apagar
                          final confirm =
                              await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Confirmar Exclusão'),
                                  content: Text(
                                    'Tem a certeza que quer apagar o plano "${plano.nome}"? Esta ação não pode ser desfeita.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: const Text('Cancelar'),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      child: const Text(
                                        'Apagar',
                                        style: TextStyle(
                                          color: Colors.redAccent,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ) ??
                              false; // Retorna false se o diálogo for fechado

                          if (confirm) {
                            await _firestoreService.deletePlanoTreino(
                              aluno.uid,
                              plano.id,
                            );
                            if (context.mounted) {
                              // Verifica se o widget ainda está montado
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Plano "${plano.nome}" apagado.',
                                  ),
                                ),
                              );
                            }
                          }
                        },
                      ),
                      const Icon(Icons.chevron_right), // Ícone de navegação
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        // Reutiliza a tela de detalhes do aluno, passando o plano correto
                        builder: (context) => PlanDetailsScreen(plano: plano),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      // Adiciona o FAB para criar novo plano
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            _showAddPlanoDialog(context), // Chama a função do diálogo
        label: const Text('Novo Plano'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
