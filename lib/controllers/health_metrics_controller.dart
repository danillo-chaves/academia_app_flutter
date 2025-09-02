import '../models/usuario_model.dart';

class HealthMetricsController {
  // Calcula o IMC
  double _calculateIMC(double peso, double altura) {
    if (altura <= 0) return 0.0;
    return peso / (altura * altura);
  }

  // Interpreta o valor do IMC
  String _getIMCInterpretation(double imc) {
    if (imc < 18.5) {
      return 'Abaixo do peso';
    } else if (imc >= 18.5 && imc < 24.9) {
      return 'Peso normal';
    } else if (imc >= 25 && imc < 29.9) {
      return 'Sobrepeso';
    } else {
      return 'Obesidade';
    }
  }

  // Calcula o peso ideal (Fórmula de Devine)
  String _calculateIdealWeight(double alturaMetros) {
    if (alturaMetros <= 0) return "Altura inválida";

    // Convertendo metros para polegadas
    double alturaPolegadas = alturaMetros * 39.3701;

    // Fórmula de Devine para homens (usaremos como uma aproximação geral)
    // 50kg + 2.3kg para cada polegada acima de 5 pés (60 polegadas)
    if (alturaPolegadas > 60) {
      double idealWeightKg = 50 + (2.3 * (alturaPolegadas - 60));
      return "${idealWeightKg.toStringAsFixed(1)} kg";
    } else {
      return "Aproximadamente 50 kg";
    }
  }

  // Retorna um mapa com todas as métricas calculadas
  Map<String, String> getHealthMetrics(UsuarioModel usuario) {
    final peso = usuario.peso;
    final altura = usuario.altura;

    if (peso == null || altura == null || peso <= 0 || altura <= 0) {
      return {
        'IMC': 'Dados insuficientes',
        'Interpretação': 'Preencha seu peso e altura no perfil.',
        'Peso Ideal': 'Dados insuficientes',
      };
    }

    final imc = _calculateIMC(peso, altura);
    final interpretation = _getIMCInterpretation(imc);
    final idealWeight = _calculateIdealWeight(altura);

    return {
      'IMC': imc.toStringAsFixed(2),
      'Interpretação': interpretation,
      'Peso Ideal': idealWeight,
    };
  }
}
