import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/theme.dart';

class FakeGPSScreen extends StatelessWidget {
  final String culpableInfo;
  final VoidCallback onRetry;

  const FakeGPSScreen({
    super.key,
    required this.culpableInfo,
    required this.onRetry,
  });

  // Detectar si es por USB Debug o Fake GPS
  bool get _isUSBDebug => culpableInfo.contains('Depuración USB');

  @override
  Widget build(BuildContext context) {
    // Si es por USB Debug, mostrar el AlertDialog persistente
    if (_isUSBDebug) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showUSBDebugDialog(context);
      });
    }

    return Scaffold(
      backgroundColor: AppTheme.dangerColor,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _isUSBDebug ? Icons.usb_off : Icons.gpp_bad,
                  size: 100,
                  color: Colors.white,
                ),
                const SizedBox(height: 24),
                Text(
                  _isUSBDebug ? '⚠️ ENTORNO DE DESARROLLO DETECTADO' : '⚠️ ENTORNO NO SEGURO',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _isUSBDebug
                      ? 'La Depuración USB está activada. Esto permite que herramientas '
                          'externas intercepten datos sensibles de SafeRoute.'
                      : 'Se ha detectado el uso de GPS falso o simulado. '
                          'Por seguridad, SafeRoute no puede ejecutarse en este entorno.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 24),
                if (!_isUSBDebug) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Detalle: $culpableInfo',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar Verificación'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.dangerColor,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showUSBDebugDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return PopScope(
          canPop: false,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Row(
              children: [
                Icon(Icons.security, color: AppTheme.dangerColor, size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Depuración USB Detectada',
                    style: TextStyle(
                      color: AppTheme.dangerColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            content: const SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SafeRoute ha detectado que la Depuración USB está activada '
                    'en este dispositivo. Esto representa un riesgo de seguridad.',
                    style: TextStyle(fontSize: 14, height: 1.4),
                  ),
                  SizedBox(height: 12),
                  Text('• Interceptación de datos sensibles'),
                  Text('• Manipulación de memoria'),
                  SizedBox(height: 16),
                  Text(
                    'Para continuar, desactiva la "Depuración USB" en los Ajustes de Desarrollador y reinicia la app.',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => SystemNavigator.pop(),
                  icon: const Icon(Icons.exit_to_app),
                  label: const Text('CERRAR APLICACIÓN'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.dangerColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
