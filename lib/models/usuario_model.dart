class UsuarioModel {
  final String uid;
  String nomeCompleto;
  final String email;
  double? altura;
  double? peso;

  UsuarioModel({
    required this.uid,
    required this.nomeCompleto,
    required this.email,
    this.altura,
    this.peso,
  });

  // Converte um Map (do Firestore) para um objeto UsuarioModel
  factory UsuarioModel.fromMap(Map<String, dynamic> data) {
    return UsuarioModel(
      uid: data['uid'] ?? '',
      nomeCompleto: data['nomeCompleto'] ?? '',
      email: data['email'] ?? '',
      altura: (data['altura'] as num?)?.toDouble(),
      peso: (data['peso'] as num?)?.toDouble(),
    );
  }

  // Converte o objeto UsuarioModel para um Map (para salvar no Firestore)
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'nomeCompleto': nomeCompleto,
      'email': email,
      'altura': altura,
      'peso': peso,
    };
  }
}
