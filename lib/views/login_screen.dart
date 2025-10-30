import 'package:academia_app/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // CORRIGIDO: Adicionado o import que faltava

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nomeController = TextEditingController(); // Para o cadastro

  bool _isLoading = false;
  bool _isLogin = true; // Controla se é tela de login ou cadastro

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _isLoading = true);

    try {
      if (_isLogin) {
        await _authService.signInWithEmail(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );
        // A navegação é tratada pelo AuthWrapper
      } else {
        await _authService.createUserWithEmail(
          _emailController.text.trim(),
          _passwordController.text.trim(),
          _nomeController.text.trim(), // Envia o nome no cadastro
        );
        // A navegação é tratada pelo AuthWrapper
      }
      // Se chegou aqui, o login/cadastro foi bem-sucedido (ou o erro foi tratado no serviço)
      // O AuthWrapper cuidará da navegação
    } on FirebaseAuthException catch (e) {
      // Captura erros específicos do Firebase Auth
      String errorMessage = 'Ocorreu um erro. Tente novamente.';
      if (e.code == 'user-not-found') {
        errorMessage = 'Nenhum utilizador encontrado para esse email.';
      } else if (e.code == 'wrong-password') {
        errorMessage = 'Senha incorreta.';
      } else if (e.code == 'email-already-in-use') {
        errorMessage = 'Este email já está em uso.';
      } else if (e.code == 'weak-password') {
        errorMessage = 'A senha é muito fraca.';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'O formato do email é inválido.';
      }
      print("Erro de autenticação: ${e.code} - ${e.message}"); // Log detalhado
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.redAccent,
        ),
      );
    } catch (e) {
      // Captura outros erros genéricos
      print("Erro inesperado: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro inesperado: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      // Garante que o loading pare mesmo se houver erro
      if (mounted) {
        // Verifica se o widget ainda está na árvore
        setState(() => _isLoading = false);
      }
    }
  }

  // NOVO: Função para login rápido como instrutor (APENAS PARA TESTE)
  Future<void> _loginAsInstructor() async {
    setState(() => _isLoading = true);
    try {
      // --- DEFINA AQUI AS CREDENCIAIS DO SEU INSTRUTOR DE TESTE ---
      const testInstructorEmail = 'instrutor@teste.com';
      const testInstructorPassword =
          'password123'; // Use uma senha segura no Firebase
      // -----------------------------------------------------------

      // Tenta fazer o login com as credenciais de teste
      await _authService.signInWithEmail(
        testInstructorEmail,
        testInstructorPassword,
      );
      // A navegação será tratada pelo AuthWrapper baseado no 'role' deste utilizador
    } on FirebaseAuthException catch (e) {
      String errorMessage =
          'Erro ao entrar como instrutor. Verifique as credenciais de teste ou se o utilizador existe.';
      if (e.code == 'user-not-found') {
        errorMessage =
            'Utilizador instrutor de teste não encontrado. Crie-o no Firebase.';
      } else if (e.code == 'wrong-password') {
        errorMessage = 'Senha incorreta para o instrutor de teste.';
      }
      print("Erro login instrutor teste: ${e.code} - ${e.message}");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.redAccent,
        ),
      );
    } catch (e) {
      print("Erro inesperado login instrutor: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro inesperado ao entrar como instrutor: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nomeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Logo ou Título (opcional)
                Icon(
                  Icons.fitness_center,
                  size: 80,
                  color: Theme.of(
                    context,
                  ).hintColor, // Usa hintColor como cor secundária
                ),
                const SizedBox(height: 30),
                Text(
                  _isLogin ? 'Bem-vindo(a)!' : 'Crie sua Conta',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 30),

                // Campo Nome (apenas no cadastro)
                if (!_isLogin)
                  TextFormField(
                    controller: _nomeController,
                    decoration: const InputDecoration(
                      labelText: 'Nome Completo',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Por favor, insira seu nome completo.';
                      }
                      return null;
                    },
                  ),
                if (!_isLogin) const SizedBox(height: 20),

                // Campo Email
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'E-mail'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || !value.contains('@')) {
                      return 'Por favor, insira um e-mail válido.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Campo Senha
                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(labelText: 'Senha'),
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.length < 6) {
                      return 'A senha deve ter pelo menos 6 caracteres.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 30),

                // Botão de Entrar/Cadastrar
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: _submitForm,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(_isLogin ? 'Entrar' : 'Criar Conta'),
                      ),
                const SizedBox(height: 20),

                // Botão para alternar entre Login e Cadastro
                TextButton(
                  onPressed: () {
                    setState(() {
                      _isLogin = !_isLogin;
                      _formKey.currentState?.reset(); // Limpa validações
                    });
                  },
                  child: Text(
                    _isLogin
                        ? 'Não tem conta? Criar Conta'
                        : 'Já tem conta? Entrar',
                  ),
                ),
                const SizedBox(height: 10), // Espaço antes do botão de teste
                // NOVO: Botão de atalho para login de instrutor (APENAS PARA TESTE)
                TextButton(
                  onPressed: _loginAsInstructor,
                  child: const Text(
                    'Entrar como Instrutor (Teste)',
                    style: TextStyle(
                      color: Colors.amber,
                    ), // Cor diferente para destacar
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
