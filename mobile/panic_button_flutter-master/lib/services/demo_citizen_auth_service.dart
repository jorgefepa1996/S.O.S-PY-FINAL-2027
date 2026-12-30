import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Autenticación local exclusiva del modo demostración.
///
/// Solo admite datos ficticios. Las contraseñas nunca se guardan en claro;
/// las cuentas y la sesión permanecen en el dispositivo mediante
/// SharedPreferences. No crea usuarios Firebase ni contacta al backend.
class DemoCitizenAuthService {
  DemoCitizenAuthService({SharedPreferences? preferences})
      : _preferences = preferences;

  static const String _accountsKey = 'sospy_demo_citizen_accounts_v1';
  static const String _sessionKey = 'sospy_demo_citizen_session_v1';
  static const int _iterations = 12000;

  final SharedPreferences? _preferences;
  Future<SharedPreferences> get _store async =>
      _preferences ?? SharedPreferences.getInstance();

  String _normalizeCi(String value) => value.replaceAll(RegExp(r'\D'), '');

  String _normalizeEmail(String value) => value.trim().toLowerCase();

  List<Map<String, dynamic>> _readAccounts(SharedPreferences store) {
    final raw = store.getString(_accountsKey);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('El registro demo local está dañado.');
    }
    return decoded
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<void> _writeAccounts(
    SharedPreferences store,
    List<Map<String, dynamic>> accounts,
  ) async {
    final saved = await store.setString(_accountsKey, jsonEncode(accounts));
    if (!saved) throw StateError('No se pudo guardar la cuenta demo.');
  }

  Uint8List _randomBytes(int length) {
    final random = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(length, (_) => random.nextInt(256)),
    );
  }

  String _toHex(List<int> bytes) =>
      bytes.map((value) => value.toRadixString(16).padLeft(2, '0')).join();

  Uint8List _fromHex(String value) {
    if (value.length.isOdd || !RegExp(r'^[0-9a-f]+$').hasMatch(value)) {
      throw const FormatException('Credencial demo inválida.');
    }
    return Uint8List.fromList([
      for (var i = 0; i < value.length; i += 2)
        int.parse(value.substring(i, i + 2), radix: 16),
    ]);
  }

  Uint8List _derivePassword(String password, Uint8List salt) {
    final passwordBytes = utf8.encode(password);
    final block = Uint8List(salt.length + 4)..setRange(0, salt.length, salt);
    block[block.length - 1] = 1;
    final hmac = Hmac(sha256, passwordBytes);
    var u = Uint8List.fromList(hmac.convert(block).bytes);
    final result = Uint8List.fromList(u);
    for (var round = 1; round < _iterations; round++) {
      u = Uint8List.fromList(hmac.convert(u).bytes);
      for (var i = 0; i < result.length; i++) {
        result[i] ^= u[i];
      }
    }
    return result;
  }

  bool _constantTimeEquals(List<int> left, List<int> right) {
    if (left.length != right.length) return false;
    var difference = 0;
    for (var i = 0; i < left.length; i++) {
      difference |= left[i] ^ right[i];
    }
    return difference == 0;
  }

  Map<String, dynamic> _publicProfile(Map<String, dynamic> account) => {
        'uid': account['uid'],
        'dni': account['dni'],
        'fullName': account['fullName'],
        'email': account['email'],
        'phone': account['phone'],
        'emergencyContact': account['emergencyContact'],
        'contacts': account['contacts'],
        'createdAt': account['createdAt'],
        'bloodType': 'No especificado',
        'shareMedical': false,
        'demo': true,
      };

  /// Crea una cuenta ficticia local. Lanza ArgumentError si los datos básicos
  /// no son válidos y StateError si CI/correo ya están registrados en demo.
  Future<Map<String, dynamic>> register({
    required String ci,
    required String fullName,
    required String email,
    required String phone,
    required String emergencyName,
    required String emergencyPhone,
    required String password,
  }) async {
    final normalizedCi = _normalizeCi(ci);
    final normalizedEmail = _normalizeEmail(email);
    if (normalizedCi.isEmpty) {
      throw ArgumentError('La cédula debe contener números.');
    }
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$')
        .hasMatch(normalizedEmail)) {
      throw ArgumentError('El correo electrónico no es válido.');
    }
    if (fullName.trim().isEmpty || phone.trim().isEmpty ||
        emergencyName.trim().isEmpty || emergencyPhone.trim().isEmpty) {
      throw ArgumentError('Completa todos los datos obligatorios.');
    }
    if (password.length < 6) {
      throw ArgumentError('La contraseña debe tener al menos 6 caracteres.');
    }

    final store = await _store;
    final accounts = _readAccounts(store);
    final duplicate = accounts.any((account) =>
        account['dni'] == normalizedCi ||
        account['email'] == normalizedEmail);
    if (duplicate) {
      throw StateError('demo-account-already-in-use');
    }

    final salt = _randomBytes(16);
    final uid = 'demo_${_toHex(_randomBytes(16))}';
    final profile = <String, dynamic>{
      'uid': uid,
      'dni': normalizedCi,
      'fullName': fullName.trim(),
      'email': normalizedEmail,
      'phone': phone.trim(),
      'emergencyContact': {
        'name': emergencyName.trim(),
        'phone': emergencyPhone.trim(),
      },
      'contacts': [
        {
          'name': emergencyName.trim(),
          'phone': emergencyPhone.trim(),
          'role': 'Contacto de Emergencia Principal',
        },
      ],
      'createdAt': DateTime.now().toIso8601String(),
      'passwordSalt': _toHex(salt),
      'passwordHash': _toHex(_derivePassword(password, salt)),
    };

    accounts.add(profile);
    await _writeAccounts(store, accounts);
    final sessionSaved = await store.setString(_sessionKey, uid);
    if (!sessionSaved) {
      accounts.removeWhere((account) => account['uid'] == uid);
      await _writeAccounts(store, accounts);
      throw StateError('No se pudo iniciar la sesión demo.');
    }
    return _publicProfile(profile);
  }

  /// Inicia sesión usando CI o correo electrónico y contraseña.
  Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) async {
    final value = identifier.trim();
    if (value.isEmpty || password.isEmpty) {
      throw ArgumentError('Ingresa CI/correo y contraseña.');
    }
    final store = await _store;
    final accounts = _readAccounts(store);
    final normalizedEmail = _normalizeEmail(value);
    final normalizedCi = _normalizeCi(value);
    Map<String, dynamic>? account;
    for (final candidate in accounts) {
      if (candidate['email'] == normalizedEmail ||
          (normalizedCi.isNotEmpty && candidate['dni'] == normalizedCi)) {
        account = candidate;
        break;
      }
    }
    if (account == null) throw StateError('demo-user-not-found');

    final salt = _fromHex(account['passwordSalt'] as String);
    final expected = _fromHex(account['passwordHash'] as String);
    final actual = _derivePassword(password, salt);
    if (!_constantTimeEquals(expected, actual)) {
      throw StateError('demo-wrong-password');
    }

    final saved = await store.setString(_sessionKey, account['uid'] as String);
    if (!saved) throw StateError('No se pudo guardar la sesión demo.');
    return _publicProfile(account);
  }

  /// Restablece una contraseña de una cuenta ficticia local.
  /// La validación CI+correo solo es apropiada para cuentas de demostración;
  /// no equivale a verificar identidad para una cuenta institucional.
  Future<void> resetPassword({
    required String ci,
    required String email,
    required String newPassword,
  }) async {
    final normalizedCi = _normalizeCi(ci);
    final normalizedEmail = _normalizeEmail(email);
    if (normalizedCi.isEmpty || normalizedEmail.isEmpty) {
      throw ArgumentError('Ingresa CI y correo electrónico.');
    }
    if (!RegExp(r'^[^\\s@]+@[^\\s@]+\\.[^\\s@]{2,}
    final store = await _store;
    final uid = store.getString(_sessionKey);
    if (uid == null) return null;
    for (final account in _readAccounts(store)) {
      if (account['uid'] == uid) return _publicProfile(account);
    }
    await store.remove(_sessionKey);
    return null;
  }

  Future<void> signOut() async {
    final store = await _store;
    await store.remove(_sessionKey);
  }
}
).hasMatch(normalizedEmail)) {
      throw ArgumentError('El correo electrónico no es válido.');
    }
    if (newPassword.length < 6) {
      throw ArgumentError('La nueva contraseña debe tener al menos 6 caracteres.');
    }

    final store = await _store;
    final accounts = _readAccounts(store);
    final index = accounts.indexWhere((account) =>
        account['dni'] == normalizedCi && account['email'] == normalizedEmail);
    if (index < 0) throw StateError('demo-recovery-account-not-found');

    final salt = _randomBytes(16);
    accounts[index] = {
      ...accounts[index],
      'passwordSalt': _toHex(salt),
      'passwordHash': _toHex(_derivePassword(newPassword, salt)),
    };
    await _writeAccounts(store, accounts);
    await store.remove(_sessionKey);
  }

  Future<Map<String, dynamic>?> currentProfile() async {
    final store = await _store;
    final uid = store.getString(_sessionKey);
    if (uid == null) return null;
    for (final account in _readAccounts(store)) {
      if (account['uid'] == uid) return _publicProfile(account);
    }
    await store.remove(_sessionKey);
    return null;
  }

  Future<void> signOut() async {
    final store = await _store;
    await store.remove(_sessionKey);
  }
}
