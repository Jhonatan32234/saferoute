import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class USBDebugService {
  static const _channel = MethodChannel('com.example.seguridad/usb_debug');

  // Singleton
  static final USBDebugService _instance = USBDebugService._internal();
  factory USBDebugService() => _instance;
  USBDebugService._internal();

  /// Verifica si la Depuración USB está activada
  ///
  /// Retorna true si:
  /// - Estamos en modo release Y la depuración USB está activada
  ///
  /// Retorna false si:
  /// - Estamos en modo debug (kDebugMode = true)
  /// - Estamos en modo release Y la depuración USB NO está activada
  Future<bool> isUSBDebuggingEnabled() async {
    try {
      // 🔑 EXCEPCIÓN DE DESARROLLO
      // Si estamos en modo debug, NUNCA bloquear
      if (kDebugMode) {
        debugPrint('🔧 Modo desarrollo: Verificación USB Debug omitida');
        return false;
      }

      // Consultar estado real desde el código nativo
      final bool result = await _channel.invokeMethod('checkUSBDebugging');

      debugPrint('🔍 Verificación USB Debug: ${result ? "ACTIVADA ⚠️" : "Desactivada ✅"}');

      return result;
    } on PlatformException catch (e) {
      debugPrint('❌ Error al verificar USB Debug: $e');
      // En caso de error, por seguridad retornamos true (mejor prevenir)
      return true;
    } catch (e) {
      debugPrint('❌ Error inesperado: $e');
      return true;
    }
  }

  /// Obtiene información detallada del estado de seguridad del dispositivo
  Future<Map<String, dynamic>> getSecurityStatus() async {
    final isUSBDebug = await isUSBDebuggingEnabled();

    return {
      'usb_debugging': isUSBDebug,
      'is_secure': !isUSBDebug,
      'timestamp': DateTime.now().toIso8601String(),
      'build_mode': kDebugMode ? 'debug' : 'release',
    };
  }
}
