import 'package:flutter/material.dart';
import '../models/usuario_model.dart';
import '../services/firestore_service.dart';

class ProfileController {
  final FirestoreService _firestoreService = FirestoreService();

  final nomeController = TextEditingController();
  final alturaController = TextEditingController();
  final pesoController = TextEditingController();

  // Carrega os dados iniciais do usuário nos campos de texto
  void loadUserData(UsuarioModel usuario) {
    nomeController.text = usuario.nomeCompleto;
    alturaController.text = usuario.altura?.toString() ?? '';
    pesoController.text = usuario.peso?.toString() ?? '';
  }

  // Salva os dados atualizados
  Future<void> saveProfile(String uid, String email) async {
    final nome = nomeController.text;
    final altura = double.tryParse(alturaController.text);
    final peso = double.tryParse(pesoController.text);

    final usuario = UsuarioModel(
      uid: uid,
      nomeCompleto: nome,
      email: email,
      altura: altura,
      peso: peso,
    );

    await _firestoreService.updateUserData(usuario);
  }

  void dispose() {
    nomeController.dispose();
    alturaController.dispose();
    pesoController.dispose();
  }
}
