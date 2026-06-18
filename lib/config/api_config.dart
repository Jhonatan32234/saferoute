class ApiConfig {
  static const String baseUrl = 'https://b77a-187-244-112-178.ngrok-free.app'; // Para emulador Android

  static const String authRegister = '/api/auth/register';
  static const String authLogin = '/api/auth/login';
  static const String sensitiveData = '/api/sensitive-data';
  static const String sensitiveDataRefresh = '/api/sensitive-data/refresh';
  static const String sensitiveDataDelete = '/api/sensitive-data/delete';
  static const String stats = '/api/stats';

  static const Duration timeout = Duration(seconds: 30);
}