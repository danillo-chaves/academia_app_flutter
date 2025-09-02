import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/usuario_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<UsuarioModel?> getUserData(String uid) async {
    var doc = await _db.collection('usuarios').doc(uid).get();
    if (doc.exists) {
      return UsuarioModel.fromMap(doc.data()!);
    }
    return null;
  }

  Future<void> createUserData(User user, String nome) async {
    await _db.collection('usuarios').doc(user.uid).set({
      'uid': user.uid,
      'nomeCompleto': nome,
      'email': user.email,
      'altura': null,
      'peso': null,
    });
  }

  Stream<DocumentSnapshot> getUserStream(String uid) {
    return _db.collection('usuarios').doc(uid).snapshots();
  }

  // AQUI ESTÁ A CORREÇÃO:
  // Trocamos 'update' por 'set' com 'merge: true'.
  // Isso permite que o método CRIE o documento se ele não existir,
  // ou ATUALIZE se ele já existir.
  Future<void> updateUserData(UsuarioModel usuario) {
    return _db
        .collection('usuarios')
        .doc(usuario.uid)
        .set(usuario.toMap(), SetOptions(merge: true));
  }
}
