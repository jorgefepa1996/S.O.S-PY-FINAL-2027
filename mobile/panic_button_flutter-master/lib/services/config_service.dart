import 'storage_service.dart';

class ConfigService {
  static final ConfigService _instance = ConfigService._internal();
  factory ConfigService() => _instance;
  ConfigService._internal();

  final _storage = StorageService();

  /// Determina si la App debe interactuar con Firebase (Firestore)
  late bool _firebaseEnabled;
  bool get firebaseEnabled => _firebaseEnabled;

  void init() {
    _firebaseEnabled = _storage.firebaseEnabled;
    print('🔧 ConfigService: Firebase ${firebaseEnabled ? "activado" : "desactivado (MODO OFFLINE)"}');
  }

  /// Determina si se deben registrar logs de auditoría localmente o en la web
  bool auditEnabled = false;

  Future<void> setFirebaseEnabled(bool value) async {
    _firebaseEnabled = value;
    await _storage.setFirebaseEnabled(value);
    print('🔧 ConfigService: Firebase ${value ? "activado" : "desactivado (MODO OFFLINE)"}');
  }
}
