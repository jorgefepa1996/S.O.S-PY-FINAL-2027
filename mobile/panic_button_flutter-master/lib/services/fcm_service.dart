import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:developer';
import 'notification_service.dart';
import 'connectivity_service.dart';
import 'home_controller.dart';

class FCMService {
  static final FCMService _instance = FCMService._internal();
  factory FCMService() => _instance;
  FCMService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _messageListenersRegistered = false;
  StreamSubscription<String>? _tokenRefreshSubscription;

  Future<void> initialize() async {
    // 1. Solicitar permisos
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      log('User granted permission');
    }

    // 2. Actualizar Token y registrar listeners una sola vez aunque la
    // sesión biométrica/login vuelva a inicializar FCM.
    await updateTokenInFirestore();
    onTokenRefresh();
    if (_messageListenersRegistered) return;
    _messageListenersRegistered = true;

    // 3. Manejar mensajes en primer plano (Foreground)
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      log('FCM Foreground Message: ${message.data}');

      final data = message.data;
      final emergencyId = data['emergencyId'];
      final type = data['type'];
      
      // DE-DUPLICACIÓN: Si tenemos un socket activo y es el mismo emergencyId,
      // el socket ya habrá actualizado la UI y vibrado.
      if (HomeController().isActivated && 
          HomeController().currentEmergencyId == emergencyId &&
          type != 'emergency_finalization_request') {
        log('📢 Skip FCM notification: Already handled by Socket/HomeController');
        return;
      }

      if (message.notification != null || data.isNotEmpty) {
        // ID determinista basado en el ID de emergencia para colapsar duplicados
        final notificationId = emergencyId?.hashCode ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;

        NotificationService().showNotification(
          id: notificationId,
          title: message.notification?.title ?? _getTitleForType(type),
          body: message.notification?.body ?? _getBodyForData(data),
          payload: emergencyId,
        );
      }

      // Procesar datos si es necesario (ej: finalización)
      if (data.isNotEmpty) {
        ConnectivityService().handleExternalMessage(data);
      }
    });

    // 4. Manejar apertura de app
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (message.data.isNotEmpty) {
        ConnectivityService().handleExternalMessage(message.data);
      }
    });

    // 5. Mensaje Inicial
    RemoteMessage? initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null && initialMessage.data.isNotEmpty) {
      ConnectivityService().handleExternalMessage(initialMessage.data);
    }
  }

  String _getTitleForType(String? type) {
    switch (type) {
      case 'emergency_status_update': return 'ACTUALIZACIÓN DE ESTADO';
      case 'emergency_finalization_request': return '¿FINALIZAR ALERTA?';
      case 'dashboard_response': return 'MENSAJE DEL OPERADOR';
      default: return 'NOTIFICACIÓN DE SEGURIDAD';
    }
  }

  String _getBodyForData(Map<String, dynamic> data) {
    return data['message'] ?? data['body'] ?? 'Pulse para ver detalles';
  }

  Future<bool> unregisterCurrentUserToken() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return true;

    await _tokenRefreshSubscription?.cancel();
    _tokenRefreshSubscription = null;

    var removedFromFirestore = false;
    var deletedFromMessaging = false;
    try {
      await _firestore.collection('users').doc(user.uid).set({
        'fcmToken': FieldValue.delete(),
        'lastTokenUpdate': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      removedFromFirestore = true;
    } catch (error) {
      log('No se pudo retirar el token FCM de Firestore: $error');
    }

    try {
      await _fcm.deleteToken();
      deletedFromMessaging = true;
    } catch (error) {
      log('No se pudo invalidar el token FCM local: $error');
    }

    final revoked = removedFromFirestore || deletedFromMessaging;
    if (!revoked) onTokenRefresh();
    return revoked;
  }

  Future<void> updateTokenInFirestore() async {
    try {
      String? token = await _fcm.getToken();
      final user = FirebaseAuth.instance.currentUser;

      if (token != null && user != null) {
        await _firestore.collection('users').doc(user.uid).set({
          'fcmToken': token,
          'lastTokenUpdate': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        log("FCM Token sincronizado");
      }
    } catch (e) {
      log("Error FCM Token: $e");
    }
  }

  void onTokenRefresh() {
    if (_tokenRefreshSubscription != null) return;
    _tokenRefreshSubscription = _fcm.onTokenRefresh.listen((newToken) async {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || newToken.isEmpty) return;
      try {
        await _firestore.collection('users').doc(user.uid).set({
          'fcmToken': newToken,
          'lastTokenUpdate': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        log('FCM token renovado y sincronizado');
      } catch (error) {
        log('No se pudo sincronizar el token FCM renovado: $error');
      }
    });
  }
}
