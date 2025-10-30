import 'package:academia_app/models/exercicio_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HistoricoTreinoModel {
  final String id;
  final String planoId;
  final String nomePlano;
  final DateTime dataConclusao;
  final List<ExercicioModel> exercicios;

  HistoricoTreinoModel({
    required this.id,
    required this.planoId,
    required this.nomePlano,
    required this.dataConclusao,
    required this.exercicios,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'planoId': planoId,
      'nomePlano': nomePlano,
      'dataConclusao': Timestamp.fromDate(dataConclusao),
      'exercicios': exercicios.map((e) => e.toMap()).toList(),
    };
  }

  factory HistoricoTreinoModel.fromMap(
    Map<String, dynamic> map,
    String documentId,
  ) {
    return HistoricoTreinoModel(
      id: documentId,
      planoId: map['planoId'] ?? '',
      nomePlano: map['nomePlano'] ?? '',
      dataConclusao: (map['dataConclusao'] as Timestamp).toDate(),
      exercicios: (map['exercicios'] as List)
          // CORRIGIDO: Passando o mapa e o ID do exercício para o construtor
          .map(
            (e) => ExercicioModel.fromMap(
              e as Map<String, dynamic>,
              e['id'] ?? '',
            ),
          )
          .toList(),
    );
  }
}
