import 'package:academia_app/firebase_options.dart';
import 'package:academia_app/models/usuario_model.dart';
import 'package:academia_app/services/auth_service.dart';
import 'package:academia_app/services/firestore_service.dart';
import 'package:academia_app/services/notification_service.dart';
import 'package:academia_app/views/instructor_dashboard_screen.dart'; // Importa a tela real
import 'package:academia_app/views/login_screen.dart';
import 'package:academia_app/views/main_screen_shell.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Import necessário para DocumentSnapshot
import 'package:firebase_auth/firebase_auth.dart'; // Import necessário para User
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart'; // Para formatação de datas em pt_BR

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Inicializa o serviço de notificação
  await NotificationService().init();
  // Inicializa a formatação de datas para pt_BR (necessário para o pacote intl)
  await initializeDateFormatting('pt_BR', null);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Academia App',
      theme: ThemeData.dark().copyWith(
        primaryColor: Colors.deepPurpleAccent,
        hintColor:
            Colors.deepPurpleAccent, // Alterado de accentColor para hintColor
        scaffoldBackgroundColor: Colors.grey[900],
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.grey[850],
          elevation: 0,
          titleTextStyle: const TextStyle(
            // Garante que o texto da AppBar seja branco
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          iconTheme: const IconThemeData(
            color: Colors.white,
          ), // Garante que ícones (como voltar) sejam brancos
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurpleAccent,
            foregroundColor: Colors.white, // Cor do texto e ícones no botão
          ),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: Colors.grey[850],
          selectedItemColor: Colors.deepPurpleAccent,
          unselectedItemColor: Colors.grey[600],
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.grey[800],
          labelStyle: TextStyle(color: Colors.grey[400]), // Cor dos rótulos
          hintStyle: TextStyle(color: Colors.grey[500]), // Cor das dicas
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: Colors.deepPurpleAccent, // Cor do texto
          ),
        ),
        cardTheme: CardThemeData(
          // CORRIGIDO: Usar CardThemeData
          color: Colors.grey[850],
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        listTileTheme: const ListTileThemeData(
          // Estilo padrão para ListTile
          iconColor: Colors.deepPurpleAccent,
          textColor: Colors.white,
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          // Cor do indicador de progresso
          color: Colors.deepPurpleAccent,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          // Estilo do FAB
          backgroundColor: Colors.deepPurpleAccent,
          foregroundColor: Colors.white, // Cor do ícone
        ),
        // Adiciona outras customizações de tema se necessário
      ),
      debugShowCheckedModeBanner: false,
      home:
          const AuthWrapper(), // Usa o AuthWrapper para decidir o ecrã inicial
    );
  }
}

// Este Widget decide qual ecrã mostrar com base no estado de autenticação e no role
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();
    final FirestoreService firestoreService = FirestoreService();

    print("AuthWrapper: Construindo..."); // Log 1

    return StreamBuilder<User?>(
      stream: authService.authStateChanges,
      builder: (context, authSnapshot) {
        print(
          "AuthWrapper: Estado de autenticação mudou. Conexão: ${authSnapshot.connectionState}, Tem Dados: ${authSnapshot.hasData}",
        ); // Log 2

        // Estado 1: A verificar o estado de autenticação
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          print("AuthWrapper: Estado Auth -> Esperando..."); // Log 3
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Estado 2: Utilizador NÃO está logado
        if (!authSnapshot.hasData || authSnapshot.data == null) {
          print(
            "AuthWrapper: Estado Auth -> Não Logado. Mostrando LoginScreen.",
          ); // Log 4
          return const LoginScreen();
        }

        // Estado 3: Utilizador ESTÁ logado, vamos buscar o role ao Firestore
        final user = authSnapshot.data!;
        print(
          "AuthWrapper: Estado Auth -> Logado como ${user.email} (UID: ${user.uid}). Buscando dados do Firestore...",
        ); // Log 5

        return StreamBuilder<DocumentSnapshot>(
          stream: firestoreService.getUserStream(user.uid),
          builder: (context, userSnapshot) {
            print(
              "AuthWrapper: Estado Firestore mudou. Conexão: ${userSnapshot.connectionState}, Tem Dados: ${userSnapshot.hasData}, Tem Erro: ${userSnapshot.hasError}, Documento Existe: ${userSnapshot.data?.exists}",
            ); // Log 6

            // Estado 3.1: A carregar os dados do Firestore
            if (userSnapshot.connectionState == ConnectionState.waiting &&
                !userSnapshot.hasData) {
              print(
                "AuthWrapper: Estado Firestore -> Esperando dados...",
              ); // Log 7
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            // Estado 3.2: Erro ao buscar dados do Firestore
            if (userSnapshot.hasError) {
              print(
                "AuthWrapper: Estado Firestore -> ERRO: ${userSnapshot.error}",
              ); // Log 8
              return Scaffold(
                body: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Erro ao carregar perfil: ${userSnapshot.error}',
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () => authService.signOut(),
                        child: const Text('Tentar Novamente (Sair)'),
                      ),
                    ],
                  ),
                ),
              );
            }
            // Estado 3.3: Documento não existe
            if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
              print(
                "AuthWrapper: Estado Firestore -> Documento NÃO encontrado para UID: ${user.uid}. A tentar criar...",
              ); // Log 9
              // Lógica para tentar criar (como já estava)
              return FutureBuilder<void>(
                future: firestoreService.createUserData(
                  user,
                  user.displayName ?? "Utilizador Novo",
                ),
                builder: (context, createSnapshot) {
                  if (createSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Scaffold(
                      body: Center(child: Text("A criar perfil...")),
                    );
                  }
                  if (createSnapshot.hasError) {
                    print(
                      "Erro ao criar dados do utilizador: ${createSnapshot.error}",
                    );
                    return Scaffold(
                      body: Center(
                        child: Text(
                          "Erro crítico ao criar perfil: ${createSnapshot.error}",
                        ),
                      ),
                    );
                  }
                  print("Perfil criado, a redirecionar...");
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                },
              );
            }

            // Estado 3.4: Dados carregados, vamos verificar o role de forma mais segura
            try {
              final docData = userSnapshot.data!.data();
              print(
                "AuthWrapper: Estado Firestore -> Documento ENCONTRADO. Dados crus: $docData",
              ); // Log 10

              // Verifica se os dados são um Map antes de continuar
              if (docData is Map<String, dynamic>) {
                final userData = docData;
                // Verifica explicitamente se a chave 'role' existe antes de a aceder
                final userRole = userData.containsKey('role')
                    ? userData['role']
                    : 'aluno';
                print(
                  "AuthWrapper: Estado Firestore -> Role extraído: '$userRole'",
                ); // Log 11

                if (userRole == 'instrutor') {
                  print(
                    "AuthWrapper: Redirecionando para InstructorDashboardScreen.",
                  ); // Log 12
                  return const InstructorDashboardScreen();
                } else {
                  print(
                    "AuthWrapper: Redirecionando para MainScreenShell (Aluno).",
                  ); // Log 13
                  return const MainScreenShell();
                }
              } else {
                print(
                  "AuthWrapper: Estado Firestore -> ERRO: Formato de dados inesperado! Dados: $docData",
                ); // Log 14
                // Trata caso os dados não sejam um Map
                return Scaffold(
                  body: Center(
                    child: Text('Erro: Formato de dados do perfil inválido.'),
                  ),
                );
              }
            } catch (e, stacktrace) {
              print(
                "AuthWrapper: Estado Firestore -> ERRO ao processar dados: $e \n $stacktrace",
              ); // Log 15
              // Se houver um erro ao ler os dados (ex: formato inesperado), volta para o login
              return Scaffold(
                body: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Erro ao ler dados do perfil: $e',
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () => authService.signOut(),
                        child: const Text('Tentar Novamente (Sair)'),
                      ),
                    ],
                  ),
                ),
              );
            }
          },
        );
      },
    );
  }
}
