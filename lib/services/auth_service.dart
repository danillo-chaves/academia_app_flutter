import 'package:firebase_auth/firebase_auth.dart';
import 'firestore_service.dart'; // Importa o FirestoreService

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  // Instância do FirestoreService para se comunicar com o banco de dados
  final FirestoreService _firestoreService = FirestoreService();

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<User?> signInWithEmail(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  Future<User?> createUserWithEmail(
    String email,
    String password,
    String nome,
  ) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;

      if (user != null) {
        // Atualiza o nome de exibição no Firebase Auth
        await user.updateDisplayName(nome);
        // **AÇÃO CRUCIAL**: Salva os dados do usuário no Firestore
        await _firestoreService.createUserData(user, nome);
        await user.reload();
        return _auth.currentUser;
      }
      return null;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  Future<void> signOut() async {
    try {
      return await _auth.signOut();
    } catch (e) {
      print(e.toString());
      return;
    }
  }
}
