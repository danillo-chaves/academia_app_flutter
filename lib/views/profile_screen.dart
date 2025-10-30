import 'package:academia_app/controllers/profile_controller.dart';
import 'package:academia_app/models/usuario_model.dart';
import 'package:academia_app/views/health_metrics_screen.dart';
import 'package:academia_app/views/settings_screen.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileController _controller = ProfileController();
  bool _isLoading = true;
  UsuarioModel? _currentUser;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = await _controller.loadUserData();
    setState(() {
      _currentUser = user;
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar Perfil'), centerTitle: true),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildProfileForm(),
    );
  }

  Widget _buildProfileForm() {
    // Se _currentUser for nulo após o carregamento, a tela mostra o formulário em branco
    // O controller já lida com a criação de um modelo em branco se necessário
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _controller.nomeController,
            decoration: const InputDecoration(labelText: 'Nome Completo'),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _controller.alturaController,
            decoration: const InputDecoration(labelText: 'Altura (ex: 1.75)'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _controller.pesoController,
            decoration: const InputDecoration(labelText: 'Peso (ex: 70.5)'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 40),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                await _controller.saveUserData();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Perfil salvo com sucesso!')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Salvar Alterações'),
            ),
          ),
          const SizedBox(height: 20),
          TextButton(
            onPressed: () {
              // Garante que não navegue se o usuário for nulo (cenário de criação)
              if (_currentUser?.altura != null && _currentUser?.peso != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        HealthMetricsScreen(usuario: _currentUser!),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Por favor, salve sua altura e peso primeiro.',
                    ),
                  ),
                );
              }
            },
            child: const Text('Ver Métricas Corporais'),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
            child: const Text('Configurações de Lembretes'),
          ),
        ],
      ),
    );
  }
}
