import 'package:academia_app/models/exercicio_model.dart';
import 'package:academia_app/models/historico_treino_model.dart';
import 'package:academia_app/models/plano_treino_model.dart';
import 'package:academia_app/services/auth_service.dart';
import 'package:academia_app/services/firestore_service.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
// NOVO: Imports para o temporizador
import 'package:circular_countdown_timer/circular_countdown_timer.dart';

class PlanDetailsScreen extends StatefulWidget {
  final PlanoTreinoModel plano;
  final String? alunoId;

  const PlanDetailsScreen({super.key, required this.plano, this.alunoId});

  @override
  State<PlanDetailsScreen> createState() => _PlanDetailsScreenState();
}

class _PlanDetailsScreenState extends State<PlanDetailsScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();
  // NOVO: Controlador para o temporizador
  final CountDownController _timerController = CountDownController();

  late final String _targetUserId;

  @override
  void initState() {
    super.initState();
    _targetUserId = widget.alunoId ?? _authService.currentUser!.uid;
  }

  // Diálogo para adicionar um novo exercício (já inclui os novos campos)
  void _showAddExercicioDialog() {
    final nomeController = TextEditingController();
    final seriesController = TextEditingController();
    final repeticoesController = TextEditingController();
    final cargaController = TextEditingController();
    final descansoController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Adicionar Exercício'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nomeController,
                  decoration: const InputDecoration(
                    labelText: 'Nome do Aparelho/Exercício',
                  ),
                ),
                TextField(
                  controller: seriesController,
                  decoration: const InputDecoration(
                    labelText: 'Séries (ex: 4)',
                  ),
                ),
                TextField(
                  controller: repeticoesController,
                  decoration: const InputDecoration(
                    labelText: 'Repetições (ex: 10-12)',
                  ),
                ),
                TextField(
                  controller: cargaController,
                  decoration: const InputDecoration(
                    labelText: 'Carga (ex: 20kg)',
                  ),
                ),
                TextField(
                  controller: descansoController,
                  decoration: const InputDecoration(
                    labelText: 'Descanso (ex: 60s)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nomeController.text.isNotEmpty) {
                  var uuid = const Uuid();
                  final novoExercicio = ExercicioModel(
                    id: uuid.v4(),
                    nome: nomeController.text,
                    series: seriesController.text.trim(),
                    repeticoes: repeticoesController.text.trim(),
                    carga: cargaController.text.trim(),
                    descanso: descansoController.text.trim(),
                    foiFeito: false,
                  );
                  _firestoreService.addExercicio(
                    _targetUserId,
                    widget.plano.id,
                    novoExercicio,
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text('Adicionar'),
            ),
          ],
        );
      },
    );
  }

  // Diálogo para editar um exercício existente (já inclui os novos campos)
  void _showEditExercicioDialog(ExercicioModel exercicio) {
    final nomeController = TextEditingController(text: exercicio.nome);
    final seriesController = TextEditingController(text: exercicio.series);
    final repeticoesController = TextEditingController(
      text: exercicio.repeticoes,
    );
    final cargaController = TextEditingController(text: exercicio.carga);
    final descansoController = TextEditingController(text: exercicio.descanso);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Editar Exercício'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nomeController,
                  decoration: const InputDecoration(
                    labelText: 'Nome do Aparelho/Exercício',
                  ),
                ),
                TextField(
                  controller: seriesController,
                  decoration: const InputDecoration(
                    labelText: 'Séries (ex: 4)',
                  ),
                ),
                TextField(
                  controller: repeticoesController,
                  decoration: const InputDecoration(
                    labelText: 'Repetições (ex: 10-12)',
                  ),
                ),
                TextField(
                  controller: cargaController,
                  decoration: const InputDecoration(
                    labelText: 'Carga (ex: 20kg)',
                  ),
                ),
                TextField(
                  controller: descansoController,
                  decoration: const InputDecoration(
                    labelText: 'Descanso (ex: 60s)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nomeController.text.isNotEmpty) {
                  final exercicioAtualizado = ExercicioModel(
                    id: exercicio.id,
                    nome: nomeController.text,
                    series: seriesController.text.trim(),
                    repeticoes: repeticoesController.text.trim(),
                    carga: cargaController.text.trim(),
                    descanso: descansoController.text.trim(),
                    foiFeito: exercicio.foiFeito, // Mantém o status original
                  );
                  // Reutiliza addExercicio (que faz set com merge) para atualizar
                  _firestoreService.addExercicio(
                    _targetUserId,
                    widget.plano.id,
                    exercicioAtualizado,
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text('Salvar'),
            ),
          ],
        );
      },
    );
  }

  // NOVO: Função para extrair os segundos do campo de descanso (ex: "60s" -> 60)
  int _parseDuration(String? descanso) {
    if (descanso == null || descanso.isEmpty) return 0;
    try {
      // Remove 's', 'm', ' ' e pega apenas os números
      final cleanDescanso = descanso.replaceAll(RegExp(r'[^0-9]'), '');
      int valor = int.parse(cleanDescanso);
      // Converte minutos para segundos se houver 'm'
      if (descanso.contains('m')) {
        return valor * 60;
      }
      return valor; // Retorna o valor em segundos
    } catch (e) {
      print("Erro ao parsear duração do descanso '$descanso': $e");
      return 0; // Retorna 0 se houver erro
    }
  }

  // NOVO: Função para mostrar o diálogo do temporizador
  void _iniciarDescanso(ExercicioModel exercicio, int duracaoSegundos) {
    // Se não há descanso, apenas marca como feito e não mostra o pop-up
    if (duracaoSegundos == 0) {
      _firestoreService.toggleExercicioStatus(
        _targetUserId,
        widget.plano.id,
        exercicio.id,
        true,
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false, // Impede o utilizador de fechar clicando fora
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Tempo de Descanso', textAlign: TextAlign.center),
          content: CircularCountDownTimer(
            duration: duracaoSegundos,
            controller: _timerController,
            width: 150,
            height: 150,
            ringColor: Colors.grey[700]!,
            fillColor: Colors.deepPurpleAccent,
            backgroundColor: Colors.grey[850],
            strokeWidth: 10.0,
            strokeCap: StrokeCap.round,
            textStyle: const TextStyle(
              fontSize: 40.0,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            textFormat: CountdownTextFormat.S, // Mostra apenas os segundos
            isReverse: true,
            isReverseAnimation: false,
            autoStart: true,
            onComplete: () {
              // Quando o temporizador termina
              _firestoreService.toggleExercicioStatus(
                _targetUserId,
                widget.plano.id,
                exercicio.id,
                true,
              );
              Navigator.pop(ctx); // Fecha o diálogo
              // TODO: Tocar um som de notificação (requer outro pacote, ex: audioplayers)
            },
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () {
                _timerController.pause(); // Para o temporizador
                Navigator.pop(ctx); // Fecha o diálogo
                // Marca como feito mesmo se pular
                _firestoreService.toggleExercicioStatus(
                  _targetUserId,
                  widget.plano.id,
                  exercicio.id,
                  true,
                );
              },
              child: const Text(
                'PULAR DESCANSO',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.plano.nome)),
      body: StreamBuilder<List<ExercicioModel>>(
        stream: _firestoreService.getExerciciosStream(
          _targetUserId,
          widget.plano.id,
        ),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('Nenhum exercício adicionado ainda.'),
            );
          }
          final exercicios = snapshot.data!;

          final finalizarButton = Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.check_circle),
              label: const Text('Finalizar Treino e Salvar no Histórico'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed: () {
                final historico = HistoricoTreinoModel(
                  id: const Uuid().v4(),
                  planoId: widget.plano.id,
                  nomePlano: widget.plano.nome,
                  dataConclusao: DateTime.now(),
                  exercicios: exercicios,
                );
                _firestoreService.saveTreinoToHistory(_targetUserId, historico);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Treino guardado no seu histórico!'),
                  ),
                );
                Navigator.pop(context);
              },
            ),
          );

          return ListView.builder(
            itemCount: exercicios.length + 1,
            itemBuilder: (context, index) {
              if (index == exercicios.length) {
                return (_targetUserId == _authService.currentUser?.uid)
                    ? finalizarButton
                    : const SizedBox.shrink();
              }

              final exercicio = exercicios[index];
              return Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              exercicio.nome,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.edit, color: Colors.blue[300]),
                            onPressed: () =>
                                _showEditExercicioDialog(exercicio),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Mostra os detalhes apenas se tiverem sido preenchidos
                      if (exercicio.series != null &&
                          exercicio.series!.isNotEmpty)
                        Text(
                          'Séries: ${exercicio.series}',
                          style: const TextStyle(fontSize: 16),
                        ),

                      if (exercicio.repeticoes != null &&
                          exercicio.repeticoes!.isNotEmpty)
                        Text(
                          'Repetições: ${exercicio.repeticoes}',
                          style: const TextStyle(fontSize: 16),
                        ),

                      if (exercicio.carga != null &&
                          exercicio.carga!.isNotEmpty)
                        Text(
                          'Carga: ${exercicio.carga}',
                          style: const TextStyle(fontSize: 16),
                        ),

                      if (exercicio.descanso != null &&
                          exercicio.descanso!.isNotEmpty)
                        Text(
                          'Descanso: ${exercicio.descanso}',
                          style: const TextStyle(fontSize: 16),
                        ),

                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.redAccent,
                            ),
                            label: const Text(
                              'Excluir',
                              style: TextStyle(color: Colors.redAccent),
                            ),
                            onPressed: () {
                              _firestoreService.deleteExercicio(
                                _targetUserId,
                                widget.plano.id,
                                exercicio.id,
                              );
                            },
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            icon: Icon(
                              exercicio.foiFeito
                                  ? Icons.check
                                  : Icons
                                        .timer_outlined, // Ícone de temporizador
                            ),
                            label: Text(
                              exercicio.foiFeito ? 'Feito!' : 'Concluir',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: exercicio.foiFeito
                                  ? Colors.green
                                  : Colors.deepPurpleAccent,
                            ),
                            // Lógica de clique ATUALIZADA
                            onPressed: () {
                              // Se já está feito, permite desmarcar (sem temporizador)
                              if (exercicio.foiFeito) {
                                _firestoreService.toggleExercicioStatus(
                                  _targetUserId,
                                  widget.plano.id,
                                  exercicio.id,
                                  false,
                                );
                              } else {
                                // Se não está feito, lê o tempo de descanso e inicia o temporizador
                                int duracao = _parseDuration(
                                  exercicio.descanso,
                                );
                                _iniciarDescanso(exercicio, duracao);
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddExercicioDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
