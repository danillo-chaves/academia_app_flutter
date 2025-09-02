import 'package:flutter/material.dart';
import '../controllers/health_metrics_controller.dart';
import '../models/usuario_model.dart';

class HealthMetricsScreen extends StatelessWidget {
  final UsuarioModel usuario;

  const HealthMetricsScreen({super.key, required this.usuario});

  @override
  Widget build(BuildContext context) {
    final controller = HealthMetricsController();
    final metrics = controller.getHealthMetrics(usuario);

    return Scaffold(
      appBar: AppBar(title: const Text('Métricas Corporais')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildMetricCard(
              context,
              'IMC (Índice de Massa Corporal)',
              metrics['IMC']!,
            ),
            const SizedBox(height: 16),
            _buildMetricCard(
              context,
              'Interpretação',
              metrics['Interpretação']!,
            ),
            const SizedBox(height: 16),
            _buildMetricCard(
              context,
              'Peso Ideal (Estimativa)',
              metrics['Peso Ideal']!,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(BuildContext context, String title, String value) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
