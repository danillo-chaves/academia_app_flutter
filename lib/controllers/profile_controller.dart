import 'package:academia_app/models/usuario_model.dart';
import 'package:academia_app/services/auth_service.dart';
import 'package:academia_app/services/firestore_service.dart';
import 'package:flutter/material.dart';

class ProfileController {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  final nomeController = TextEditingController();
  final alturaController = TextEditingController();
  final pesoController = TextEditingController();

  Future<UsuarioModel?> loadUserData() async {
    final user = _authService.currentUser;
    if (user == null) return null;

    final userData = await _firestoreService.getUserData(user.uid);
    if (userData != null) {
      // Se encontrou dados, preenche os controllers
      nomeController.text = userData.nomeCompleto;
      alturaController.text = userData.altura?.toString() ?? '';
      pesoController.text = userData.peso?.toString() ?? '';
      return userData;
    } else {
      // Se não encontrou (utilizador novo), cria um modelo em branco
      // e preenche o nome a partir da autenticação
      nomeController.text = user.displayName ?? '';
      return UsuarioModel(
        uid: user.uid,
        nomeCompleto: user.displayName ?? '',
        email: user.email ?? '',
      );
    }
  }

  Future<void> saveUserData() async {
    final user = _authService.currentUser;
    if (user == null) return;

    final usuario = UsuarioModel(
      uid: user.uid,
      nomeCompleto: nomeController.text,
      email: user.email ?? '',
      altura: double.tryParse(alturaController.text),
      peso: double.tryParse(pesoController.text),
    );

    await _firestoreService.updateUserData(usuario);
  }

  void dispose() {
    nomeController.dispose();
    alturaController.dispose();
    pesoController.dispose();
  }
}
