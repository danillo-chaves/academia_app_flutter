import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/usuario_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> createUserDocument(UserCredential userCredential, String email) {
    return _db.collection('users').doc(userCredential.user!.uid).set({
      'email': email,
      'nome': '',
      'altura': 0,
      'peso': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<Usuario?> getUserData(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      return Usuario.fromFirestore(doc);
    }
    return null;
  }

  Future<void> updateUserData(Usuario usuario) {
    return _db.collection('users').doc(usuario.uid).update(usuario.toMap());
  }
}
