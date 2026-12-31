import 'dart:async';
import 'dart:ui' as ui;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:vibration/vibration.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:home_widget/home_widget.dart';
import 'storage_service.dart';
import 'connectivity_service.dart';
import 'emergency_notification_service.dart';
import 'shake_detector_service.dart';
import 'location_service.dart';
import 'emergency_repository.dart';
import 'evidence_capture_service.dart';
import '../app_navigator.dart';
import '../theme.dart';

class HomeController {
  static final HomeController _instance = HomeController._internal();
  factory HomeController() => _instance;
  HomeController._internal();

  final _connectivity = ConnectivityService();
  final _storage = StorageService();
  final _locationService = LocationService();
  final _emergencyRepository = EmergencyRepository();

  bool isActivated = false;
  bool isDeliveryConfirmed = false;
  String? currentEmergencyId;

  // Callbacks for UI updates and late server confirmations.
  VoidCallback? onStateChanged;
  void Function(String emergencyId)? onDeliveryConfirmed;
  Future<void> Function(String emergencyId)? onEmergencyStarted;

  // Inicialización del estado desde almacenamiento
  void init() {
    currentEmergencyId = _storage.activeEmergencyId;
    isActivated = currentEmergencyId != null;
    isDeliveryConfirmed = currentEmergencyId != null &&
        _storage.confirmedEmergencyId == currentEmergencyId;
    print(
      '🏠 HomeController inicializado: isActivated=$isActivated, id=$currentEmergencyId',
    );

    // Activar detección de shake para activar pánico en background/foreground
    ShakeDetectorService().start(() => _onShakeDetected());

    // Escuchar actualizaciones de estado remotas (Dashboard)
    _connectivity.statusStream.listen((data) {
      final type = data['type'];
      final emergencyId = data['emergencyId'] ?? data['emergency']?['id'];
      final status = data['status'] ?? data['emergency']?['status'];
      final message = data['message'] ?? 'Actualización del centro de control';

      if (emergencyId == currentEmergencyId &&
          (status == 'resolved' || status == 'cancelled')) {
        print(
          '🚨 Emergencia finalizada remotamente ($status). Desactivando localmente...',
        );
        deactivateEmergency(type: status);
      }

      // Registrar log en la historia
      if (emergencyId != null && status != null) {
        _emergencyRepository.addEmergencyLog(
          emergencyId: emergencyId.toString(),
          status: status,
          message: message,
          source: 'control_center',
          type: type,
        );
      }
    });

    // Escuchar solicitudes de finalización (Dashboard -> Mobile)
    _connectivity.messageStream.listen((data) {
      final type = data['type'];
      if (type == 'emergency_received_ack' &&
          data['messageType'] == 'emergency_activated' &&
          data['emergencyId']?.toString() == currentEmergencyId) {
        isDeliveryConfirmed = true;
        onStateChanged?.call();
        final callback = onDeliveryConfirmed;
        onDeliveryConfirmed = null;
        callback?.call(currentEmergencyId!);
      }
      if (type == 'emergency_finalization_request') {
        _handleRemoteFinalizationRequest(data);
      }
    });

    // ESCUCHAR ACTIVACIÓN DESDE SEGUNDO PLANO (WIDGET / BOTÓN)
    // Esto asegura que la UI se sincronice si el servicio de fondo inició la alerta.
    FlutterBackgroundService().on('panic_activated').listen((event) async {
      print('🔔 [MAIN] Notificación de pánico desde segundo plano recibida.');
      await _storage.reload();
      final id = _storage.activeEmergencyId;
      if (id != null) {
        currentEmergencyId = id;
        isActivated = true;
        isDeliveryConfirmed = event?['deliveryConfirmed'] == true;
        onStateChanged?.call();
      }
    });
  }

  /// Callback triggered by ShakeDetectorService when a shake is detected.
  void _onShakeDetected() async {
    print('🤝 HomeController: Shake detectado!');
    
    final now = DateTime.now().millisecondsSinceEpoch;
    await _storage.reload(); // Asegurar sincronización entre isolates
    if (now - _storage.lastShakeTrigger < 5000) {
      print('🤝 [MAIN] Shake detectado pero ignorado por de-duplicación');
      return;
    }
    await _storage.setLastShakeTrigger(now);

    if (isActivated) {
      // Ya hay emergencia activa → enviar refuerzo (ping)
      print('🤝 Shake: Emergencia ya activa, enviando refuerzo...');
      final confirmed = await _connectivity.emitReliableAndWaitForAck(
        'mobile_reinforcements_request',
        {
          'emergencyId': currentEmergencyId,
          'trigger': 'shake',
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      print(confirmed
          ? '✅ El servidor registró el refuerzo por sacudida.'
          : '⚠️ El refuerzo sigue pendiente de confirmación.');
    } else {
      // No hay emergencia → activar pánico
      print('🚨 Shake: Activando PÁNICO por agitación del dispositivo...');
      try {
        // El feedback SOS se emite únicamente después del ACK real del servidor.
        await handlePanic(triggerType: 'shake');
      } catch (e) {
        print('❌ Error activando pánico por shake: $e');
      }
    }
  }

  void _handleRemoteFinalizationRequest(Map<String, dynamic> data) async {
    final action = data['action']; // 'resolve' o 'cancel'
    final incomingId = data['emergencyId']?.toString();
    final localId = currentEmergencyId?.toString();

    print('📡 [WS] Solicitud de finalización recibida:');
    print('   - ID entrante: $incomingId');
    print('   - ID local: $localId');
    print('   - Acción: $action');

    // Comparación flexible (por si uno tiene prefijo y el otro no)
    bool idMatch = false;
    if (incomingId != null && localId != null) {
      if (incomingId == localId) {
        idMatch = true;
      } else if (incomingId.contains(localId) || localId.contains(incomingId)) {
        print('   ⚠️ Coincidencia parcial de ID detectada');
        idMatch = true;
      }
    }

    if (!idMatch) {
      if (localId == null) {
        print('   ℹ️ Info: Solicitud recibida pero no hay emergencia activa local (probablemente ya cerrada).');
      } else {
        print(
          '   ❌ ERROR: El ID de la solicitud no coincide con la emergencia activa local.',
        );
      }
      return;
    }

    // Vibrar para llamar la atención
    if (await Vibration.hasVibrator() ?? false) {
      await Vibration.vibrate(pattern: [0, 500, 200, 500]);
    }

    // Mostrar diálogo global
    print('   ✅ Mostrando diálogo de finalización global...');
    _showGlobalFinalizationDialog(action ?? 'finalizar', data['notes'] ?? '');
  }

  void _showGlobalFinalizationDialog(String action, String notes) {
    final context = navigatorKey.currentContext;
    if (context == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: AlertDialog(
          backgroundColor: AppTheme.slate900.withOpacity(0.8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Colors.white10),
          ),
          title: Text(
            action == 'cancel' ? '¿ANULAR ALERTA?' : '¿FINALIZAR ALERTA?',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'El operador solicita ${action == 'cancel' ? 'anular' : 'finalizar'} esta emergencia.\n\nMotivo: ${notes.isNotEmpty ? notes : 'No especificado'}\n\n¿Estás de acuerdo?',
            style: const TextStyle(color: Colors.white60, fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final confirmed = await _connectivity.emitReliableAndWaitForAck(
                  'emergency_finalization_rejected',
                  {
                    'emergencyId': currentEmergencyId,
                    'reason': 'Usuario rechazó la finalización',
                  },
                );
                if (!confirmed) {
                  print('⚠️ El servidor no confirmó el rechazo de finalización; se conserva la emergencia activa.');
                }
              },
              child: const Text(
                'NO, CONTINUAR',
                style: TextStyle(color: AppTheme.red600),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.cyan400,
                foregroundColor: AppTheme.slate950,
              ),
              onPressed: () async {
                Navigator.pop(context);
                final confirmed = await deactivateEmergency(type: action);
                if (!confirmed) {
                  print('⚠️ El servidor no confirmó el cierre; la emergencia permanece activa en el teléfono.');
                }
              },
              child: const Text('SÍ, ACEPTAR'),
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> showUserClosureDialog() async {
    final context = navigatorKey.currentContext;
    if (context == null) return null;

    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppTheme.slate900.withOpacity(0.95),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black54,
                  blurRadius: 40,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.cyan400.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.fact_check_rounded,
                      color: AppTheme.cyan400,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'FINALIZAR REPORTE',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Indica el desenlace de la incidencia para cerrar el historial técnico.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white60, fontSize: 13),
                  ),
                  const SizedBox(height: 32),
                  _buildClosureOption(
                    context,
                    id: 'resolve',
                    title: 'RESUELTA / ATENDIDA',
                    subtitle: 'La emergencia fue gestionada correctamente',
                    icon: Icons.check_circle_outline_rounded,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 16),
                  _buildClosureOption(
                    context,
                    id: 'cancel',
                    title: 'FALSA ALARMA / CANCELAR',
                    subtitle: 'No se requirió intervención operativa',
                    icon: Icons.cancel_outlined,
                    color: AppTheme.red600,
                  ),
                  const SizedBox(height: 24),
                  TextButton(
                    onPressed: () => Navigator.pop(context, null),
                    child: const Text(
                      'VOLVER AL MAPA',
                      style: TextStyle(
                        color: Colors.white38,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildClosureOption(
    BuildContext context, {
    required String id,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => Navigator.pop(context, id),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: color.withOpacity(0.3),
                  size: 14,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<bool> handlePanic({
    String triggerType = 'manual_long_press',
    bool isTest = false,
  }) async {
    if (isActivated && currentEmergencyId != null) {
      Position? position;
      try {
        position = await _locationService.determinePosition();
      } catch (_) {}

      print('🤝 [MAIN] Re-pánico detectado (manual/botón). Enviando REFUERZO...');
      final confirmed = await _connectivity.emitReliableAndWaitForAck(
        'mobile_reinforcements_request',
        {
          'emergencyId': currentEmergencyId,
          'trigger': triggerType,
          'location': position != null
              ? {
                  'latitude': position.latitude,
                  'longitude': position.longitude,
                  'quality': 'current_device_fix',
                }
              : null,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      if (!confirmed) {
        print('⚠️ El servidor aún no confirmó el refuerzo; la emergencia sigue activa.');
      }
      return confirmed;
    }

    // Registrar la emergencia localmente ANTES de consultar GPS o red.
    // La solicitud SOS no debe depender de obtener una posición exacta.
    isActivated = true;
    isDeliveryConfirmed = false;
    final emergencyId = 'EMG_${DateTime.now().millisecondsSinceEpoch}';
    currentEmergencyId = emergencyId;
    await _storage.setActiveEmergencyId(emergencyId);
    await _storage.setEmergencyStartTime(DateTime.now().millisecondsSinceEpoch);
    onStateChanged?.call();
    final evidenceStarter = onEmergencyStarted;
    if (evidenceStarter != null) {
      unawaited(evidenceStarter(emergencyId).catchError((error) {
        print('⚠️ La captura de evidencia no pudo iniciar; el SOS continúa: $error');
      }));
    }

    var serverConfirmed = false;
    try {
      Map<String, dynamic> userProfile = {};
      try {
        final profileStr = _storage.userProfile;
        if (profileStr != null) {
          userProfile = Map<String, dynamic>.from(jsonDecode(profileStr));
        }
      } catch (e) {
        print('⚠️ No se pudo leer el perfil local: $e');
      }

      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null && userProfile['uid'] == null) {
        userProfile['uid'] = currentUser.uid;
      }

      List<dynamic> contacts = [];
      try {
        final contactsStr = _storage.contacts;
        if (contactsStr != null) contacts = jsonDecode(contactsStr) as List<dynamic>;
      } catch (e) {
        print('⚠️ No se pudieron leer los contactos locales: $e');
      }

      try {
        await HomeWidget.updateWidget(name: 'PanicWidgetProvider');
      } catch (e) {
        print('⚠️ No se pudo actualizar el widget; SOS continúa: $e');
      }

      // Enviar primero la alerta mínima: no esperamos GPS, geocodificación ni Firebase.
      final emergencyPayload = <String, dynamic>{
        'emergencyId': emergencyId,
        'triggerType': triggerType,
        // En la cola local se guarda solo identidad mínima; no se copian contactos
        // ni el perfil completo a preferencias compartidas sin cifrado.
        'userProfile': {
          if (userProfile['uid'] != null) 'uid': userProfile['uid'],
          if (userProfile['fullName'] != null) 'fullName': userProfile['fullName'],
        },
        'contacts': [],
        'location': null,
        'locationStatus': 'pending',
        'timestamp': DateTime.now().toUtc().toIso8601String(),
      };
      serverConfirmed = await _connectivity.emitReliableAndWaitForAck(
        'emergency_activated',
        emergencyPayload,
      );
      isDeliveryConfirmed = serverConfirmed;
      if (serverConfirmed) {
        if (await Vibration.hasVibrator() ?? false) {
          await Vibration.vibrate(duration: 120);
        } else {
          await HapticFeedback.selectionClick();
        }
      } else {
        print('⏳ SOS conservado localmente; todavía no hay ACK del servidor.');
      }

      // GPS y dirección se obtienen DESPUÉS de poner SOS en la cola de envío.
      Position? position;
      Map<String, String> addressInfo = {
        'street': 'Ubicación no disponible',
        'city': 'No identificada',
        'neighborhood': 'No identificado',
        'referencePoint': 'La ubicación se actualizará cuando esté disponible',
      };
      try {
        position = await _locationService
            .determinePosition()
            .timeout(const Duration(seconds: 8));
        try {
          addressInfo = await _locationService
              .getEnrichedAddress(position)
              .timeout(const Duration(seconds: 4));
        } catch (e) {
          print('⚠️ Geocodificación omitida; se conserva GPS: $e');
        }
      } catch (e) {
        print('⚠️ SOS continúa sin GPS inicial: $e');
      }

      if (position != null) {
        await _connectivity.emitReliable('location_update', {
          'emergencyId': emergencyId,
          'location': {
            'latitude': position.latitude,
            'longitude': position.longitude,
            'accuracy': position.accuracy,
            'source': 'gps',
            'capturedAt': position.timestamp.toUtc().toIso8601String(),
            'address': addressInfo,
          },
          'timestamp': DateTime.now().toUtc().toIso8601String(),
        });
      }

      // Servicios secundarios no pueden cancelar ni borrar una solicitud SOS válida.
      if (position != null) {
        try {
          await _emergencyRepository.createEmergencyRecord(
            emergencyId: emergencyId,
            userProfile: userProfile,
            contacts: contacts,
            latitude: position.latitude,
            longitude: position.longitude,
            addressInfo: addressInfo,
            triggerType: triggerType,
          );
        } catch (e) {
          print('⚠️ Registro Firestore pendiente/no disponible: $e');
        }

        try {
          await EmergencyNotificationService().notifyContacts(
            contacts: contacts,
            emergencyId: emergencyId,
            position: position,
            userName: userProfile['fullName'] ?? 'Usuario',
            isTest: false,
          );
        } catch (e) {
          print('⚠️ No se pudo notificar contactos: $e');
        }
      }

      try {
        await FlutterBackgroundService().startService();
      } catch (e) {
        print('⚠️ No se pudo iniciar seguimiento en segundo plano: $e');
      }
      onStateChanged?.call();
      return serverConfirmed;
    } catch (e) {
      // Mantener estado activo: la alerta local ya fue registrada y sigue pendiente.
      print('⚠️ SOS registrado localmente; operación secundaria falló: $e');
      onStateChanged?.call();
      return serverConfirmed;
    }
  }

  Future<bool> deactivateEmergency({
    String? type,
    Future<void> Function(Map<String, dynamic>? evidence)? onEvidenceStopped,
  }) async {
    print('🛑 Intentando desactivar emergencia: $currentEmergencyId (Tipo: $type)');

    if (currentEmergencyId != null && type == null) {
      final selectedType = await showUserClosureDialog();
      if (selectedType == null) return false;
      return await deactivateEmergency(
        type: selectedType,
        onEvidenceStopped: onEvidenceStopped,
      );
    }

    if (currentEmergencyId != null) {
      final emergencyId = currentEmergencyId!;
      final cancellation = type == 'cancel' || type == 'cancelled';
      final messageType = cancellation ? 'emergency_cancelled' : 'emergency_resolved';
      final payload = cancellation
          ? <String, dynamic>{
              'emergencyId': emergencyId,
              'reason': 'user_cancelled',
            }
          : <String, dynamic>{
              'emergencyId': emergencyId,
              'notes': 'Finalizado por el usuario desde la app móvil',
            };

      final serverConfirmed = await _connectivity.emitReliableAndWaitForAck(
        messageType,
        payload,
      );
      if (!serverConfirmed) {
        print('⚠️ El servidor no confirmó el cierre. Se conserva la emergencia activa localmente.');
        onStateChanged?.call();
        return false;
      }

      await _emergencyRepository.updateEmergencyStatus(
        emergencyId: emergencyId,
        status: cancellation ? 'cancelled_by_user' : 'resolved_by_user',
        closureType: cancellation ? 'cancel' : 'resolve',
      );
    }

    // La evidencia se detiene solo después del ACK del servidor. Si la
    // confirmación no llega, la emergencia y su captura permanecen activas.
    Map<String, dynamic>? stoppedEvidence;
    try {
      stoppedEvidence = await EvidenceCaptureService.instance.stop(reason: 'emergency_closed');
    } catch (error) {
      print('⚠️ No se pudo finalizar la captura de evidencia: $error');
    }
    if (onEvidenceStopped != null) {
      try {
        await onEvidenceStopped(stoppedEvidence);
      } catch (error) {
        print('⚠️ No se pudo ofrecer la carga de evidencia; el cierre confirmado continúa: $error');
      }
    }

    // Cleanup
    FlutterBackgroundService().invoke('stopService');
    await _storage.setActiveEmergencyId(null);
    await _storage.setEmergencyStartTime(null);
    
    // Actualizar Widget de Inicio
    await HomeWidget.updateWidget(name: 'PanicWidgetProvider');
    currentEmergencyId = null;
    isActivated = false;
    onStateChanged?.call();

    // Forced Navigation to Home
    final context = navigatorKey.currentContext;
    if (context != null) {
      Future.microtask(() {
        if (navigatorKey.currentState?.mounted == true) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      });
    }

    return true;
  }
}
