import 'package:cloud_firestore/cloud_firestore.dart';

class Usuario {
  final String uid;
  String nome;
  String email;
  int altura;
  double peso;

  Usuario({
    required this.uid,
    required this.email,
    this.nome = '',
    this.altura = 0,
    this.peso = 0.0,
  });

  factory Usuario.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Usuario(
      uid: doc.id,
      email: data['email'] ?? '',
      nome: data['nome'] ?? '',
      altura: data['altura'] ?? 0,
      peso: (data['peso'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {'email': email, 'nome': nome, 'altura': altura, 'peso': peso};
  }
}
