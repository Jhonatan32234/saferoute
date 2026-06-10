import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';
import '../models/sensitive_data.dart';

class SecureStorageService {
  static const _storage = FlutterSecureStorage();

  // Keys para almacenamiento seguro
  static const String _tokenKey = 'user_token';
  static const String _userDataKey = 'user_data';
  static const String _sensitiveDataKey = 'sensitive_data';
  static const String _fcmTokenKey = 'fcm_token';

  // Guardar token JWT
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  // Obtener token JWT
  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  // Guardar datos del usuario
  static Future<void> saveUserData(User user) async {
    final userJson = jsonEncode(user.toJson());
    await _storage.write(key: _userDataKey, value: userJson);
  }

  // Obtener datos del usuario
  static Future<User?> getUserData() async {
    final userJson = await _storage.read(key: _userDataKey);
    if (userJson == null) return null;
    return User.fromJson(jsonDecode(userJson));
  }

  // Guardar datos sensibles
  static Future<void> saveSensitiveData(SensitiveData data) async {
    final dataJson = jsonEncode({
      'gps_location': {
        'latitude': data.gpsLocation.latitude,
        'longitude': data.gpsLocation.longitude,
        'speed_kmh': data.gpsLocation.speedKmh,
        'timestamp': data.gpsLocation.timestamp,
        'provider': data.gpsLocation.provider,
      },
      'route_history': {
        'total_routes': data.routeHistory.totalRoutes,
        'total_distance_km': data.routeHistory.totalDistanceKm,
        'last_route': {
          'route_id': data.routeHistory.lastRoute.routeId,
          'origin_lat': data.routeHistory.lastRoute.originLat,
          'origin_lng': data.routeHistory.lastRoute.originLng,
          'origin_address': data.routeHistory.lastRoute.originAddress,
          'dest_lat': data.routeHistory.lastRoute.destLat,
          'dest_lng': data.routeHistory.lastRoute.destLng,
          'dest_address': data.routeHistory.lastRoute.destAddress,
          'distance_km': data.routeHistory.lastRoute.distanceKm,
          'duration_min': data.routeHistory.lastRoute.durationMin,
          'risk_level': data.routeHistory.lastRoute.riskLevel,
          'completed_at': data.routeHistory.lastRoute.completedAt,
        },
        'frequent_routes': data.routeHistory.frequentRoutes.map((route) => {
          'route_id': route.routeId,
          'origin_lat': route.originLat,
          'origin_lng': route.originLng,
          'origin_address': route.originAddress,
          'dest_lat': route.destLat,
          'dest_lng': route.destLng,
          'dest_address': route.destAddress,
          'distance_km': route.distanceKm,
          'duration_min': route.durationMin,
          'risk_level': route.riskLevel,
          'completed_at': route.completedAt,
        }).toList(),
        'timestamp': data.routeHistory.timestamp,
      },
      'stripe_token': data.stripeToken,
      'bank_account': {
        'bank_name': data.bankAccount.bankName,
        'account_number': data.bankAccount.accountNumber,
        'clabe': data.bankAccount.clabe,
        'account_type': data.bankAccount.accountType,
      },
      'last_updated': data.lastUpdated,
    });
    await _storage.write(key: _sensitiveDataKey, value: dataJson);
  }

  // Obtener datos sensibles del almacenamiento local
  static Future<Map<String, dynamic>?> getSensitiveData() async {
    final dataJson = await _storage.read(key: _sensitiveDataKey);
    if (dataJson == null) return null;
    return jsonDecode(dataJson);
  }

  // Guardar token FCM
  static Future<void> saveFCMToken(String token) async {
    await _storage.write(key: _fcmTokenKey, value: token);
  }

  // Obtener token FCM
  static Future<String?> getFCMToken() async {
    return await _storage.read(key: _fcmTokenKey);
  }

  // Eliminar todos los datos sensibles
  static Future<void> deleteAllSensitiveData() async {
    await _storage.delete(key: _sensitiveDataKey);
  }

  // Eliminar todo (para wipe remoto)
  static Future<void> deleteAll() async {
    await _storage.deleteAll();
  }

  // Verificar si hay sesión activa
  static Future<bool> hasActiveSession() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}