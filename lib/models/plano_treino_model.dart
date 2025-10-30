class PlanoTreinoModel {
  String id;
  String nome;

  PlanoTreinoModel({required this.id, required this.nome});

  // Converte o objeto para um Map para salvar no Firestore
  Map<String, dynamic> toMap() {
    return {'id': id, 'nome': nome};
  }

  // CORRIGIDO: Agora aceita o 'id' como um segundo argumento
  factory PlanoTreinoModel.fromMap(
    Map<String, dynamic> map,
    String documentId,
  ) {
    return PlanoTreinoModel(
      id: documentId, // Usa o ID do documento
      nome: map['nome'] ?? '',
    );
  }
}
