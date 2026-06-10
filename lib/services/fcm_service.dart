import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'secure_storage_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();

  debugPrint("📨 SafeRoute BG: Mensaje recibido - ${message.data}");

  if (message.data['action'] == 'delete_sensitive_data') {
    await SecureStorageService.deleteAll();
    debugPrint("🔒 SafeRoute BG: Datos sensibles eliminados remotamente");
  }
}

class FCMService {
  static final FCMService _instance = FCMService._internal();
  factory FCMService() => _instance;
  FCMService._internal();

  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<String>? _tokenRefreshSubscription;

  Function? onRemoteWipe;
  Function(String)? onTokenRefresh;

  String? _fcmToken;

  Future<void> initialize() async {
    try {
      final messaging = FirebaseMessaging.instance;

      NotificationSettings settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        criticalAlert: true,
        provisional: false,
      );

      debugPrint('📱 Permisos FCM: ${settings.authorizationStatus}');

      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {

        await _getAndSaveToken(messaging);

        _tokenRefreshSubscription = messaging.onTokenRefresh.listen((newToken) async {
          await SecureStorageService.saveFCMToken(newToken);
          _fcmToken = newToken;
          debugPrint("🔄 FCM Token actualizado: $newToken");
          onTokenRefresh?.call(newToken);
        });

        _foregroundSubscription = FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
        FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationOpened);

        final initialMessage = await messaging.getInitialMessage();
        if (initialMessage != null) {
          _handleNotificationOpened(initialMessage);
        }

        await messaging.setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );

        debugPrint("✅ FCM Service inicializado correctamente");
      }
    } catch (e) {
      debugPrint("❌ Error inicializando FCM: $e");
    }
  }

  Future<void> _getAndSaveToken(FirebaseMessaging messaging) async {
    try {
      final token = await messaging.getToken(); // Variable local
      _fcmToken = token;
      if (token != null) {
        await SecureStorageService.saveFCMToken(token); // Ahora 'token' es String, no String?
        debugPrint("📱 FCM Token obtenido: $token");
      }
    } catch (e) {
      debugPrint("❌ Error obteniendo token FCM: $e");
    }
  }

  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint("📨 FCM Primer Plano: ${message.notification?.title}");
    if (message.data['action'] == 'delete_sensitive_data') {
      onRemoteWipe?.call();
    }
  }

  void _handleNotificationOpened(RemoteMessage message) {
    if (message.data['action'] == 'delete_sensitive_data') {
      onRemoteWipe?.call();
    }
  }

  String? get token => _fcmToken;

  Future<String?> refreshToken() async {
    try {
      await FirebaseMessaging.instance.deleteToken();
      final newToken = await FirebaseMessaging.instance.getToken(); // Variable local
      _fcmToken = newToken;
      if (newToken != null) {
        await SecureStorageService.saveFCMToken(newToken);
      }
      return _fcmToken;
    } catch (e) {
      debugPrint("❌ Error refrescando token: $e");
      return null;
    }
  }

  void dispose() {
    _foregroundSubscription?.cancel();
    _tokenRefreshSubscription?.cancel();
  }
}
