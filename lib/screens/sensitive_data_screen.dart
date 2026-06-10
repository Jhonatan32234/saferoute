import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../models/sensitive_data.dart';

class SensitiveDataScreen extends StatelessWidget {
  final SensitiveData sensitiveData;

  const SensitiveDataScreen({super.key, required this.sensitiveData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Datos Sensibles'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Alerta de clasificación
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.dangerColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.dangerColor.withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning_amber, color: AppTheme.dangerColor),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'ULTRA-CONFIDENCIAL: Estos datos están clasificados como información sensible según el reporte de SafeRoute',
                      style: TextStyle(
                        color: AppTheme.dangerColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Sección GPS
            _buildSection(
              title: '📍 Ubicación GPS (Tiempo Real)',
              classification: 'Ultra-confidencial',
              risk: 'Crítico',
              children: [
                _buildDetailRow('Latitud', sensitiveData.gpsLocation.latitude.toStringAsFixed(6)),
                _buildDetailRow('Longitud', sensitiveData.gpsLocation.longitude.toStringAsFixed(6)),
                _buildDetailRow('Velocidad', '${sensitiveData.gpsLocation.speedKmh.toStringAsFixed(2)} km/h'),
                _buildDetailRow('Proveedor', sensitiveData.gpsLocation.provider),
                _buildDetailRow('Timestamp', sensitiveData.gpsLocation.timestamp),
              ],
            ),
            const SizedBox(height: 16),

            // Sección EAR
            // Reemplazar la sección EAR por:
// Sección Historial de Rutas
            _buildSection(
              title: '🗺️ Historial de Rutas Recorridas',
              classification: 'Confidencial',
              risk: 'Alto',
              children: [
                _buildDetailRow('Total Rutas', sensitiveData.routeHistory.totalRoutes.toString()),
                _buildDetailRow('Distancia Total', '${sensitiveData.routeHistory.totalDistanceKm.toStringAsFixed(1)} km'),
                const SizedBox(height: 12),
                const Text('📌 Última Ruta:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                _buildDetailRow('Origen', sensitiveData.routeHistory.lastRoute.originAddress),
                _buildDetailRow('Destino', sensitiveData.routeHistory.lastRoute.destAddress),
                _buildDetailRow('Distancia', '${sensitiveData.routeHistory.lastRoute.distanceKm} km'),
                _buildDetailRow('Duración', '${sensitiveData.routeHistory.lastRoute.durationMin} min'),
                _buildDetailRow('Nivel de Riesgo', '⚠️ ${sensitiveData.routeHistory.lastRoute.riskLevel}'),
                _buildDetailRow('Completada', sensitiveData.routeHistory.lastRoute.completedAt),
                const SizedBox(height: 12),
                const Text('🔄 Rutas Frecuentes:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                ...sensitiveData.routeHistory.frequentRoutes.map((route) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${route.originAddress} → ${route.destAddress}',
                            style: const TextStyle(fontWeight: FontWeight.w500)),
                        const SizedBox(height: 4),
                        Text('${route.distanceKm} km | ${route.durationMin} min | Riesgo: ${route.riskLevel}',
                            style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                      ],
                    ),
                  ),
                )),
                _buildDetailRow('Timestamp', sensitiveData.routeHistory.timestamp),
              ],
            ),
            const SizedBox(height: 16),

            // Sección Stripe
            _buildSection(
              title: '💳 Token de Pago (Stripe)',
              classification: 'Ultra-confidencial',
              risk: 'Crítico',
              children: [
                _buildDetailRow('Token', sensitiveData.stripeToken),
              ],
            ),
            const SizedBox(height: 16),

            // Sección Banco
            _buildSection(
              title: '🏦 Datos Bancarios',
              classification: 'Confidencial',
              risk: 'Alto',
              children: [
                _buildDetailRow('Banco', sensitiveData.bankAccount.bankName),
                _buildDetailRow('Número de Cuenta', sensitiveData.bankAccount.accountNumber),
                _buildDetailRow('CLABE', sensitiveData.bankAccount.clabe),
                _buildDetailRow('Tipo de Cuenta', sensitiveData.bankAccount.accountType),
              ],
            ),
            const SizedBox(height: 16),

            // Última actualización
            Center(
              child: Text(
                'Última actualización: ${sensitiveData.lastUpdated}',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required String classification,
    required String risk,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildBadge('Clasificación: $classification', AppTheme.dangerColor),
                const SizedBox(width: 8),
                _buildBadge('Riesgo: $risk', AppTheme.warningColor),
              ],
            ),
            const Divider(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}