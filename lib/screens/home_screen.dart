import 'dart:async';
import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../models/user.dart';
import '../models/sensitive_data.dart';
import '../services/api_service.dart';
import '../services/secure_storage_service.dart';
import '../services/fcm_service.dart';
import 'login_screen.dart';
import 'sensitive_data_screen.dart';

class HomeScreen extends StatefulWidget {
  final User user;

  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _apiService = ApiService();
  SensitiveData? _sensitiveData;
  bool _isLoadingData = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _setupRemoteWipeHandler();
    _loadSensitiveData();
  }

  void _setupRemoteWipeHandler() {
    FCMService().onRemoteWipe = () async {
      await SecureStorageService.deleteAll();
      if (mounted) {
        _forceLogout();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🚨 ALERTA DE SEGURIDAD: Datos eliminados remotamente'),
            backgroundColor: AppTheme.dangerColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    };
  }

  // En el método _fetchFromServer o después de cargar datos
  Future<void> _registerFCMToken() async {
    try {
      final fcmToken = await SecureStorageService.getFCMToken();
      final token = await SecureStorageService.getToken();

      if (fcmToken != null && token != null) {
        final apiService = ApiService();
        await apiService.registerFCMToken(token, fcmToken);
        debugPrint("📱 Token FCM registrado en el servidor");
      }
    } catch (e) {
      debugPrint("❌ Error registrando token FCM: $e");
    }
  }

  Future<void> _loadSensitiveData() async {
    setState(() {
      _isLoadingData = true;
      _errorMessage = null;
    });

    try {
      // Primero intentar cargar del almacenamiento local
      final localData = await SecureStorageService.getSensitiveData();
      if (localData != null) {
        setState(() {
          _sensitiveData = SensitiveData.fromJson(localData);
          _isLoadingData = false;
        });
        return;
      }

      // Si no hay datos locales, obtener del servidor
      await _fetchFromServer();
    } catch (e) {
      setState(() {
        _errorMessage = 'Error al cargar datos: ${e.toString()}';
        _isLoadingData = false;
      });
    }
  }

  Future<void> _fetchFromServer() async {
    final token = await SecureStorageService.getToken();
    if (token == null) {
      _forceLogout();
      return;
    }

    // Obtener datos sensibles
    final result = await _apiService.getSensitiveData(token);

    if (!mounted) return;

    if (result['success'] == true) {
      final data = result['data'] as SensitiveData;
      await SecureStorageService.saveSensitiveData(data);
      setState(() {
        _sensitiveData = data;
        _errorMessage = null;
      });

      _registerDeviceForRemoteWipe(token);

    } else {
      setState(() {
        _errorMessage = result['error'];
      });
    }

    setState(() => _isLoadingData = false);
  }

  Future<void> _registerDeviceForRemoteWipe(String authToken) async {
    try {
      // Obtener el token FCM del dispositivo
      final fcmToken = FCMService().token;

      if (fcmToken != null) {
        debugPrint("📱 Registrando dispositivo para borrado remoto...");
        debugPrint("📱 FCM Token: $fcmToken");

        final success = await _apiService.registerFCMToken(authToken, fcmToken);

        if (success) {
          debugPrint("✅ Dispositivo registrado para borrado remoto");
        } else {
          debugPrint("❌ Error al registrar dispositivo");
        }
      } else {
        debugPrint("⚠️ No se pudo obtener el token FCM");
      }
    } catch (e) {
      debugPrint("❌ Error registrando FCM: $e");
    }
  }

  Future<void> _refreshData() async {
    final token = await SecureStorageService.getToken();
    if (token == null) {
      _forceLogout();
      return;
    }

    setState(() => _isLoadingData = true);

    final result = await _apiService.refreshSensitiveData(token);

    if (!mounted) return;

    if (result['success'] == true) {
      final data = result['data'] as SensitiveData;
      await SecureStorageService.saveSensitiveData(data);
      setState(() {
        _sensitiveData = data;
        _errorMessage = null;
      });
      _showSnackBar('Datos actualizados correctamente', isError: false);
    } else {
      _showSnackBar(result['error'] ?? 'Error al refrescar');
    }

    setState(() => _isLoadingData = false);
  }

  Future<void> _logout() async {
    await SecureStorageService.deleteAll();
    _forceLogout();
  }

  void _forceLogout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
    );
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('SafeRoute'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
            tooltip: 'Refrescar datos',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Cerrar sesión',
          ),
        ],
      ),
      body: _isLoadingData
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: AppTheme.dangerColor),
              const SizedBox(height: 16),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchFromServer,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      )
          : _buildContent(),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tarjeta de perfil
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: AppTheme.primaryColor,
                    child: Icon(Icons.person, size: 36, color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.user.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          widget.user.email,
                          style: TextStyle(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Tarjeta de estado de seguridad
          Card(
            color: AppTheme.successColor.withOpacity(0.1),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.verified_user, color: AppTheme.successColor),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Tus datos están protegidos y pueden ser eliminados remotamente en caso de riesgo.',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Resumen de datos sensibles
          const Text(
            'Datos Sensibles Almacenados',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          if (_sensitiveData != null) ...[
            _buildDataCard(
              icon: Icons.location_on,
              title: 'Ubicación GPS',
              subtitle: '${_sensitiveData!.gpsLocation.latitude.toStringAsFixed(4)}, ${_sensitiveData!.gpsLocation.longitude.toStringAsFixed(4)}',
              trailing: '${_sensitiveData!.gpsLocation.speedKmh.toStringAsFixed(1)} km/h',
              color: Colors.blue,
            ),
    // En _buildContent(), reemplazar la tarjeta EAR por:
    _buildDataCard(
    icon: Icons.route,
    title: 'Historial de Rutas',
    subtitle: '${_sensitiveData!.routeHistory.totalRoutes} rutas | ${_sensitiveData!.routeHistory.totalDistanceKm.toStringAsFixed(0)} km totales',
    trailing: _sensitiveData!.routeHistory.lastRoute.riskLevel == 'Alto' ? '⚠️ Última: Riesgo ${_sensitiveData!.routeHistory.lastRoute.riskLevel}' : '✅ Última: Riesgo ${_sensitiveData!.routeHistory.lastRoute.riskLevel}',
    color: _sensitiveData!.routeHistory.lastRoute.riskLevel == 'Alto' ? AppTheme.warningColor : AppTheme.successColor,
    ),
            _buildDataCard(
              icon: Icons.credit_card,
              title: 'Token de Pago (Stripe)',
              subtitle: _sensitiveData!.stripeToken,
              trailing: '🔒',
              color: Colors.purple,
            ),
            _buildDataCard(
              icon: Icons.account_balance,
              title: 'Cuenta Bancaria',
              subtitle: '${_sensitiveData!.bankAccount.bankName} - ${_sensitiveData!.bankAccount.accountNumber}',
              trailing: _sensitiveData!.bankAccount.accountType,
              color: Colors.teal,
            ),
          ],

          const SizedBox(height: 24),

          // Botón para ver detalles completos
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                if (_sensitiveData != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SensitiveDataScreen(
                        sensitiveData: _sensitiveData!,
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.security),
              label: const Text('Ver Datos Sensibles Completos'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String trailing,
    required Color color,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(trailing, style: TextStyle(color: color, fontSize: 12)),
        ),
      ),
    );
  }
}