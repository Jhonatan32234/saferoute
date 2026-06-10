import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/user.dart';
import '../models/sensitive_data.dart';

class ApiService {
  final String baseUrl;

  ApiService({this.baseUrl = ApiConfig.baseUrl});

  // Headers base
  Map<String, String> _headers({String? token}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // Registro de usuario
  Future<Map<String, dynamic>> register(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl${ApiConfig.authRegister}'),
        headers: _headers(),
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
        }),
      ).timeout(ApiConfig.timeout);

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {
          'success': true,
          'token': data['data']['token'],
          'user': User.fromJson(data['data']['user']),
        };
      } else {
        return {
          'success': false,
          'error': data['error'] ?? 'Error al registrar usuario',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error de conexión: ${e.toString()}',
      };
    }
  }

  // Login
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl${ApiConfig.authLogin}'),
        headers: _headers(),
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      ).timeout(ApiConfig.timeout);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'token': data['data']['token'],
          'user': User.fromJson(data['data']['user']),
        };
      } else {
        return {
          'success': false,
          'error': data['error'] ?? 'Credenciales inválidas',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error de conexión: ${e.toString()}',
      };
    }
  }

  // Obtener datos sensibles
  Future<Map<String, dynamic>> getSensitiveData(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl${ApiConfig.sensitiveData}'),
        headers: _headers(token: token),
      ).timeout(ApiConfig.timeout);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': SensitiveData.fromJson(data['data']),
        };
      } else {
        return {
          'success': false,
          'error': data['error'] ?? 'Error al obtener datos',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error de conexión: ${e.toString()}',
      };
    }
  }

  // Refrescar datos sensibles
  Future<Map<String, dynamic>> refreshSensitiveData(String token) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl${ApiConfig.sensitiveDataRefresh}'),
        headers: _headers(token: token),
      ).timeout(ApiConfig.timeout);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': SensitiveData.fromJson(data['data']),
        };
      } else {
        return {
          'success': false,
          'error': data['error'] ?? 'Error al refrescar datos',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error de conexión: ${e.toString()}',
      };
    }
  }

  // Registrar token FCM
  Future<bool> registerFCMToken(String authToken, String fcmToken) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/fcm/register'),
        headers: _headers(token: authToken),
        body: jsonEncode({
          'fcm_token': fcmToken,
          'device': 'android',
        }),
      ).timeout(ApiConfig.timeout);

      return response.statusCode == 200;
    } catch (e) {
      print("Error registrando FCM: $e");
      return false;
    }
  }

  // Eliminar datos sensibles (no usado directamente, se hace por FCM)
  Future<bool> deleteSensitiveData(String token) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl${ApiConfig.sensitiveDataDelete}'),
        headers: _headers(token: token),
      ).timeout(ApiConfig.timeout);

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}

