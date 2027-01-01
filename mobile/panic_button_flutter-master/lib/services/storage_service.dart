import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'dashboard_endpoint_policy.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  late SharedPreferences _prefs;
  // Serializa las operaciones read-modify-write de la cola crítica.
  Future<void> _pendingMessageMutation = Future<void>.value();

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    // Esta compilación es exclusivamente institucional: eliminar cualquier
    // preferencia de simulación heredada antes de inicializar Firebase.
    await _prefs.remove(_keyIsSimulationMode);
    // Migración de seguridad: elimina credenciales heredadas guardadas en texto
    // plano por versiones anteriores. La sesión Firebase se conserva aparte.
    await _prefs.remove(_keyBiometricCi);
    await _prefs.remove(_keyBiometricPass);
  }
  Future<void> reload() async {
    await _prefs.reload();
  }

  // Dashboard Config
  static const String _keyDashboardUrl = 'dashboard_url';
  static const String _keyDashboardToken = 'dashboard_token';
  static const String _keyLocalDashboardUrl = 'local_dashboard_url';

  Future<void> saveDashboardConfig(String url) async {
    final normalized = url.trim();
    if (!DashboardEndpointPolicy.configured.isTrustedPrimary(normalized)) {
      throw ArgumentError(
        'El servidor no está autorizado en esta compilación. Se requiere la URL HTTPS aprobada por ORIÓN PY.',
      );
    }
    await _prefs.setString(_keyDashboardUrl, normalized);
    // El cliente se autentica con Firebase ID token; no guardar API keys
    // manuales ni credenciales de servidor en SharedPreferences.
    await _prefs.remove(_keyDashboardToken);
  }

  Future<void> saveLocalDashboardUrl(String url) async {
    final normalized = url.trim();
    if (normalized.isEmpty) {
      await _prefs.remove(_keyLocalDashboardUrl);
      return;
    }
    if (!DashboardEndpointPolicy.configured.isTrustedFallback(normalized)) {
      throw ArgumentError('El servidor alternativo no está autorizado para esta compilación.');
    }
    await _prefs.setString(_keyLocalDashboardUrl, normalized);
  }

  String get dashboardUrl {
    final saved = _prefs.getString(_keyDashboardUrl) ?? '';
    if (DashboardEndpointPolicy.configured.isTrustedPrimary(saved)) return saved;
    return DashboardEndpointPolicy.configured.primaryBaseUrl;
  }

  String get localDashboardUrl {
    final saved = _prefs.getString(_keyLocalDashboardUrl) ?? '';
    if (DashboardEndpointPolicy.configured.isTrustedFallback(saved)) return saved;
    return DashboardEndpointPolicy.configured.fallbackBaseUrl;
  }

  String get dashboardToken => '';

  // Security Code
  static const String _keySecurityCode = 'security_code';

  Future<void> saveSecurityCode(String code) async {
    if (code.length != 6 || int.tryParse(code) == null) {
      throw ArgumentError('El PIN debe contener exactamente 6 dígitos');
    }
    await _prefs.setString(_keySecurityCode, code);
  }

  // Los PIN heredados de 4 dígitos y el antiguo valor por defecto 1234
  // no se aceptan: el usuario debe configurar un PIN nuevo de 6 dígitos.
  String get securityCode {
    final stored = _prefs.getString(_keySecurityCode) ?? '';
    return stored.length == 6 && int.tryParse(stored) != null ? stored : '';
  }

  // Biometrics
  static const String _keyUseBiometrics = 'use_biometrics';
  static const String _keyBiometricCi = 'biometric_ci';
  static const String _keyBiometricPass = 'biometric_pass';

  Future<void> setUseBiometrics(bool value) async {
    await _prefs.setBool(_keyUseBiometrics, value);
    if (!value) {
      await _prefs.remove(_keyBiometricCi);
      await _prefs.remove(_keyBiometricPass);
    }
  }

  bool get useBiometrics => _prefs.getBool(_keyUseBiometrics) ?? false;

  // Nunca persistir CI ni contraseñas para habilitar biometría.
  // La biometría únicamente desbloquea una sesión Firebase ya persistida.
  Future<void> clearBiometricCredentials() async {
    await _prefs.remove(_keyBiometricCi);
    await _prefs.remove(_keyBiometricPass);
    await _prefs.setBool(_keyUseBiometrics, false);
  }

  // User Profile
  static const String _keyUserProfile = 'user_profile';

  String? get userProfile => _prefs.getString(_keyUserProfile);

  Future<void> saveUserProfile(String profileJson) async {
    await _prefs.setString(_keyUserProfile, profileJson);
  }

  // Emergency Contacts
  static const String _keyContacts = 'emergency_contacts';

  String? get contacts => _prefs.getString(_keyContacts);

  Future<void> saveContacts(String contactsJson) async {
    await _prefs.setString(_keyContacts, contactsJson);
  }

  // Active Emergency State
  static const String _keyActiveEmergencyId = 'active_emergency_id';
  static const String _keyConfirmedEmergencyId = 'confirmed_emergency_id';

  Future<void> setActiveEmergencyId(String? id) async {
    if (id == null) {
      await _prefs.remove(_keyActiveEmergencyId);
    } else {
      await _prefs.setString(_keyActiveEmergencyId, id);
    }
  }

  String? get activeEmergencyId => _prefs.getString(_keyActiveEmergencyId);

  Future<void> markEmergencyDeliveryConfirmed(String emergencyId) async {
    if (emergencyId.trim().isEmpty) return;
    await _prefs.setString(_keyConfirmedEmergencyId, emergencyId);
  }

  String? get confirmedEmergencyId => _prefs.getString(_keyConfirmedEmergencyId);
  

  // Outbox local de mensajes críticos: permite reintentar alertas SOS sin conexión.
  static const String _keyPendingMessages = 'pending_critical_messages';

  String _pendingMessagesKeyForUid(String ownerUid) =>
      '${_keyPendingMessages}_${ownerUid.trim()}';

  Future<List<Map<String, dynamic>>> getPendingCriticalMessages({
    String? ownerUid,
  }) async {
    final key = ownerUid == null || ownerUid.trim().isEmpty
        ? _keyPendingMessages
        : _pendingMessagesKeyForUid(ownerUid);
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <Map<String, dynamic>>[];
      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (_) {
      return <Map<String, dynamic>>[];
    }
  }

  Future<void> savePendingCriticalMessages(
    List<Map<String, dynamic>> messages, {
    String? ownerUid,
  }) async {
    final key = ownerUid == null || ownerUid.trim().isEmpty
        ? _keyPendingMessages
        : _pendingMessagesKeyForUid(ownerUid);
    await _prefs.setString(key, jsonEncode(messages));
  }

  Future<void> _serializePendingMessageMutation(Future<void> Function() action) {
    final operation = _pendingMessageMutation.then((_) => action());
    _pendingMessageMutation = operation.catchError((Object _) {});
    return operation;
  }

  /// Migra solo mensajes legacy cuyo UID puede demostrarse desde el payload
  /// original. Los mensajes sin propietario verificable quedan aislados y nunca
  /// se transmiten con la sesión de otra persona.
  Future<void> migrateLegacyCriticalMessagesForUid(String ownerUid) {
    if (ownerUid.trim().isEmpty) return Future<void>.value();
    return _serializePendingMessageMutation(() async {
      final legacy = await getPendingCriticalMessages();
      if (legacy.isEmpty) return;

      final ownedEmergencyIds = <String>{};
      for (final item in legacy) {
        final data = item['data'];
        if (data is! Map) continue;
        final profile = data['userProfile'];
        final payloadUid = data['ownerUid']?.toString() ??
            (profile is Map ? profile['uid']?.toString() : null);
        final emergencyId = data['emergencyId']?.toString();
        if (payloadUid == ownerUid && emergencyId != null && emergencyId.isNotEmpty) {
          ownedEmergencyIds.add(emergencyId);
        }
      }

      final migratable = <Map<String, dynamic>>[];
      final retained = <Map<String, dynamic>>[];
      for (final item in legacy) {
        final data = item['data'];
        final profile = data is Map ? data['userProfile'] : null;
        final payloadUid = data is Map
            ? (data['ownerUid']?.toString() ??
                (profile is Map ? profile['uid']?.toString() : null))
            : null;
        final emergencyId = data is Map ? data['emergencyId']?.toString() : null;
        final provenOwner = payloadUid == ownerUid ||
            (payloadUid == null &&
                emergencyId != null &&
                ownedEmergencyIds.contains(emergencyId));
        if (provenOwner) {
          migratable.add({...item, 'ownerUid': ownerUid});
        } else {
          retained.add(item);
        }
      }

      if (migratable.isEmpty) return;
      final scoped = await getPendingCriticalMessages(ownerUid: ownerUid);
      for (final item in migratable) {
        final id = item['messageId'];
        final existingIndex = scoped.indexWhere((entry) => entry['messageId'] == id);
        if (existingIndex < 0) {
          scoped.add(item);
        } else if (item['type'] == 'location_update') {
          scoped[existingIndex] = item;
        }
      }
      await savePendingCriticalMessages(scoped, ownerUid: ownerUid);
      await savePendingCriticalMessages(retained);
    });
  }

  Future<void> enqueueCriticalMessage(Map<String, dynamic> message) {
    return _serializePendingMessageMutation(() async {
      final ownerUid = message['ownerUid']?.toString();
      if (ownerUid == null || ownerUid.trim().isEmpty) {
        throw ArgumentError('La cola crítica requiere ownerUid para aislar identidades');
      }
      final messages = await getPendingCriticalMessages(ownerUid: ownerUid);
      final id = message['messageId'];
      if (id != null) {
        final existingIndex = messages.indexWhere((item) => item['messageId'] == id);
        if (existingIndex >= 0) {
          // Ubicación: conservar el punto más reciente; activación SOS: el primero.
          if (message['type'] == 'location_update') {
            messages[existingIndex] = message;
            await savePendingCriticalMessages(messages, ownerUid: ownerUid);
          }
          return;
        }
      }
      messages.add(message);
      await savePendingCriticalMessages(messages, ownerUid: ownerUid);
    });
  }

  Future<void> acknowledgeCriticalMessage(
    String messageId, {
    String? emergencyId,
    String? ownerUid,
  }) {
    return _serializePendingMessageMutation(() async {
      final messages = await getPendingCriticalMessages(ownerUid: ownerUid);
      messages.removeWhere((item) {
        if (item['messageId'] != messageId) return false;
        if (emergencyId == null || emergencyId.isEmpty) return true;
        final payload = item['data'];
        return payload is Map && payload['emergencyId']?.toString() == emergencyId;
      });
      await savePendingCriticalMessages(messages, ownerUid: ownerUid);
    });
  }

  // Preferencias de captura de evidencias ciudadanas.
  static const String _keyEvidenceMode = 'sospy_evidence_mode';
  static const String _keyEvidenceFiles = 'sospy_evidence_files';
  static const String _keyActiveEvidence = 'sospy_active_evidence';

  String get evidenceMode => _prefs.getString(_keyEvidenceMode) ?? 'none';
  Future<void> saveEvidenceMode(String mode) async {
    const allowed = {'none', 'audio', 'video', 'audio_video'};
    if (!allowed.contains(mode)) throw ArgumentError('Modo de evidencia inválido');
    await _prefs.setString(_keyEvidenceMode, mode);
  }

  List<Map<String, dynamic>> get evidenceFiles {
    final raw = _prefs.getString(_keyEvidenceFiles);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <Map<String, dynamic>>[];
      return decoded.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
    } catch (_) { return <Map<String, dynamic>>[]; }
  }

  Future<void> saveEvidenceFile(Map<String, dynamic> evidence) async {
    final files = evidenceFiles;
    files.add(evidence);
    await _prefs.setString(_keyEvidenceFiles, jsonEncode(files));
  }

  Future<void> updateEvidenceFileByClientId(String clientEvidenceId, Map<String, dynamic> updates) async {
    final files = evidenceFiles;
    final index = files.indexWhere((item) => item['clientEvidenceId'] == clientEvidenceId);
    if (index < 0) return;
    files[index] = {...files[index], ...updates};
    await _prefs.setString(_keyEvidenceFiles, jsonEncode(files));
  }

  Future<void> saveActiveEvidence(Map<String, dynamic>? evidence) async {
    if (evidence == null) {
      await _prefs.remove(_keyActiveEvidence);
    } else {
      await _prefs.setString(_keyActiveEvidence, jsonEncode(evidence));
    }
  }

  Map<String, dynamic>? get activeEvidence {
    final raw = _prefs.getString(_keyActiveEvidence);
    if (raw == null || raw.isEmpty) return null;
    try { return Map<String, dynamic>.from(jsonDecode(raw)); } catch (_) { return null; }
  }

  // Last Shake Trigger (for de-duplication)
  static const String _keyLastShakeTrigger = 'last_shake_trigger_timestamp';

  Future<void> setLastShakeTrigger(int timestamp) async {
    await _prefs.setInt(_keyLastShakeTrigger, timestamp);
  }

  int get lastShakeTrigger => _prefs.getInt(_keyLastShakeTrigger) ?? 0;

  // Puente nativo Android: el BroadcastReceiver deja un gatillo temporal en
  // FlutterSharedPreferences cuando la app no tiene un isolate Dart activo.
  static const String _keyPendingPhysicalTrigger = 'pending_physical_trigger';
  static const String _keyPendingPhysicalTriggerAt = 'pending_physical_trigger_at';

  Future<String?> consumePendingPhysicalTrigger({
    Duration maxAge = const Duration(seconds: 30),
  }) async {
    await _prefs.reload();
    final trigger = _prefs.getString(_keyPendingPhysicalTrigger);
    final capturedAt = _prefs.getInt(_keyPendingPhysicalTriggerAt);
    await _prefs.remove(_keyPendingPhysicalTrigger);
    await _prefs.remove(_keyPendingPhysicalTriggerAt);

    if (trigger == null || capturedAt == null) return null;
    final ageMs = DateTime.now().millisecondsSinceEpoch - capturedAt;
    if (ageMs < 0 || ageMs > maxAge.inMilliseconds) return null;

    const supportedTriggers = {
      'volume_up_down_chord',
      'android_widget',
      'physical_power_button',
    };
    return supportedTriggers.contains(trigger) ? trigger : null;
  }
  
  // Emergency Start Time
  static const String _keyEmergencyStartTime = 'emergency_start_time';

  Future<void> setEmergencyStartTime(int? timestamp) async {
    if (timestamp == null) {
      await _prefs.remove(_keyEmergencyStartTime);
    } else {
      await _prefs.setInt(_keyEmergencyStartTime, timestamp);
    }
  }

  int? get emergencyStartTime => _prefs.getInt(_keyEmergencyStartTime);

  Future<void> clearUserData() async {
    await _prefs.remove(_keyContacts);
    await _prefs.remove(_keyUserProfile);
    await _prefs.remove(_keyActiveEmergencyId);
    await _prefs.remove(_keyConfirmedEmergencyId);
    await _prefs.remove(_keyEmergencyStartTime);
    await _prefs.remove(_keyPendingPhysicalTrigger);
    await _prefs.remove(_keyPendingPhysicalTriggerAt);
    // La outbox crítica no se borra: está aislada por UID y se reanudará
    // únicamente cuando vuelva a autenticarse el mismo propietario.
    // La configuración biométrica permanece; no contiene contraseñas ni CI.
  }

  // First Run / Onboarding
  static const String _keyIsFirstRun = 'is_first_run';

  bool get isFirstRun => _prefs.getBool(_keyIsFirstRun) ?? true;

  Future<void> setFirstRun(bool value) async {
    await _prefs.setBool(_keyIsFirstRun, value);
  }

  // Firebase Config (Parametric)
  static const String _keyFirebaseEnabled = 'firebase_enabled';

  bool get firebaseEnabled => _prefs.getBool(_keyFirebaseEnabled) ?? false; // Default to false for quota saving

  Future<void> setFirebaseEnabled(bool value) async {
    await _prefs.setBool(_keyFirebaseEnabled, value);
  }

  // Simulation Mode (for onboarding/testing)
  static const String _keyIsSimulationMode = 'is_simulation_mode';

  // Se conserva el getter por compatibilidad interna, pero el modo
  // simulación está deshabilitado en builds institucionales.
  bool get isSimulationMode => false;

  Future<void> setSimulationMode(bool value) async {
    await _prefs.remove(_keyIsSimulationMode);
  }
}
