import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;

    if (user == null) {
      // Este estado não deveria ser alcançado se a lógica do main.dart estiver correta,
      // mas é uma boa prática ter um fallback.
      return const Scaffold(
        body: Center(
          child: Text("Usuário não encontrado, por favor, reinicie o app."),
        ),
      );
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: _firestoreService.getUserStream(user.uid),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text(
                'Erro ao carregar dados: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final userData = snapshot.data?.data() as Map<String, dynamic>? ?? {};
        final nomeCompleto =
            userData['nomeCompleto'] ?? user.displayName ?? 'Usuário';
        final primeiroNome = nomeCompleto.split(' ').first;

        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 80,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Olá, $primeiroNome!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  nomeCompleto,
                  style: TextStyle(color: Colors.grey[400], fontSize: 14),
                ),
              ],
            ),
            actions: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.notifications_none_outlined),
                iconSize: 28,
              ),
              Padding(
                padding: const EdgeInsets.only(right: 16.0, left: 8.0),
                child: PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'logout') {
                      _authService.signOut();
                    } else if (value == 'edit_profile') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          // CORRIGIDO: Removido 'const' para resolver o erro
                          builder: (context) => const ProfileScreen(),
                        ),
                      );
                    }
                  },
                  color: Colors.grey[800],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15.0),
                  ),
                  itemBuilder: (BuildContext context) =>
                      <PopupMenuEntry<String>>[
                        PopupMenuItem<String>(
                          enabled: false,
                          value: 'userInfo',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                nomeCompleto,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user.email ?? 'email@dominio.com',
                                style: TextStyle(
                                  color: Colors.grey[400],
                                  fontSize: 14,
                                ),
                              ),
                              const Divider(height: 20),
                              Text(
                                'Plano: Premium', // Dado estático por enquanto
                                style: TextStyle(
                                  color: Colors.grey[300],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuDivider(),
                        const PopupMenuItem<String>(
                          value: 'edit_profile',
                          child: Row(
                            children: [
                              Icon(Icons.edit, color: Colors.white70),
                              SizedBox(width: 10),
                              Text('Editar Perfil'),
                            ],
                          ),
                        ),
                        const PopupMenuItem<String>(
                          value: 'logout',
                          child: Row(
                            children: [
                              Icon(Icons.logout, color: Colors.redAccent),
                              SizedBox(width: 10),
                              Text(
                                'Sair',
                                style: TextStyle(color: Colors.redAccent),
                              ),
                            ],
                          ),
                        ),
                      ],
                  child: const CircleAvatar(
                    backgroundColor: Colors.deepPurpleAccent,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                ),
              ),
            ],
            elevation: 0,
          ),
          body: ListView(
            padding: const EdgeInsets.all(20.0),
            children: [
              const Text(
                'Seu Plano',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildWorkoutCard(
                context,
                'Treino de Pernas',
                '30 mins',
                'Glúteos/Coxas/Panturrilhas',
                Colors.purpleAccent,
              ),
              const SizedBox(height: 12),
              _buildWorkoutCard(
                context,
                'Treino de Superiores',
                '20 mins',
                'Peito/Costas/Ombros',
                Colors.cyanAccent,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWorkoutCard(
    BuildContext context,
    String title,
    String duration,
    String description,
    Color accentColor,
  ) {
    return Card(
      color: Colors.grey[850],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  duration,
                  style: TextStyle(fontSize: 14, color: Colors.grey[400]),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: TextStyle(fontSize: 14, color: Colors.grey[400]),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const CircleAvatar(
                  backgroundColor: Colors.transparent,
                  backgroundImage: NetworkImage(
                    'https://i.pravatar.cc/150?img=12',
                  ),
                ),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(12),
                  ),
                  child: const Icon(Icons.play_arrow, color: Colors.black),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
