import '../models/user.dart';
import 'api_service.dart';
import 'secure_storage_service.dart';

class AuthService {
  final ApiService _apiService;

  AuthService({
    ApiService? apiService,
  })  : _apiService = apiService ?? ApiService();

  // Registrar nuevo usuario
  Future<Map<String, dynamic>> register(String name, String email, String password) async {
    final result = await _apiService.register(name, email, password);

    if (result['success'] == true) {
      await SecureStorageService.saveToken(result['token']);
      await SecureStorageService.saveUserData(result['user']);
    }

    return result;
  }

  // Iniciar sesión
  Future<Map<String, dynamic>> login(String email, String password) async {
    final result = await _apiService.login(email, password);

    if (result['success'] == true) {
      await SecureStorageService.saveToken(result['token']);
      await SecureStorageService.saveUserData(result['user']);
    }

    return result;
  }

  // Cerrar sesión
  Future<void> logout() async {
    await SecureStorageService.deleteAll();
  }

  // Verificar si hay sesión activa
  Future<bool> isLoggedIn() async {
    return await SecureStorageService.hasActiveSession();
  }

  // Obtener usuario actual
  Future<User?> getCurrentUser() async {
    return await SecureStorageService.getUserData();
  }

  // Obtener token actual
  Future<String?> getToken() async {
    return await SecureStorageService.getToken();
  }
}