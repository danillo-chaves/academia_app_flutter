import 'package:academia_app/controllers/training_plans_controller.dart';
import 'package:academia_app/models/plano_treino_model.dart';
import 'package:academia_app/views/plan_details_screen.dart';
import 'package:flutter/material.dart';

class TrainingPlansScreen extends StatefulWidget {
  const TrainingPlansScreen({super.key});

  @override
  State<TrainingPlansScreen> createState() => _TrainingPlansScreenState();
}

class _TrainingPlansScreenState extends State<TrainingPlansScreen> {
  final TrainingPlansController _controller = TrainingPlansController();

  void _showAddPlanoDialog() {
    final TextEditingController nomePlanoController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Novo Plano de Treino'),
          content: TextField(
            controller: nomePlanoController,
            autofocus: true,
            decoration: const InputDecoration(hintText: "Ex: Treino A - Peito"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                _controller.addPlanoTreino(nomePlanoController.text);
                Navigator.pop(context);
              },
              child: const Text('Salvar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Meus Planos de Treino')),
      body: StreamBuilder<List<PlanoTreinoModel>>(
        stream: _controller.getPlanosTreinoStream(),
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
                'Nenhum plano de treino encontrado.\nClique no botão + para adicionar o seu primeiro!',
                textAlign: TextAlign.center,
              ),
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
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                    ),
                    onPressed: () => _controller.deletePlanoTreino(plano.id),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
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
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddPlanoDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
