import 'package:flutter/material.dart';
import '../models/usuario_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class ProfileController {
  final _firestoreService = FirestoreService();
  final _authService = AuthService();

  final nomeController = TextEditingController();
  final alturaController = TextEditingController();
  final pesoController = TextEditingController();

  final ValueNotifier<bool> isLoading = ValueNotifier(false);

  Future<void> loadUserData() async {
    isLoading.value = true;
    final uid = _authService.currentUser?.uid;
    if (uid != null) {
      final usuario = await _firestoreService.getUserData(uid);
      if (usuario != null) {
        nomeController.text = usuario.nome;
        alturaController.text = usuario.altura.toString();
        pesoController.text = usuario.peso.toString();
      }
    }
    isLoading.value = false;
  }

  Future<bool> saveUserData() async {
    isLoading.value = true;
    final uid = _authService.currentUser?.uid;
    final email = _authService.currentUser?.email;
    if (uid != null && email != null) {
      final usuario = Usuario(
        uid: uid,
        email: email,
        nome: nomeController.text.trim(),
        altura: int.tryParse(alturaController.text.trim()) ?? 0,
        peso: double.tryParse(pesoController.text.trim()) ?? 0.0,
      );
      await _firestoreService.updateUserData(usuario);
      isLoading.value = false;
      return true;
    }
    isLoading.value = false;
    return false;
  }
}
