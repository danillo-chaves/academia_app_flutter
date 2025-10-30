import 'package:academia_app/models/usuario_model.dart';
import 'package:academia_app/services/auth_service.dart';
import 'package:academia_app/services/firestore_service.dart';
import 'package:academia_app/views/instructor_student_details_screen.dart'; // Importa a tela de detalhes
import 'package:flutter/material.dart';
import 'package:rxdart/rxdart.dart'; // Importante para debounce

class InstructorDashboardScreen extends StatefulWidget {
  const InstructorDashboardScreen({super.key});

  @override
  State<InstructorDashboardScreen> createState() =>
      _InstructorDashboardScreenState();
}

class _InstructorDashboardScreenState extends State<InstructorDashboardScreen> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();
  final TextEditingController _searchController = TextEditingController();

  // StreamController para gerir a query de busca com debounce
  final _searchQueryController = BehaviorSubject<String>();
  Stream<List<UsuarioModel>>? _searchResultsStream;

  @override
  void initState() {
    super.initState();
    // Configura o debounce: só busca no Firestore 500ms após o utilizador parar de digitar
    _searchResultsStream = _searchQueryController
        .debounceTime(const Duration(milliseconds: 500))
        // CORRIGIDO: Converte a query para minúsculas ANTES de enviar para o Firestore
        .switchMap(
          (query) => _firestoreService.searchAlunos(query.trim().toLowerCase()),
        );

    _searchController.addListener(() {
      _searchQueryController.add(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchQueryController.close(); // Fecha o StreamController
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Painel do Instrutor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sair',
            onPressed: () => _authService.signOut(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Buscar Aluno por Nome',
                hintText: 'Digite o nome do aluno...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[800],
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<UsuarioModel>>(
              stream: _searchResultsStream,
              builder: (context, snapshot) {
                // Modificado: Mostra a mensagem inicial apenas se a query estiver vazia
                if (!_searchQueryController.hasValue ||
                    _searchController.text.isEmpty) {
                  return const Center(
                    child: Text('Digite um nome para buscar alunos.'),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Erro na busca: ${snapshot.error}',
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Nenhum aluno encontrado.'));
                }

                final alunos = snapshot.data!;
                return ListView.builder(
                  itemCount: alunos.length,
                  itemBuilder: (context, index) {
                    final aluno = alunos[index];
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(
                          aluno.nomeCompleto.isNotEmpty
                              ? aluno.nomeCompleto[0].toUpperCase()
                              : '?',
                        ),
                      ),
                      title: Text(aluno.nomeCompleto),
                      subtitle: Text(aluno.email),
                      onTap: () {
                        // Navega para a tela de detalhes do aluno
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                InstructorStudentDetailsScreen(aluno: aluno),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
