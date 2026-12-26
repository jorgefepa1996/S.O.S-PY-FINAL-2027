import 'package:socket_io_client/socket_io_client.dart' as io;
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'storage_service.dart';
import 'config_service.dart';
import 'dashboard_endpoint_policy.dart';
import 'emergency_acknowledgement_registry.dart';

class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  io.Socket? _socket;
  final _storage = StorageService();
  Timer? _connectTimer;
  bool _isTryingFallback = false;
  bool _isFlushingOutbox = false;
  Timer? _outboxRetryTimer;
  Timer? _tokenRefreshTimer;
  Timer? _connectionWatchdogTimer;
  bool _isConnecting = false;
  bool _manualDisconnect = false;
  String? _socketOwnerUid;
  StreamSubscription<User?>? _authSubscription;
  final EmergencyAcknowledgementRegistry _acknowledgements = EmergencyAcknowledgementRegistry();

  // Streams para notificar a la UI
  final _connectionController = StreamController<bool>.broadcast();
  Stream<bool> get connectionStream => _connectionController.stream;

  final _messageController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get messageStream => _messageController.stream;

  final _statusController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get statusStream => _statusController.stream;

  bool get isConnected => _socket?.connected ?? false;

  Future<void> connect({bool isFallback = false}) async {
    _manualDisconnect = false;
    if (_isConnecting) return;
    _isConnecting = true;
    try {
    if (_socket != null) {
      _socket!.disconnect();
      _socket = null;
    }

    _connectTimer?.cancel();
    _isTryingFallback = isFallback;
    
    final primaryUrl = _storage.dashboardUrl;
    final fallbackUrl = _storage.localDashboardUrl;
    final currentUrl = isFallback ? fallbackUrl : primaryUrl;
    final endpointAllowed = isFallback
        ? DashboardEndpointPolicy.configured.isTrustedFallback(currentUrl)
        : DashboardEndpointPolicy.configured.isTrustedPrimary(currentUrl);
    if (currentUrl.trim().isEmpty || !endpointAllowed) {
      print('🔒 Conexión bloqueada: no hay un endpoint ORIÓN PY autorizado configurado para este build.');
      _connectionController.add(false);
      return;
    }
    final user = FirebaseAuth.instance.currentUser;
    if (_socketOwnerUid != null && _socketOwnerUid != user?.uid) {
      _socket?.disconnect();
      _socket = null;
      _socketOwnerUid = null;
    }
    if (user == null) {
      print('🔒 Conexión móvil aplazada: no hay sesión Firebase autenticada. El SOS local permanece en cola.');
      _connectionController.add(false);
      _startConnectionWatchdog();
      _authSubscription ??= FirebaseAuth.instance.authStateChanges().listen((authenticatedUser) {
        if (authenticatedUser != null) connect(isFallback: false);
      });
      return;
    }
    String? firebaseIdToken;
    try {
      firebaseIdToken = await user.getIdToken();
    } catch (e) {
      print('🔒 No se pudo obtener Firebase ID token: $e');
      _connectionController.add(false);
      _startConnectionWatchdog();
      return;
    }
    if (_manualDisconnect ||
        firebaseIdToken == null ||
        firebaseIdToken.isEmpty ||
        FirebaseAuth.instance.currentUser?.uid != user.uid) {
      _connectionController.add(false);
      _startConnectionWatchdog();
      return;
    }

    _socketOwnerUid = user.uid;
    print('🔌 [${isFallback ? "FALLBACK" : "PRIMARIO"}] Intentando conectar a: $currentUrl/mobile');

    _socket = io.io(
      '$currentUrl/mobile',
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'firebaseIdToken': firebaseIdToken})
          .enableAutoConnect()
          .enableForceNew()
          .setReconnectionAttempts(3)
          .setReconnectionDelay(2000)
          .build(),
    );

    _socket!.onConnect((_) {
      print('✅ Conectado con éxito a: $currentUrl');
      _connectTimer?.cancel();
      _connectionWatchdogTimer?.cancel();
      _connectionController.add(true);
      _flushPendingCriticalMessages();
      _outboxRetryTimer?.cancel();
      _outboxRetryTimer = Timer.periodic(const Duration(seconds: 20), (_) {
        _flushPendingCriticalMessages();
      });
      _tokenRefreshTimer?.cancel();
      _tokenRefreshTimer = Timer(const Duration(minutes: 50), () {
        connect(isFallback: _isTryingFallback);
      });
    });

    _socket!.onDisconnect((_) {
      print('❌ Desconectado de: $currentUrl');
      _outboxRetryTimer?.cancel();
      _connectionController.add(false);
      if (!_manualDisconnect) _startConnectionWatchdog();
    });

    _socket!.onConnectError((err) {
      print('⚠️ Error de conexión en $currentUrl: $err');
      _handleConnectionFailure();
    });

    _socket!.on('message', (data) async {
      print('📨 Mensaje recibido (WS): ${data is Map ? data['type'] : 'desconocido'}');
      if (data is Map<String, dynamic>) {
        unawaited(_processData(data));
      }
    });

    // Timer de seguridad: si en 7 segundos no hay conexión, probamos el otro
    _connectTimer = Timer(const Duration(seconds: 7), () {
      if (!isConnected) {
        print('⏳ Tiempo de espera agotado para $currentUrl. Probando alternativo...');
        _handleConnectionFailure();
      }
    });
    } finally {
      _isConnecting = false;
    }
  }

  /// Reintenta la conexión cuando Socket.IO agota sus reintentos internos.
  void _startConnectionWatchdog() {
    if (_manualDisconnect || (_connectionWatchdogTimer?.isActive ?? false)) return;
    _connectionWatchdogTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (!isConnected && !_isConnecting && !_manualDisconnect) {
        print('🔁 Supervisor de conexión: reintentando');
        connect(isFallback: _isTryingFallback);
      }
    });
  }

  void _handleConnectionFailure() {
    if (_socket?.connected ?? false) return;
    
    _connectTimer?.cancel();
    // Alternamos el modo y reintentamos
    final hasTrustedFallback = DashboardEndpointPolicy.configured
        .isTrustedFallback(_storage.localDashboardUrl);
    final nextIsFallback = !_isTryingFallback && hasTrustedFallback;
    print('🔄 Cambiando estrategia a: ${nextIsFallback ? "SERVIDOR ALTERNATIVO AUTORIZADO" : "SERVIDOR PRINCIPAL AUTORIZADO"}');
    
    // Pequeño delay para no saturar si fallan ambos instantáneamente
    Future.delayed(const Duration(seconds: 2), () {
      if (!_manualDisconnect) {
        connect(isFallback: nextIsFallback);
      }
    });
  }

  /// Procesa datos recibidos tanto por WebSocket como por otras fuentes (Push)
  void handleExternalMessage(Map<String, dynamic> data) {
    print('📨 Mensaje externo recibido: ${data['type']}');
    unawaited(_processData(data));
  }

  Future<void> _processData(Map<String, dynamic> data) async {
    final type = data['type'];

    if (type == 'emergency_received_ack' &&
        data['messageId'] != null &&
        data['emergencyId'] != null) {
      final messageId = data['messageId'].toString();
      final emergencyId = data['emergencyId'].toString();
      // Solo un ACK con ambos identificadores coincidentes puede retirar el SOS local.
      final ownerUid = FirebaseAuth.instance.currentUser?.uid;
      if (ownerUid != null && ownerUid == _socketOwnerUid) {
        await _storage.acknowledgeCriticalMessage(
          messageId,
          emergencyId: emergencyId,
          ownerUid: ownerUid,
        );
        if (data['messageType'] == 'emergency_activated') {
          await _storage.markEmergencyDeliveryConfirmed(emergencyId);
        }
        _acknowledgements.complete(messageId, emergencyId, accepted: true);
        print('✅ Servidor confirmó recepción de mensaje crítico: $messageId');
      }
    }
    if (type == 'message_rejected') {
      final messageId = data['messageId']?.toString();
      final emergencyId = data['emergencyId']?.toString();
      final reason = data['reason']?.toString();
      final ownerUid = FirebaseAuth.instance.currentUser?.uid;
      if (messageId != null &&
          emergencyId != null &&
          ownerUid != null &&
          ownerUid == _socketOwnerUid) {
        _acknowledgements.complete(messageId, emergencyId, accepted: false);
        const permanentRejections = {
          'EMERGENCY_NOT_OWNED',
          'EMERGENCY_NOT_ACTIVE',
          'EMERGENCY_NOT_FOUND',
          'EMERGENCY_ALREADY_CLOSED',
          'MESSAGE_ID_REQUIRED',
        };
        // Los rechazos permanentes no deben quedar en un bucle infinito.
        // Los errores de persistencia/transporte conservan el mensaje para retry.
        if (permanentRejections.contains(reason)) {
          if (ownerUid != null && ownerUid == _socketOwnerUid) {
            await _storage.acknowledgeCriticalMessage(
              messageId,
              emergencyId: emergencyId,
              ownerUid: ownerUid,
            );
          }
        }
      }
      _statusController.add(data);
    }

    // Notificar a través del stream de mensajes generales
    _messageController.add(data);

    // Manejar actualizaciones de estado de emergencia
    if (type == 'emergency_status_update' ||
        type == 'emergency_status_changed' ||
        type == 'dashboard_response' ||
        type == 'emergency_finalization_request') {
      print('🚔 Actualización de estado detectada: $type');
      _statusController.add(data);

      // Registrar en el historial de Firestore if hay un ID de emergencia o tracking
      final emergencyId = data['emergencyId'] ?? data['emergency']?['id'];
      final status = data['status'] ?? data['emergency']?['status'];
      final message = data['message'] ?? 'Actualización del centro de control';

      if (emergencyId != null && status != null) {
        if (!ConfigService().firebaseEnabled) {
          print("🤝 [MODO OFFLINE] Omitiendo registro de log en Firestore para $emergencyId");
          return;
        }
        try {
          final docId = emergencyId.toString();
          await FirebaseFirestore.instance
              .collection('emergency_history')
              .doc(docId)
              .collection('logs')
              .add({
                'status': status,
                'message': message,
                'timestamp': FieldValue.serverTimestamp(),
                'source': 'control_center',
                'type': type,
              });

          await FirebaseFirestore.instance
              .collection('emergency_history')
              .doc(docId)
              .update({
                'currentStatus': status,
                'lastUpdate': FieldValue.serverTimestamp(),
              });
        } catch (e) {
          print("❌ Error guardando log de estado en Firestore: $e");
        }
      }
    }
  }

  void emit(String type, Map<String, dynamic> data) {
    if (_socket == null || !_socket!.connected) {
      print('⚠️ No se puede emitir mensaje: Socket no conectado');
      return;
    }

    final message = {
      'type': type,
      ...data,
      'timestamp': DateTime.now().toIso8601String(),
    };

    print('📤 Enviando mensaje móvil: $type');

    // Emitimos tanto el evento específico como el genérico 'message'
    _socket!.emit('message', message);
  }

  String _reliableMessageId(String type, Map<String, dynamic> data) {
    final emergencyId = data['emergencyId']?.toString() ??
        DateTime.now().millisecondsSinceEpoch.toString();
    // Mantener un único mensaje pendiente por emergencia para activación y ubicación.
    return (type == 'emergency_activated' || type == 'location_update')
        ? '${type}_$emergencyId'
        : '${type}_${emergencyId}_${DateTime.now().microsecondsSinceEpoch}';
  }

  Future<void> _enqueueReliableMessage(
    String type,
    Map<String, dynamic> data,
    String messageId,
  ) async {
    final ownerUid = FirebaseAuth.instance.currentUser?.uid;
    if (ownerUid == null || ownerUid.isEmpty) {
      throw StateError('No se puede encolar un mensaje crítico sin sesión Firebase.');
    }
    final envelope = <String, dynamic>{
      'messageId': messageId,
      'ownerUid': ownerUid,
      'type': type,
      'data': data,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    };
    await _storage.enqueueCriticalMessage(envelope);
  }

  /// Persiste y transmite un mensaje crítico sin interpretar la cola como ACK.
  Future<void> emitReliable(String type, Map<String, dynamic> data) async {
    final messageId = _reliableMessageId(type, data);
    await _enqueueReliableMessage(type, data, messageId);
    await _flushPendingCriticalMessages();
  }

  /// Espera confirmación del servidor para un SOS concreto.
  /// Ante timeout/rechazo devuelve false y conserva el mensaje en la outbox.
  Future<bool> emitReliableAndWaitForAck(
    String type,
    Map<String, dynamic> data, {
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final emergencyId = data['emergencyId']?.toString();
    const acknowledgedTypes = {
      'emergency_activated',
      'emergency_resolved',
      'emergency_cancelled',
      'mobile_reinforcements_request',
      'emergency_finalization_rejected',
    };
    if (!acknowledgedTypes.contains(type) ||
        emergencyId == null ||
        emergencyId.isEmpty) {
      throw ArgumentError('Tipo de mensaje crítico o emergencyId inválido: $type');
    }

    final messageId = _reliableMessageId(type, data);
    return _acknowledgements.waitForAck(
      messageId: messageId,
      emergencyId: emergencyId,
      timeout: timeout,
      send: () async {
        await _enqueueReliableMessage(type, data, messageId);
        await _flushPendingCriticalMessages();
      },
    );
  }

  Future<void> _flushPendingCriticalMessages() async {
    if (!isConnected) return;
    final ownerUid = FirebaseAuth.instance.currentUser?.uid;
    if (ownerUid == null || ownerUid.isEmpty || ownerUid != _socketOwnerUid) return;
    // La outbox se lee únicamente en el ámbito de la cuenta autenticada actual.
    // Los mensajes de otras cuentas nunca se transmiten con el token de esta sesión.
    // Si otro vaciado está en curso, esperar a que termine para no dejar un SOS
    // recién encolado esperando únicamente al siguiente temporizador periódico.
    while (_isFlushingOutbox && isConnected) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    if (!isConnected) return;
    _isFlushingOutbox = true;
    try {
      await _storage.migrateLegacyCriticalMessagesForUid(ownerUid);
      final pending = await _storage.getPendingCriticalMessages(ownerUid: ownerUid);
      for (final item in pending) {
        if (!isConnected) break;
        final data = item['data'];
        if (data is! Map) continue;
        final payload = <String, dynamic>{
          'type': item['type'],
          ...Map<String, dynamic>.from(data),
          'messageId': item['messageId'],
          'timestamp': item['createdAt'] ?? DateTime.now().toUtc().toIso8601String(),
        };
        _socket!.emit('message', payload);
      }
    } catch (e) {
      print('⚠️ No se pudo vaciar la cola SOS: $e');
    } finally {
      _isFlushingOutbox = false;
    }
  }

  Future<bool> testConnection(String url, {bool isFallback = false}) async {
    final allowed = isFallback
        ? DashboardEndpointPolicy.configured.isTrustedFallback(url)
        : DashboardEndpointPolicy.configured.isTrustedPrimary(url);
    if (!allowed) {
      print('🔒 Prueba de conexión bloqueada: endpoint no autorizado.');
      return false;
    }
    final completer = Completer<bool>();
    io.Socket? testSocket;

    try {
      print('🧪 Probando conexión autenticada a: $url/mobile');
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return false;
      final token = await user.getIdToken();
      if (token == null || token.isEmpty) return false;
      testSocket = io.io(
        '$url/mobile',
        io.OptionBuilder()
            .setTransports(['websocket'])
            .setAuth({'firebaseIdToken': token})
            .enableForceNew()
            .build(),
      );

      testSocket.onConnect((_) {
        print('✅ Prueba de conexión exitosa');
        if (!completer.isCompleted) completer.complete(true);
        testSocket?.disconnect();
      });

      testSocket.onConnectError((err) {
        print('❌ Error en prueba de conexión: $err');
        if (!completer.isCompleted) completer.complete(false);
        testSocket?.disconnect();
      });

      testSocket.onError((err) {
        print('❌ Error de socket en prueba: $err');
        if (!completer.isCompleted) completer.complete(false);
        testSocket?.disconnect();
      });

      // Timeout de 5 segundos
      Timer(const Duration(seconds: 5), () {
        if (!completer.isCompleted) {
          print('⏳ Tiempo de espera agotado para la prueba de conexión');
          completer.complete(false);
          testSocket?.disconnect();
        }
      });

      return await completer.future;
    } catch (e) {
      print('❌ Error inesperado en testConnection: $e');
      return false;
    }
  }

  void disconnect() {
    _manualDisconnect = true;
    _connectionWatchdogTimer?.cancel();
    _connectTimer?.cancel();
    _tokenRefreshTimer?.cancel();
    _outboxRetryTimer?.cancel();
    _socket?.disconnect();
    _socket = null;
    _socketOwnerUid = null;
  }
}
