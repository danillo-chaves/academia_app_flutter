import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../controllers/profile_controller.dart';
import '../models/usuario_model.dart';
import '../services/firestore_service.dart';
import 'health_metrics_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _controller = ProfileController();
  final _firestoreService = FirestoreService();
  final _currentUserAuth = FirebaseAuth.instance.currentUser;

  UsuarioModel? _currentUserData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    if (_currentUserAuth == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    var userData = await _firestoreService.getUserData(_currentUserAuth!.uid);

    // Se nenhum documento for encontrado no Firestore (usuário antigo),
    // criamos um modelo de usuário padrão com os dados da Autenticação.
    if (userData == null) {
      userData = UsuarioModel(
        uid: _currentUserAuth!.uid,
        nomeCompleto: _currentUserAuth!.displayName ?? '',
        email: _currentUserAuth!.email!,
        altura: null,
        peso: null,
      );
    }

    if (mounted) {
      setState(() {
        _currentUserData = userData;
        _controller.loadUserData(_currentUserData!);
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF1C1C1E),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Com a nova lógica, a tela de formulário será exibida, permitindo o primeiro salvamento.
    return Scaffold(
      appBar: AppBar(title: const Text('Editar Perfil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _controller.nomeController,
              decoration: const InputDecoration(labelText: 'Nome Completo'),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller.alturaController,
              decoration: const InputDecoration(labelText: 'Altura (ex: 1.75)'),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller.pesoController,
              decoration: const InputDecoration(labelText: 'Peso (ex: 70.5)'),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () async {
                  // Ao salvar, o documento será CRIADO no Firestore pela primeira vez.
                  await _controller.saveProfile(
                    _currentUserAuth!.uid,
                    _currentUserAuth!.email!,
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Perfil salvo com sucesso!')),
                  );
                  if (mounted) {
                    // Recarrega os dados para garantir que a tela de métricas tenha as infos certas
                    await _loadInitialData();
                  }
                },
                child: const Text(
                  'Salvar Alterações',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () {
                if (_currentUserData != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          HealthMetricsScreen(usuario: _currentUserData!),
                    ),
                  );
                }
              },
              child: const Text('Ver Métricas Corporais'),
            ),
          ],
        ),
      ),
    );
  }
}
