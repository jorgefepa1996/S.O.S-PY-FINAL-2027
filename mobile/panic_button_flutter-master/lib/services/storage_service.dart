import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  late SharedPreferences _prefs;
  // Serializa las operaciones read-modify-write de la cola crítica.
  Future<void> _pendingMessageMutation = Future<void>.value();

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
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

  Future<void> saveDashboardConfig(String url, String token) async {
    await _prefs.setString(_keyDashboardUrl, url);
    await _prefs.setString(_keyDashboardToken, token);
  }

  Future<void> saveLocalDashboardUrl(String url) async {
    await _prefs.setString(_keyLocalDashboardUrl, url);
  }

  String get dashboardUrl => _prefs.getString(_keyDashboardUrl) ?? 'https://emergency-dashboard-utyi.onrender.com';
  String get localDashboardUrl => _prefs.getString(_keyLocalDashboardUrl) ?? 'http://10.0.2.2:3002';
  String get dashboardToken => _prefs.getString(_keyDashboardToken) ?? '';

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

  Future<void> setActiveEmergencyId(String? id) async {
    if (id == null) {
      await _prefs.remove(_keyActiveEmergencyId);
    } else {
      await _prefs.setString(_keyActiveEmergencyId, id);
    }
  }

  String? get activeEmergencyId => _prefs.getString(_keyActiveEmergencyId);
  

  // Outbox local de mensajes críticos: permite reintentar alertas SOS sin conexión.
  static const String _keyPendingMessages = 'pending_critical_messages';

  Future<List<Map<String, dynamic>>> getPendingCriticalMessages() async {
    final raw = _prefs.getString(_keyPendingMessages);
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
    List<Map<String, dynamic>> messages,
  ) async {
    await _prefs.setString(_keyPendingMessages, jsonEncode(messages));
  }

  Future<void> _serializePendingMessageMutation(Future<void> Function() action) {
    final operation = _pendingMessageMutation.then((_) => action());
    _pendingMessageMutation = operation.catchError((Object _) {});
    return operation;
  }

  Future<void> enqueueCriticalMessage(Map<String, dynamic> message) {
    return _serializePendingMessageMutation(() async {
      final messages = await getPendingCriticalMessages();
      final id = message['messageId'];
      if (id != null) {
        final existingIndex = messages.indexWhere((item) => item['messageId'] == id);
        if (existingIndex >= 0) {
          // Ubicación: conservar el punto más reciente; activación SOS: el primero.
          if (message['type'] == 'location_update') {
            messages[existingIndex] = message;
            await _prefs.setString(_keyPendingMessages, jsonEncode(messages));
          }
          return;
        }
      }
      messages.add(message);
      await _prefs.setString(_keyPendingMessages, jsonEncode(messages));
    });
  }

  Future<void> acknowledgeCriticalMessage(
    String messageId, {String? emergencyId}
  ) {
    return _serializePendingMessageMutation(() async {
      final messages = await getPendingCriticalMessages();
      messages.removeWhere((item) {
        if (item['messageId'] != messageId) return false;
        if (emergencyId == null || emergencyId.isEmpty) return true;
        final payload = item['data'];
        return payload is Map && payload['emergencyId']?.toString() == emergencyId;
      });
      await _prefs.setString(_keyPendingMessages, jsonEncode(messages));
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
    await _prefs.remove(_keyActiveEmergencyId);
    await _prefs.remove(_keyEmergencyStartTime);
    // No borramos la configuración biométrica aquí si queremos que persista 
    // para el próximo login, solo la borramos si el usuario lo pide o si
    // falla la autenticación repetidamente.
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

  bool get isSimulationMode => _prefs.getBool(_keyIsSimulationMode) ?? false;

  Future<void> setSimulationMode(bool value) async {
    await _prefs.setBool(_keyIsSimulationMode, value);
  }
}
).hasMatch(code)) {
      throw ArgumentError('El PIN debe contener exactamente 6 dígitos');
    }
    await _prefs.setString(_keySecurityCode, code);
  }

  // Los PIN heredados de 4 dígitos y el antiguo valor por defecto 1234
  // no se aceptan: el usuario debe configurar un PIN nuevo de 6 dígitos.
  String get securityCode {
    final stored = _prefs.getString(_keySecurityCode) ?? '';
    return RegExp(r'^\\d{6}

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

  Future<void> setActiveEmergencyId(String? id) async {
    if (id == null) {
      await _prefs.remove(_keyActiveEmergencyId);
    } else {
      await _prefs.setString(_keyActiveEmergencyId, id);
    }
  }

  String? get activeEmergencyId => _prefs.getString(_keyActiveEmergencyId);
  

  // Outbox local de mensajes críticos: permite reintentar alertas SOS sin conexión.
  static const String _keyPendingMessages = 'pending_critical_messages';

  Future<List<Map<String, dynamic>>> getPendingCriticalMessages() async {
    final raw = _prefs.getString(_keyPendingMessages);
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
    List<Map<String, dynamic>> messages,
  ) async {
    await _prefs.setString(_keyPendingMessages, jsonEncode(messages));
  }

  Future<void> _serializePendingMessageMutation(Future<void> Function() action) {
    final operation = _pendingMessageMutation.then((_) => action());
    _pendingMessageMutation = operation.catchError((Object _) {});
    return operation;
  }

  Future<void> enqueueCriticalMessage(Map<String, dynamic> message) {
    return _serializePendingMessageMutation(() async {
      final messages = await getPendingCriticalMessages();
      final id = message['messageId'];
      if (id != null) {
        final existingIndex = messages.indexWhere((item) => item['messageId'] == id);
        if (existingIndex >= 0) {
          // Ubicación: conservar el punto más reciente; activación SOS: el primero.
          if (message['type'] == 'location_update') {
            messages[existingIndex] = message;
            await _prefs.setString(_keyPendingMessages, jsonEncode(messages));
          }
          return;
        }
      }
      messages.add(message);
      await _prefs.setString(_keyPendingMessages, jsonEncode(messages));
    });
  }

  Future<void> acknowledgeCriticalMessage(
    String messageId, {String? emergencyId}
  ) {
    return _serializePendingMessageMutation(() async {
      final messages = await getPendingCriticalMessages();
      messages.removeWhere((item) {
        if (item['messageId'] != messageId) return false;
        if (emergencyId == null || emergencyId.isEmpty) return true;
        final payload = item['data'];
        return payload is Map && payload['emergencyId']?.toString() == emergencyId;
      });
      await _prefs.setString(_keyPendingMessages, jsonEncode(messages));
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
    await _prefs.remove(_keyActiveEmergencyId);
    await _prefs.remove(_keyEmergencyStartTime);
    // No borramos la configuración biométrica aquí si queremos que persista 
    // para el próximo login, solo la borramos si el usuario lo pide o si
    // falla la autenticación repetidamente.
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

  bool get isSimulationMode => _prefs.getBool(_keyIsSimulationMode) ?? false;

  Future<void> setSimulationMode(bool value) async {
    await _prefs.setBool(_keyIsSimulationMode, value);
  }
}
).hasMatch(stored) ? stored : '';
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

  Future<void> setActiveEmergencyId(String? id) async {
    if (id == null) {
      await _prefs.remove(_keyActiveEmergencyId);
    } else {
      await _prefs.setString(_keyActiveEmergencyId, id);
    }
  }

  String? get activeEmergencyId => _prefs.getString(_keyActiveEmergencyId);
  

  // Outbox local de mensajes críticos: permite reintentar alertas SOS sin conexión.
  static const String _keyPendingMessages = 'pending_critical_messages';

  Future<List<Map<String, dynamic>>> getPendingCriticalMessages() async {
    final raw = _prefs.getString(_keyPendingMessages);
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
    List<Map<String, dynamic>> messages,
  ) async {
    await _prefs.setString(_keyPendingMessages, jsonEncode(messages));
  }

  Future<void> _serializePendingMessageMutation(Future<void> Function() action) {
    final operation = _pendingMessageMutation.then((_) => action());
    _pendingMessageMutation = operation.catchError((Object _) {});
    return operation;
  }

  Future<void> enqueueCriticalMessage(Map<String, dynamic> message) {
    return _serializePendingMessageMutation(() async {
      final messages = await getPendingCriticalMessages();
      final id = message['messageId'];
      if (id != null) {
        final existingIndex = messages.indexWhere((item) => item['messageId'] == id);
        if (existingIndex >= 0) {
          // Ubicación: conservar el punto más reciente; activación SOS: el primero.
          if (message['type'] == 'location_update') {
            messages[existingIndex] = message;
            await _prefs.setString(_keyPendingMessages, jsonEncode(messages));
          }
          return;
        }
      }
      messages.add(message);
      await _prefs.setString(_keyPendingMessages, jsonEncode(messages));
    });
  }

  Future<void> acknowledgeCriticalMessage(
    String messageId, {String? emergencyId}
  ) {
    return _serializePendingMessageMutation(() async {
      final messages = await getPendingCriticalMessages();
      messages.removeWhere((item) {
        if (item['messageId'] != messageId) return false;
        if (emergencyId == null || emergencyId.isEmpty) return true;
        final payload = item['data'];
        return payload is Map && payload['emergencyId']?.toString() == emergencyId;
      });
      await _prefs.setString(_keyPendingMessages, jsonEncode(messages));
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
    await _prefs.remove(_keyActiveEmergencyId);
    await _prefs.remove(_keyEmergencyStartTime);
    // No borramos la configuración biométrica aquí si queremos que persista 
    // para el próximo login, solo la borramos si el usuario lo pide o si
    // falla la autenticación repetidamente.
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

  bool get isSimulationMode => _prefs.getBool(_keyIsSimulationMode) ?? false;

  Future<void> setSimulationMode(bool value) async {
    await _prefs.setBool(_keyIsSimulationMode, value);
  }
}
