import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/theme.dart';

class USBDebugBlockScreen extends StatelessWidget {
  const USBDebugBlockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Mostrar el diálogo de bloqueo inmediatamente
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showBlockingDialog(context);
    });

    return Scaffold(
      backgroundColor: AppTheme.dangerColor,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.usb_off,
                  size: 100,
                  color: Colors.white,
                ),
                const SizedBox(height: 24),
                const Text(
                  '⚠️ DEPURACIÓN USB DETECTADA',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Por políticas de seguridad, SafeRoute no puede ejecutarse '
                      'mientras la Depuración USB esté activada en este dispositivo.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 32),
                const Text(
                  'RASP - Runtime Application Self-Protection',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showBlockingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, // 🔒 No se puede cerrar tocando fuera
      builder: (BuildContext context) {
        return WillPopScope(
          onWillPop: () async => false, // 🔒 Bloquear botón de retroceso
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            backgroundColor: Colors.white,
            title: const Row(
              children: [
                Icon(Icons.security, color: AppTheme.dangerColor, size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Entorno Inseguro Detectado',
                    style: TextStyle(
                      color: AppTheme.dangerColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(),
                  const SizedBox(height: 8),

                  // Explicación del riesgo
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.dangerColor.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppTheme.dangerColor.withOpacity(0.2),
                      ),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '🔍 ¿Qué se detectó?',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'El Depurador USB (ADB) está activo en este dispositivo. '
                              'Esto permite que aplicaciones externas monitoreen, '
                              'intercepten o manipulen los datos de SafeRoute.',
                          style: TextStyle(fontSize: 13, height: 1.4),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Riesgos
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.warningColor.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppTheme.warningColor.withOpacity(0.2),
                      ),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '⚠️ Riesgos de Seguridad',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          '• Interceptación de datos sensibles\n'
                              '• Manipulación de memoria en tiempo real\n'
                              '• Ingeniería inversa del código\n'
                              '• Robo de tokens de autenticación\n'
                              '• Exposición de datos bancarios y GPS',
                          style: TextStyle(fontSize: 13, height: 1.5),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Instrucciones
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.successColor.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppTheme.successColor.withOpacity(0.2),
                      ),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '✅ ¿Cómo Solucionarlo?',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          '1. Ve a Ajustes > Opciones de desarrollador\n'
                              '2. Busca "Depuración USB"\n'
                              '3. DESACTIVA la opción\n'
                              '4. Regresa a SafeRoute',
                          style: TextStyle(fontSize: 13, height: 1.5),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Política de seguridad
                  const Text(
                    'Esta medida de seguridad es parte del sistema RASP '
                        '(Runtime Application Self-Protection) de SafeRoute y '
                        'cumple con las políticas de protección de datos LFPDPPP.',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                      fontStyle: FontStyle.italic,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Cerrar la app de manera limpia
                    SystemNavigator.pop();
                  },
                  icon: const Icon(Icons.exit_to_app),
                  label: const Text('CERRAR APLICACIÓN'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.dangerColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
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