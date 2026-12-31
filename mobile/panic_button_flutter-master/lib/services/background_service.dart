import 'dart:async';
import 'dart:ui';
import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:vibration/vibration.dart';
import 'storage_service.dart';
import 'connectivity_service.dart';
import 'shake_detector_service.dart';
import 'notification_service.dart';
import 'location_service.dart';
import 'emergency_repository.dart';
import 'package:home_widget/home_widget.dart';
import '../firebase_options.dart';

// Evita que dos eventos físicos casi simultáneos creen dos emergencias
// mientras el primer SOS todavía está persistiendo su identificador local.
bool _panicActivationInProgress = false;
Timer? _physicalTriggerPollingTimer;
bool _physicalTriggerProcessing = false;
Timer? _locationMonitorTimer;
StreamSubscription<Position>? _locationSubscription;
bool _locationMonitorBusy = false;
bool _locationMonitoringEnabled = false;

class BackgroundService {
  static const String notificationChannelId = 'emergency_monitoring_v2';
  static const int notificationId = 890;

  Future<void> initialize() async {
    final service = FlutterBackgroundService();

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      notificationChannelId,
      'Rastreo de Emergencia Activo',
      description: 'Mantiene la conexión y el rastreo durante una emergencia.',
      importance: Importance.high,
    );

    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
        FlutterLocalNotificationsPlugin();

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: false,
        isForegroundMode: true,
        notificationChannelId: notificationChannelId,
        initialNotificationTitle: 'PROTECCIÓN ACTIVA',
        initialNotificationContent: 'Monitoreo inteligente en tiempo real',
        foregroundServiceNotificationId: notificationId,
      ),
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: onStart,
        onBackground: onIosBackground,
      ),
    );
  }
}

@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  return true;
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();

  // Importante: No bloqueamos el inicio del servicio con awaits pesados aquí.
  // Realizamos la inicialización en un bloque diferido para que el sistema
  // vea que el servicio "arrancó" y no lo mate por timeout.
  _initializeAsyncWork(service);

  service.on('stopService').listen((event) async {
    _physicalTriggerPollingTimer?.cancel();
    _physicalTriggerPollingTimer = null;
    _locationMonitoringEnabled = false;
    _locationMonitorTimer?.cancel();
    _locationMonitorTimer = null;
    await _locationSubscription?.cancel();
    _locationSubscription = null;
    service.stopSelf();
  });
}

Future<void> _initializeAsyncWork(ServiceInstance service) async {
    try {
      // 1. Inicializar Firebase
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      final storage = StorageService();
      await storage.init();

      final connectivity = ConnectivityService();
      connectivity.connect();

      final notifications = NotificationService();
      await notifications.init(requestPermission: false);

      final emergencyRepository = EmergencyRepository();

      // 2. Iniciar detector de sacudidas
      ShakeDetectorService().start(() async {
        final now = DateTime.now().millisecondsSinceEpoch;
        await storage.reload(); // Sincronizar con el isolate principal
        if (now - storage.lastShakeTrigger < 5000) {
          print('🤝 [BG] Shake detectado pero ignorado por de-duplicación');
          return;
        }
        await storage.setLastShakeTrigger(now);

        if (storage.isSimulationMode) {
          print('🧪 [BG] Gatillo de SIMULACIÓN detectado (Shake)');
          await notifications.showNotification(
            id: 777,
            title: "Simulación exitosa",
            body: "Prueba de conexión correcta",
          );
          return;
        }

        final emergencyId = storage.activeEmergencyId;
        if (emergencyId == null) {
          print('🚨 [BG] Sacudida detectada. Iniciando pánico...');
          await _handleBackgroundPanic(
            service,
            storage,
            connectivity,
            notifications,
            emergencyRepository,
          );
        } else {
          print('🤝 [BG] Sacudida detectada. Solicitando refuerzos...');
          final confirmed = await connectivity.emitReliableAndWaitForAck(
            'mobile_reinforcements_request',
            {
              'emergencyId': emergencyId,
              'trigger': 'shake',
              'timestamp': DateTime.now().toIso8601String(),
            },
          );
          print(confirmed
              ? '✅ Refuerzo por sacudida registrado por el servidor.'
              : '⚠️ Refuerzo por sacudida pendiente de confirmación.');
        }
      });

      // 3. Escuchar cambios de estado
      connectivity.statusStream.listen((data) async {
        final emergencyId = storage.activeEmergencyId;
        final incomingId = data['emergencyId'] ?? data['emergency']?['id'];
        final status = data['status'] ?? data['emergency']?['status'];
        final message = data['message'] ?? 'Actualización del centro de control';

        if (incomingId?.toString() == emergencyId) {
          final displayStatus = status?.toString().toUpperCase() ?? 'ACTUALIZACIÓN';

          await notifications.showNotification(
            id: 999,
            title: 'ESTADO DE EMERGENCIA: $displayStatus',
            body: message,
          );

          if (service is AndroidServiceInstance) {
            service.setForegroundNotificationInfo(
              title: "RASTREO ACTIVO [$displayStatus]",
              content: message,
            );
          }
        }

        // Registrar log en la historia (Background también lo hace para asegurar persistencia)
        if (incomingId != null && status != null) {
          emergencyRepository.addEmergencyLog(
            emergencyId: incomingId.toString(),
            status: status.toString(),
            message: message,
            source: 'control_center_bg',
            type: data['type'],
          );
        }
      });

      // 4. Configurar el stream de ubicación
      _setupLocationStream(storage, connectivity);

      // Actualizar el aviso incluso si el ACK llega después del timeout inicial.
      connectivity.messageStream.listen((data) async {
        if (data['type'] != 'emergency_received_ack' ||
            data['messageType'] != 'emergency_activated' ||
            data['emergencyId']?.toString() != storage.activeEmergencyId) {
          return;
        }
        const title = 'SOS RECIBIDO POR EL 911';
        const body = 'El centro recibió la alerta. Esperá las instrucciones del operador.';
        if (service is AndroidServiceInstance) {
          service.setForegroundNotificationInfo(title: title, content: body);
        }
        await notifications.showNotification(id: 100, title: title, body: body);
      });

      // 5. Notificación Inicial de "Protegido" (si no hay emergencia)
      if (storage.activeEmergencyId == null && service is AndroidServiceInstance) {
        service.setForegroundNotificationInfo(
          title: "PROTECCIÓN ACTIVA",
          content: "Monitoreo inteligente en tiempo real",
        );
      }

      // 6. Consumir el gatillo físico persistido por PanicTriggerReceiver.
      // El plugin flutter_background_service no reenvía extras arbitrarios de
      // onStartCommand al isolate; por eso se usa la outbox temporal nativa.
      _physicalTriggerPollingTimer?.cancel();
      _physicalTriggerPollingTimer = Timer.periodic(
        const Duration(seconds: 1),
        (_) async {
          if (_physicalTriggerProcessing) return;
          _physicalTriggerProcessing = true;
          try {
            final trigger = await storage.consumePendingPhysicalTrigger();
            if (trigger == null) return;

            if (storage.isSimulationMode) {
              print('🧪 [BG] Gatillo de SIMULACIÓN detectado ($trigger)');
              await notifications.showNotification(
                id: 777,
                title: 'Simulación exitosa',
                body: 'Prueba de conexión correcta',
              );
              return;
            }

            final emergencyId = storage.activeEmergencyId;
            if (emergencyId == null) {
              print('🚨 [BG-FÍSICO] Iniciando pánico por: $trigger');
              await _handleBackgroundPanic(
                service,
                storage,
                connectivity,
                notifications,
                emergencyRepository,
                triggerType: trigger,
              );
            } else {
              print('🤝 [BG-FÍSICO] Gatillo recibido con emergencia activa: $trigger');
              final confirmed = await connectivity.emitReliableAndWaitForAck(
                'mobile_reinforcements_request',
                {
                  'emergencyId': emergencyId,
                  'trigger': trigger,
                  'timestamp': DateTime.now().toIso8601String(),
                },
              );
              print(confirmed
                  ? '✅ Refuerzo físico registrado por el servidor.'
                  : '⚠️ Refuerzo físico pendiente de confirmación.');
            }
          } catch (error) {
            print('⚠️ [BG] No se pudo procesar el gatillo físico: $error');
          } finally {
            _physicalTriggerProcessing = false;
          }
        },
      );
    } catch (e) {
      print("❌ [BG] Error en inicialización asíncrona: $e");
    }
  }

void _setupLocationStream(
  StorageService storage,
  ConnectivityService connectivity,
) {
  final androidSettings = AndroidSettings(
    accuracy: LocationAccuracy.bestForNavigation,
    distanceFilter: 5,
    intervalDuration: const Duration(seconds: 3),
  );

  _locationMonitoringEnabled = true;
  _locationMonitorTimer?.cancel();
  _locationMonitorTimer = Timer.periodic(
    const Duration(seconds: 1),
    (_) async {
      if (!_locationMonitoringEnabled || _locationMonitorBusy) return;
      _locationMonitorBusy = true;
      try {
        // Leer estado compartido: GPS solo funciona mientras exista un SOS activo.
        await storage.reload();
        if (!_locationMonitoringEnabled) return;
        final emergencyId = storage.activeEmergencyId;
        if (emergencyId == null) {
          await _locationSubscription?.cancel();
          _locationSubscription = null;
          return;
        }
        if (_locationSubscription != null) return;

        _locationSubscription = Geolocator.getPositionStream(
          locationSettings: androidSettings,
        ).listen(
          (Position position) async {
            final activeEmergencyId = storage.activeEmergencyId;
            if (activeEmergencyId == null) return;
            await connectivity.emitReliable('location_update', {
              'emergencyId': activeEmergencyId,
              'location': {
                'latitude': position.latitude,
                'longitude': position.longitude,
                'accuracy': position.accuracy,
                'source': 'gps',
                'capturedAt': position.timestamp.toUtc().toIso8601String(),
              },
            });
          },
          onError: (error) {
            print('❌ [BG] Error en stream de ubicación SOS: $error');
            _locationSubscription = null;
          },
          onDone: () {
            _locationSubscription = null;
          },
        );
      } catch (error) {
        print('⚠️ [BG] No se pudo supervisar ubicación SOS: $error');
      } finally {
        _locationMonitorBusy = false;
      }
    },
  );
}

Future<void> _handleBackgroundPanic(
  ServiceInstance service,
  StorageService storage,
  ConnectivityService connectivity,
  NotificationService notifications,
  EmergencyRepository emergencyRepository, {
  String triggerType = 'background_shake',
}) async {
    if (_panicActivationInProgress) {
      print('🤝 [BG] Activación SOS ya en curso; se evita crear un segundo incidente.');
      return;
    }
    _panicActivationInProgress = true;
    try {
      final locationService = LocationService();

      // 1. Cargar únicamente la identidad mínima para la alerta.
      final profileStr = storage.userProfile;
      final Map<String, dynamic> userProfile = profileStr != null
          ? Map<String, dynamic>.from(jsonDecode(profileStr))
          : <String, dynamic>{};
      final contactsStr = storage.contacts;
      final List<dynamic> contacts = contactsStr != null
          ? List<dynamic>.from(jsonDecode(contactsStr))
          : <dynamic>[];

      // 2. Registrar el SOS localmente y encolar/enviar la alerta ANTES del GPS.
      final emergencyId = 'EMG_${DateTime.now().microsecondsSinceEpoch}';
      await storage.setActiveEmergencyId(emergencyId);
      await storage.setEmergencyStartTime(DateTime.now().millisecondsSinceEpoch);
      try {
        await HomeWidget.updateWidget(name: 'PanicWidgetProvider');
      } catch (e) {
        print('⚠️ [BG] No se pudo actualizar el widget; SOS continúa: $e');
      }
      final serverConfirmed = await connectivity.emitReliableAndWaitForAck('emergency_activated', {
        'emergencyId': emergencyId,
        'triggerType': triggerType,
        'userProfile': {
          if (userProfile['uid'] != null) 'uid': userProfile['uid'],
          if (userProfile['fullName'] != null) 'fullName': userProfile['fullName'],
        },
        'contacts': <dynamic>[],
        'location': null,
        'locationStatus': 'pending',
        'timestamp': DateTime.now().toUtc().toIso8601String(),
      });
      service.invoke('panic_activated', {
        'emergencyId': emergencyId,
        'deliveryConfirmed': serverConfirmed,
      });
      if (serverConfirmed) {
        if (await Vibration.hasVibrator() ?? false) {
          await Vibration.vibrate(duration: 120);
        }
      } else {
        print('⏳ [BG] SOS conservado en outbox; no se recibió ACK del servidor.');
      }

      // 3. Intentar obtener ubicación después de encolar el SOS.
      Position? position;
      Map<String, String> addressInfo = <String, String>{
        'street': 'Ubicación no disponible',
        'city': 'No identificada',
        'neighborhood': 'No identificado',
        'referencePoint': 'La ubicación se actualizará cuando esté disponible',
      };
      try {
        position = await locationService
            .determinePosition()
            .timeout(const Duration(seconds: 8));
        try {
          addressInfo = await locationService
              .getEnrichedAddress(position)
              .timeout(const Duration(seconds: 4));
        } catch (e) {
          print('⚠️ [BG] Geocodificación omitida; se conserva GPS: $e');
        }
      } catch (e) {
        print('⚠️ [BG] SOS encolado sin ubicación inicial: $e');
      }

      // 4. La ubicación se transmite como actualización separada; nunca bloquea el SOS.
      if (position != null) {
        await connectivity.emitReliable('location_update', {
          'emergencyId': emergencyId,
          'location': {
            'latitude': position.latitude,
            'longitude': position.longitude,
            'accuracy': position.accuracy,
            'source': 'gps',
            'capturedAt': position.timestamp.toUtc().toIso8601String(),
            'address': addressInfo,
          },
        });
        try {
          await emergencyRepository.createEmergencyRecord(
            emergencyId: emergencyId,
            userProfile: userProfile,
            contacts: contacts,
            latitude: position.latitude,
            longitude: position.longitude,
            addressInfo: addressInfo,
            triggerType: triggerType,
          );
        } catch (e) {
          print('⚠️ [BG] Registro secundario pendiente; SOS ya encolado: $e');
        }
      }

      // No se envían SMS automáticamente desde segundo plano.
      // La versión anterior intentaba enviar mensajes reales con una etiqueta de PRUEBA,
      // sin un consentimiento verificable por emergencia. Se mantiene la alerta SOS
      // al servidor; SMS requerirá un flujo separado de consentimiento y confirmación.

      // 8. Informar el estado real: recepción del servidor no equivale a despacho.
      final deliveryTitle = serverConfirmed
          ? 'SOS RECIBIDO POR EL 911'
          : 'SOS PENDIENTE DE CONFIRMACIÓN';
      final deliveryBody = serverConfirmed
          ? 'El centro recibió la alerta. Esperá las instrucciones del operador.'
          : 'La alerta sigue guardada en el teléfono y se reintentará enviar.';

      if (service is AndroidServiceInstance) {
        service.setForegroundNotificationInfo(
          title: deliveryTitle,
          content: deliveryBody,
        );
      }

      // No afirmar “ayuda en camino” sin una asignación confirmada por el operador.
      await notifications.showNotification(
        id: 100,
        title: deliveryTitle,
        body: deliveryBody,
      );
    } catch (e) {
      print("❌ [BG] Error crítico en _handleBackgroundPanic: $e");
    } finally {
      _panicActivationInProgress = false;
    }
  }
