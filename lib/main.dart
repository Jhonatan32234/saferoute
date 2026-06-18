import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'config/theme.dart';
import 'services/fcm_service.dart';
import 'services/usb_debug_service.dart';
import 'screens/login_screen.dart';
import 'widgets/fake_gps_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Firebase
  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    debugPrint("✅ Firebase inicializado correctamente");
  } catch (e) {
    debugPrint("❌ Error inicializando Firebase: $e");
  }

  runApp(const SafeRouteApp());
}

class SafeRouteApp extends StatefulWidget {
  const SafeRouteApp({super.key});

  @override
  State<SafeRouteApp> createState() => _SafeRouteAppState();
}

class _SafeRouteAppState extends State<SafeRouteApp> {
  bool _isCheckingSecurity = true;
  bool _isUSBDebugDetected = false;

  @override
  void initState() {
    super.initState();
    _performSecurityChecks();
  }

  /// 🔐 Verificación temprana de seguridad (RASP)
  Future<void> _performSecurityChecks() async {
    debugPrint('🔐 Iniciando verificaciones de seguridad RASP...');

    // 1. Verificar Depuración USB (NUEVO)
    final usbDebug = await USBDebugService().isUSBDebuggingEnabled();

    if (usbDebug) {
      debugPrint('🚨 ALERTA: Depuración USB detectada en entorno de producción');
      setState(() {
        _isUSBDebugDetected = true;
        _isCheckingSecurity = false;
      });
      return;
    }

    // 2. Inicializar FCM Service
    await FCMService().initialize();

    debugPrint('✅ Todas las verificaciones de seguridad pasaron');
    setState(() {
      _isCheckingSecurity = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SafeRoute',
      theme: AppTheme.lightTheme,
      home: _buildHome(),
    );
  }

  Widget _buildHome() {
    // Pantalla de carga mientras se verifican medidas de seguridad
    if (_isCheckingSecurity) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Verificando entorno seguro...'),
              SizedBox(height: 8),
              Text(
                'RASP - Runtime Application Self-Protection',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    // Si se detecta Depuración USB, mostrar pantalla de bloqueo
    if (_isUSBDebugDetected) {
      return FakeGPSScreen(
        culpableInfo: 'Depuración USB detectada',
        onRetry: () {
          _performSecurityChecks();
        },
      );
    }

    // Entorno seguro, mostrar login
    return const LoginScreen();
  }
}