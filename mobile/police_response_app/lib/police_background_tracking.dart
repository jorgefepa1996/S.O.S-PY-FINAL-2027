import 'dart:async';
import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'police_http_transport.dart';
import 'police_server_config.dart';

class PoliceBackgroundTracking {
  static const String channelId = 'sospy_police_patrol_location';
  static const String alertChannelId = 'sospy_police_alerts';
  static const int notificationId = 814;

  static Future<void> initialize() async {
    const channel = AndroidNotificationChannel(
      channelId,
      'Seguimiento de patrullaje S.O.S.PY',
      description: 'Indica que el móvil comparte su ubicación con el centro de monitoreo durante el servicio.',
      importance: Importance.low,
    );
    const alertChannel = AndroidNotificationChannel(
      alertChannelId,
      'Alertas operativas S.O.S.PY',
      description: 'Avisos de nuevas asignaciones del centro de monitoreo.',
      importance: Importance.high,
    );
    final notifications = FlutterLocalNotificationsPlugin();
    await notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
    await notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(alertChannel);

    await FlutterBackgroundService().configure(
      androidConfiguration: AndroidConfiguration(
        onStart: policeTrackingServiceOnStart,
        autoStart: false,
        isForegroundMode: true,
        notificationChannelId: channelId,
        initialNotificationTitle: 'S.O.S-PY · Patrullaje 911',
        initialNotificationContent: 'Preparando seguimiento autorizado…',
        foregroundServiceNotificationId: notificationId,
      ),
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: policeTrackingServiceOnStart,
        onBackground: policeTrackingIosBackground,
      ),
    );
  }

  static Future<bool> start(String baseUrl, {required String uid}) async {
    final trustedUri = PoliceServerConfig.validate(
      baseUrl,
      const String.fromEnvironment('POLICE_API_ALLOWED_HOSTS'),
    );
    if (trustedUri == null) return false;
    final service = FlutterBackgroundService();
    if (!await service.isRunning()) {
      final ready = Completer<void>();
      final subscription = service.on('policeTrackingReady').listen((_) { if (!ready.isCompleted) ready.complete(); });
      final started = await service.startService();
      if (!started) { await subscription.cancel(); return false; }
      try { await ready.future.timeout(const Duration(seconds: 8)); } catch (_) { await subscription.cancel(); return false; }
      await subscription.cancel();
    }
    service.invoke('startPoliceTracking', {'baseUrl': trustedUri.origin, 'uid': uid});
    return true;
  }

  static Future<void> stop() async {
    final service = FlutterBackgroundService();
    if (await service.isRunning()) {
      service.invoke('stopPoliceTracking');
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
  }

  static Future<bool> isRunning() => FlutterBackgroundService().isRunning();
}

@pragma('vm:entry-point')
Future<bool> policeTrackingIosBackground(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  return true;
}

@pragma('vm:entry-point')
void policeTrackingServiceOnStart(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Firebase may already be initialized in this isolate.
  }

  Timer? timer;
  String? baseUrl;
  String? expectedUid;
  bool sending = false;
  StreamSubscription<User?>? authSubscription;

  Future<void> stopForIdentityChange() async {
    timer?.cancel();
    timer = null;
    final subscription = authSubscription;
    authSubscription = null;
    await subscription?.cancel();
    service.stopSelf();
  }

  authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
    if (expectedUid != null && user?.uid != expectedUid) {
      stopForIdentityChange();
    }
  });

  Future<void> sendPosition() async {
    if (sending || baseUrl == null) return;
    sending = true;
    try {
      final user = FirebaseAuth.instance.currentUser ?? await FirebaseAuth.instance.authStateChanges().first.timeout(const Duration(seconds: 10));
      if (user == null || expectedUid == null || user.uid != expectedUid) throw Exception('La identidad autenticada ya no coincide con el agente del seguimiento');
      final permission = await Geolocator.checkPermission();
      if (permission != LocationPermission.always) throw Exception('Permiso de ubicación en segundo plano no disponible');
      final position = await Geolocator.getCurrentPosition(
        locationSettings: AndroidSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
          intervalDuration: const Duration(seconds: 20),
          timeLimit: const Duration(seconds: 15),
        ),
      );
      final token = await user.getIdToken(true);
      if (FirebaseAuth.instance.currentUser?.uid != expectedUid) {
        await stopForIdentityChange();
        return;
      }
      if (token == null) throw Exception('No se pudo renovar la sesión institucional');
      final uri = Uri.parse('${baseUrl!.replaceAll(RegExp(r'/$'), '')}/api/police/mobile/location');
      final client = http.Client();
      final http.Response response;
      try {
        response = await sendPoliceJsonRequest(
          client,
          method: 'POST',
          uri: uri,
          headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
          body: {'location': {
            'latitude': position.latitude,
            'longitude': position.longitude,
            'accuracy': position.accuracy,
            'source': 'gps',
            'capturedAt': position.timestamp.toUtc().toIso8601String(),
          }},
        ).timeout(const Duration(seconds: 15));
      } finally {
        client.close();
      }
      if (response.statusCode >= 300 && response.statusCode < 400) {
        throw Exception('Redirección del servidor institucional no permitida');
      }
      if (response.statusCode == 401 || response.statusCode == 403) {
        if (service is AndroidServiceInstance) await service.setForegroundNotificationInfo(title: 'S.O.S-PY · Seguimiento detenido', content: 'La sesión o vinculación institucional ya no está autorizada.');
        await stopForIdentityChange();
        return;
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Servidor rechazó ubicación (${response.statusCode})');
      }
      if (service is AndroidServiceInstance) {
        await service.setForegroundNotificationInfo(
          title: 'S.O.S-PY · Patrullaje 911 activo',
          content: 'Última ubicación enviada: ${DateTime.now().toLocal().toString().substring(11, 19)}',
        );
      }
    } catch (error) {
      if (service is AndroidServiceInstance) {
        await service.setForegroundNotificationInfo(
          title: 'S.O.S-PY · Patrullaje 911 activo',
          content: 'Sin confirmar conexión GPS; reintentando automáticamente.',
        );
      }
    } finally {
      sending = false;
    }
  }

  service.invoke('policeTrackingReady');
  service.on('startPoliceTracking').listen((event) {
    final candidate = event?['baseUrl']?.toString();
    final candidateUid = event?['uid']?.toString();
    final uri = candidate == null
        ? null
        : PoliceServerConfig.validate(
            candidate,
            const String.fromEnvironment('POLICE_API_ALLOWED_HOSTS'),
          );
    if (uri == null || candidateUid == null || candidateUid.isEmpty ||
        FirebaseAuth.instance.currentUser?.uid != candidateUid) return;
    expectedUid = candidateUid;
    baseUrl = uri.origin;
    timer?.cancel();
    sendPosition();
    timer = Timer.periodic(const Duration(seconds: 20), (_) => sendPosition());
  });

  service.on('stopPoliceTracking').listen((_) {
    stopForIdentityChange();
  });
}
