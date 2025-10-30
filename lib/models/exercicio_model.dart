class ExercicioModel {
  final String id;
  final String nome;
  final String? series;
  final String? repeticoes;
  final String? carga; // NOVO: Campo para Carga (Peso)
  final String? descanso; // NOVO: Campo para Tempo de Descanso
  bool foiFeito;

  ExercicioModel({
    required this.id,
    required this.nome,
    this.series,
    this.repeticoes,
    this.carga, // Adicionado ao construtor
    this.descanso, // Adicionado ao construtor
    this.foiFeito = false,
  });

  // Converte o objeto para um Map para ser guardado no Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'series': series,
      'repeticoes': repeticoes,
      'carga': carga, // Adicionado ao map
      'descanso': descanso, // Adicionado ao map
      'foiFeito': foiFeito,
    };
  }

  // Cria um objeto ExercicioModel a partir de um Map do Firestore
  factory ExercicioModel.fromMap(Map<String, dynamic> map, String documentId) {
    return ExercicioModel(
      id: documentId,
      nome: map['nome'] ?? '',
      series: map['series'], // Permite ser nulo
      repeticoes: map['repeticoes'], // Permite ser nulo
      carga: map['carga'], // Adicionado (permite ser nulo)
      descanso: map['descanso'], // Adicionado (permite ser nulo)
      foiFeito: map['foiFeito'] ?? false,
    );
  }
}
