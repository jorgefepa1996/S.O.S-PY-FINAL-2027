import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class PoliceDemoVault {
  Future<String?> read();
  Future<void> write(String value);
  Future<void> delete();
}

class SecurePoliceDemoVault implements PoliceDemoVault {
  SecurePoliceDemoVault({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();
  static const _key = 'sospy.police.demo.account.v1';
  final FlutterSecureStorage _storage;
  @override Future<String?> read() => _storage.read(key: _key);
  @override Future<void> write(String value) => _storage.write(key: _key, value: value);
  @override Future<void> delete() => _storage.delete(key: _key);
}

class PoliceDemoAccount {
  const PoliceDemoAccount({required this.name, required this.badgeCode, required this.email});
  final String name;
  final String badgeCode;
  final String email;
  Map<String, dynamic> toJson() => {'name': name, 'badgeCode': badgeCode, 'email': email};
  factory PoliceDemoAccount.fromJson(Map<String, dynamic> json) => PoliceDemoAccount(
    name: json['name'] as String, badgeCode: json['badgeCode'] as String, email: json['email'] as String,
  );
}

/// Autenticación local exclusiva de demostración; nunca crea identidades Firebase.
class PoliceDemoAuthService {
  PoliceDemoAuthService({PoliceDemoVault? vault, String Function()? saltFactory})
      : _vault = vault ?? SecurePoliceDemoVault(), _saltFactory = saltFactory ?? _newSalt;
  final PoliceDemoVault _vault;
  final String Function() _saltFactory;

  static String _newSalt() {
    final random = Random.secure();
    return List<int>.generate(16, (_) => random.nextInt(256))
        .map((v) => v.toRadixString(16).padLeft(2, '0')).join();
  }
  String _digest(String salt, String password) => sha256.convert(utf8.encode('$salt:$password')).toString();

  Future<Map<String, dynamic>?> _readState() async {
    final raw = await _vault.read();
    if (raw == null || raw.isEmpty) return null;
    try {
      final value = jsonDecode(raw);
      if (value is! Map<String, dynamic> || value['account'] is! Map<String, dynamic> ||
          value['salt'] is! String || value['passwordDigest'] is! String ||
          value['authenticated'] is! bool) throw const FormatException();
      return value;
    } on FormatException {
      throw StateError('Los datos locales demo están dañados. Vuelva a registrar la cuenta.');
    }
  }

  Future<PoliceDemoAccount> register({required String name, required String badgeCode,
    required String email, required String password}) async {
    final normalizedName = name.trim();
    final normalizedBadge = badgeCode.trim().toUpperCase();
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedName.length < 3) throw ArgumentError('Ingrese un nombre ficticio de al menos 3 caracteres.');
    if (!RegExp(r'^DEMO-[A-Z0-9-]{3,20}$').hasMatch(normalizedBadge)) {
      throw ArgumentError('El código debe comenzar con DEMO- (ej.: DEMO-001).');
    }
    if (!RegExp(r'^[^@\s]+@demo\.invalid$').hasMatch(normalizedEmail)) {
      throw ArgumentError('Use un correo ficticio terminado en @demo.invalid.');
    }
    if (password.length < 6) throw ArgumentError('La contraseña demo debe tener al menos 6 caracteres.');
    if (await _readState() != null) throw StateError('Ya existe una cuenta policial demo en este dispositivo. Inicie sesión.');
    final salt = _saltFactory();
    final account = PoliceDemoAccount(name: normalizedName, badgeCode: normalizedBadge, email: normalizedEmail);
    await _write(account, salt, _digest(salt, password), true);
    return account;
  }

  Future<PoliceDemoAccount> signIn({required String identifier, required String password}) async {
    final state = await _readState();
    if (state == null) throw StateError('No hay una cuenta demo registrada en este dispositivo.');
    final account = PoliceDemoAccount.fromJson(Map<String, dynamic>.from(state['account'] as Map));
    final key = identifier.trim().toLowerCase();
    final identityMatches = key == account.email || key == account.badgeCode.toLowerCase();
    if (!identityMatches || _digest(state['salt'] as String, password) != state['passwordDigest']) {
      throw StateError('Código/correo o contraseña incorrectos.');
    }
    await _write(account, state['salt'] as String, state['passwordDigest'] as String, true);
    return account;
  }

  Future<PoliceDemoAccount?> restoreSession() async {
    final state = await _readState();
    if (state == null || state['authenticated'] != true) return null;
    return PoliceDemoAccount.fromJson(Map<String, dynamic>.from(state['account'] as Map));
  }

  Future<void> signOut() async {
    final state = await _readState();
    if (state == null) return;
    await _write(PoliceDemoAccount.fromJson(Map<String, dynamic>.from(state['account'] as Map)),
      state['salt'] as String, state['passwordDigest'] as String, false);
  }

  Future<void> _write(PoliceDemoAccount account, String salt, String digest, bool authenticated) =>
      _vault.write(jsonEncode({'account': account.toJson(), 'salt': salt,
        'passwordDigest': digest, 'authenticated': authenticated}));
}
