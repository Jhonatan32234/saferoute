import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:saferoute/services/usb_debug_service.dart';
import '../config/theme.dart';
import '../services/auth_service.dart';
import '../services/fcm_service.dart';
import '../widgets/fake_gps_screen.dart';
import '../widgets/countdown_banner.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const platform = MethodChannel('com.example.seguridad/gps');
  final _authService = AuthService();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isChecking = true;
  bool _isFakeGpsDetected = false;
  String _culpableInfo = "";
  bool _isLogin = true;
  bool _isLoading = false;

  Timer? _inactivityTimer;
  Timer? _countdownTimer;
  int _secondsRemaining = 10;
  bool _isCountingDown = false;

  @override
  void initState() {
    super.initState();
    // Iniciamos la verificación después del primer frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _iniciarFlujoSeguridad();
    });
  }

  @override
  void dispose() {
    _stopTimers();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Nuevo método para secuenciar los permisos
  Future<void> _iniciarFlujoSeguridad() async {
    // 1. Primero Ubicación (Crítico para el login)
    await _verificarEntornoSeguro();
    
    // 2. Si todo está bien, inicializamos FCM (Notificaciones)
    // Esto evita el conflicto de diálogos de permisos
    if (!_isFakeGpsDetected) {
      try {
        await FCMService().initialize();
      } catch (e) {
        debugPrint("Error al inicializar FCM: $e");
      }
    }
  }

  Future<void> _verificarEntornoSeguro() async {
    if (!mounted) return;
    setState(() => _isChecking = true);

    // 🆕 1. Verificar Depuración USB PRIMERO
    final isUSBDebug = await USBDebugService().isUSBDebuggingEnabled();

    if (isUSBDebug) {
      setState(() {
        _isFakeGpsDetected = true;
        _culpableInfo = "Depuración USB activada - Riesgo de interceptación de datos";
        _isChecking = false;
      });
      return;
    }

    // 2. Verificar Fake GPS (existente)
    var status = await Permission.location.status;
    if (status.isDenied) status = await Permission.location.request();

    if (status.isGranted) {
      try {
        final String res = await platform.invokeMethod('checkFakeGPS');
        setState(() {
          _isFakeGpsDetected = res != "CLEAN";
          _culpableInfo = res;
          _isChecking = false;
          if (!_isFakeGpsDetected) _resetInactivity();
        });
      } catch (e) {
        setState(() {
          _isFakeGpsDetected = true;
          _culpableInfo = "Error de auditoría: ${e.toString()}";
          _isChecking = false;
        });
      }
    } else {
      setState(() {
        _isFakeGpsDetected = true;
        _culpableInfo = "Se requieren permisos de ubicación";
        _isChecking = false;
      });
    }
  }

  void _stopTimers() {
    _inactivityTimer?.cancel();
    _countdownTimer?.cancel();
  }

  void _resetInactivity() {
    if (_isChecking || _isFakeGpsDetected) return;
    if (_isCountingDown) setState(() => _isCountingDown = false);
    _stopTimers();
    _inactivityTimer = Timer(const Duration(seconds: 30), () {
      setState(() {
        _isCountingDown = true;
        _secondsRemaining = 10;
      });
      _startCountdown();
    });
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;
        } else {
          _stopTimers();
          _cerrarSesionYSaltar();
        }
      });
    });
  }

  Future<void> _cerrarSesionYSaltar() async {
    await _authService.logout();
    if (mounted) {
      SystemNavigator.pop();
    }
  }

  Future<void> _handleAuth() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      Map<String, dynamic> result;

      if (_isLogin) {
        result = await _authService.login(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );
      } else {
        result = await _authService.register(
          _nameController.text.trim(),
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );
      }

      if (!mounted) return;

      if (result['success'] == true) {
        _stopTimers();

        if (_isLogin) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => HomeScreen(user: result['user']),
            ),
          );
        } else {
          setState(() {
            _isLogin = true;
            _nameController.clear();
          });
          _showSnackBar('Registro exitoso, inicia sesión', isError: false);
        }
      } else {
        _showSnackBar(result['error'] ?? 'Error desconocido');
      }
    } catch (e) {
      _showSnackBar('Error de conexión: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppTheme.dangerColor : AppTheme.successColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Verificando entorno seguro...', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('Esto puede tomar unos segundos', style: TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        ),
      );
    }

    if (_isFakeGpsDetected) {
      return FakeGPSScreen(
        culpableInfo: _culpableInfo,
        onRetry: _iniciarFlujoSeguridad, // Ahora reintenta todo el flujo
      );
    }

    return Listener(
      onPointerDown: (_) => _resetInactivity(),
      child: Scaffold(
        body: Stack(
          children: [
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(
                          Icons.shield_outlined,
                          size: 80,
                          color: AppTheme.primaryColor,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'SafeRoute',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Sistema inteligente de prevención de accidentes',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 32),

                        if (!_isLogin) ...[
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Nombre completo',
                              prefixIcon: Icon(Icons.person_outline),
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) {
                              if (!_isLogin && (value == null || value.isEmpty)) {
                                return 'Ingresa tu nombre';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                        ],

                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Correo electrónico',
                            prefixIcon: Icon(Icons.email_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Ingresa tu correo';
                            }
                            if (!value.contains('@')) {
                              return 'Ingresa un correo válido';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Contraseña',
                            prefixIcon: Icon(Icons.lock_outline),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Ingresa tu contraseña';
                            }
                            if (value.length < 6) {
                              return 'Mínimo 6 caracteres';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),

                        ElevatedButton(
                          onPressed: _isLoading ? null : _handleAuth,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: Colors.white,
                          ),
                          child: _isLoading
                              ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                              : Text(
                            _isLogin ? 'Iniciar Sesión' : 'Crear Cuenta',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                        const SizedBox(height: 16),

                        TextButton(
                          onPressed: () {
                            setState(() {
                              _isLogin = !_isLogin;
                            });
                          },
                          child: Text(
                            _isLogin
                                ? '¿No tienes cuenta? Regístrate'
                                : '¿Ya tienes cuenta? Inicia sesión',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            if (_isCountingDown)
              CountdownBanner(
                secondsRemaining: _secondsRemaining,
                onCancel: () {
                  _stopTimers();
                  _resetInactivity();
                },
              ),
          ],
        ),
      ),
    );
  }
}