import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Identidad y servidor a los que pertenece una cola local.
/// El servidor se normaliza a un origen HTTPS, nunca a una ruta arbitraria.
class PoliceOutboxScope {
  final String uid;
  final String serverOrigin;

  PoliceOutboxScope._(this.uid, this.serverOrigin);

  factory PoliceOutboxScope({required String uid, required String serverOrigin}) {
    final normalizedUid = uid.trim();
    final uri = Uri.tryParse(serverOrigin.trim());
    if (normalizedUid.isEmpty ||
        uri == null ||
        uri.scheme.toLowerCase() != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        (uri.hasPort && uri.port != 443) ||
        (uri.path.isNotEmpty && uri.path != '/') ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw ArgumentError('Se requiere UID y origen HTTPS institucional válido para aislar la cola.');
    }
    return PoliceOutboxScope._(
      normalizedUid,
      Uri(scheme: 'https', host: uri.host.toLowerCase()).origin,
    );
  }

  /// Espacio de almacenamiento independiente por agente y servidor.
  String get storageKey {
    final identity = base64Url.encode(utf8.encode('$uid|$serverOrigin')).replaceAll('=', '');
    return 'sospy_police_outbox_v2_$identity';
  }

  @override
  bool operator ==(Object other) =>
      other is PoliceOutboxScope &&
      other.uid == uid &&
      other.serverOrigin == serverOrigin;

  @override
  int get hashCode => Object.hash(uid, serverOrigin);
}

/// Contrato pequeño para permitir pruebas deterministas sin plugins nativos.
abstract interface class PoliceOutboxStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class SecurePoliceOutboxStore implements PoliceOutboxStore {
  final FlutterSecureStorage storage;
  const SecurePoliceOutboxStore([this.storage = const FlutterSecureStorage()]);

  @override
  Future<String?> read(String key) => storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => storage.delete(key: key);
}

class PoliceOutboxResult {
  final int sent;
  final int discarded;
  final int pending;
  const PoliceOutboxResult(this.sent, this.discarded, this.pending);
}

class PoliceOutbox {
  static bool _isAllowedAction(String method, String path, Map body) {
    final segments = path.split('/');
    if (segments.length != 7 ||
        segments[1] != 'api' || segments[2] != 'police' ||
        segments[3] != 'mobile' || segments[4] != 'assignments' ||
        !RegExp(r'^asg_[A-Za-z0-9-]{20,50}
      return false;
    }
    if (segments[6] == 'ack') {
      return method == 'POST' && body.keys.every((key) => key == 'clientEventId');
    }
    if (segments[6] != 'status') return false;
    final status = body['status'];
    return method == 'PATCH' && status is String &&
        (status == 'en_route' || status == 'on_scene') &&
        body.keys.every((key) => key == 'status' || key == 'clientEventId');
  }

  static bool _isAllowedLocation(Map body) {
    if (body.length != 1 || !body.containsKey('location')) return false;
    final location = body['location'];
    if (location is! Map ||
        !location.keys.every((key) =>
            key == 'latitude' || key == 'longitude' || key == 'accuracy' ||
            key == 'source' || key == 'capturedAt')) {
      return false;
    }
    final latitude = location['latitude'];
    final longitude = location['longitude'];
    final accuracy = location['accuracy'];
    final source = location['source'];
    final capturedAt = location['capturedAt'];
    final parsedCapturedAt =
        capturedAt is String ? DateTime.tryParse(capturedAt) : null;
    final latestAllowedTime = DateTime.now().toUtc().add(const Duration(minutes: 5));
    return latitude is num && latitude.isFinite &&
        latitude >= -90 && latitude <= 90 &&
        longitude is num && longitude.isFinite &&
        longitude >= -180 && longitude <= 180 &&
        (accuracy == null || (accuracy is num && accuracy.isFinite && accuracy >= 0)) &&
        source is String &&
        const {'gps', 'network', 'fused', 'manual', 'unknown'}.contains(source) &&
        parsedCapturedAt != null &&
        !parsedCapturedAt.toUtc().isAfter(latestAllowedTime);
  }

  static bool _isValidStoredItem(Map<String, dynamic> item) {
    if (item['kind'] == 'action') {
      return _isAllowedAction(item['method'] as String, item['path'] as String, item['body'] as Map);
    }
    return item['kind'] == 'location' && item['method'] == 'POST' &&
        item['path'] == '/api/police/mobile/location' &&
        _isAllowedLocation(item['body'] as Map);
  }

  final PoliceOutboxStore _store;
  PoliceOutbox({PoliceOutboxStore? store})
      : _store = store ?? const SecurePoliceOutboxStore();

  Future<List<Map<String, dynamic>>> _read(PoliceOutboxScope scope) async {
    final raw = await _store.read(scope.storageKey);
    if (raw == null || raw.isEmpty) return [];
    dynamic decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      throw StateError('La cola offline policial está dañada; se conserva sin sobrescribir para evitar perder acciones pendientes.');
    }
    if (decoded is! List) {
      throw StateError('El formato de la cola offline policial no es válido; se conserva sin sobrescribir.');
    }
    final items = <Map<String, dynamic>>[];
    for (final value in decoded) {
      if (value is! Map) {
        throw StateError('La cola offline contiene un registro inválido; se conserva sin sobrescribir.');
      }
      final item = Map<String, dynamic>.from(value);
      if (item['scopeUid'] != scope.uid ||
          item['scopeServer'] != scope.serverOrigin) {
        throw StateError('La cola offline no coincide con el agente y servidor actuales; se bloquea su uso.');
      }
      if (item['id'] is! String ||
          item['method'] is! String ||
          item['path'] is! String ||
          item['body'] is! Map) {
        throw StateError('La cola offline contiene una acción incompleta; se conserva sin sobrescribir.');
      }
      if (!_isValidStoredItem(item)) {
        throw StateError('La cola offline contiene una operación fuera del contrato móvil; se conserva sin despachar.');
      }
      items.add(item);
    }
    return items;
  }

  Future<void> _write(
      PoliceOutboxScope scope, List<Map<String, dynamic>> items) async {
    if (items.isEmpty) {
      await _store.delete(scope.storageKey);
      return;
    }
    await _store.write(scope.storageKey, jsonEncode(items));
  }

  String _newId() =>
      'pol_${DateTime.now().microsecondsSinceEpoch}_${Random.secure().nextInt(1 << 32)}';

  Future<String> enqueueAction(
    PoliceOutboxScope scope,
    String method,
    String path,
    Map<String, dynamic> body,
  ) async {
    final normalizedMethod = method.toUpperCase();
    if (!_isAllowedAction(normalizedMethod, path, body)) {
      throw ArgumentError('Operación no admitida por el contrato móvil policial.');
    }
    final items = await _read(scope);
    final id = _newId();
    final payload = Map<String, dynamic>.from(body)..['clientEventId'] = id;
    items.add({
      'id': id,
      'kind': 'action',
      'scopeUid': scope.uid,
      'scopeServer': scope.serverOrigin,
      'method': normalizedMethod,
      'path': path,
      'body': payload,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    });
    await _write(scope, items);
    return id;
  }

  Future<void> enqueueLatestLocation(
      PoliceOutboxScope scope, Map<String, dynamic> body) async {
    if (!_isAllowedLocation(body)) {
      throw ArgumentError('Ubicación no admitida por el contrato móvil policial.');
    }
    final items = await _read(scope);
    items.removeWhere((item) => item['kind'] == 'location');
    items.add({
      'id': _newId(),
      'kind': 'location',
      'scopeUid': scope.uid,
      'scopeServer': scope.serverOrigin,
      'method': 'POST',
      'path': '/api/police/mobile/location',
      'body': body,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    });
    await _write(scope, items);
  }

  Future<int> pendingCount(PoliceOutboxScope scope) async =>
      (await _read(scope)).length;

  /// Borra solo la cola del agente y servidor actuales.
  Future<void> clear(PoliceOutboxScope scope) async => _write(scope, []);

  Future<PoliceOutboxResult> flush(
    PoliceOutboxScope scope,
    Future<bool> Function(Map<String, dynamic>) send,
  ) async {
    var items = await _read(scope);
    var sent = 0, discarded = 0;
    while (items.isNotEmpty) {
      final item = items.first;
      try {
        // Defensa adicional: nunca despachar registros de otro ámbito.
        if (item['scopeUid'] != scope.uid ||
            item['scopeServer'] != scope.serverOrigin) {
          items.removeAt(0);
          discarded++;
          await _write(scope, items);
          continue;
        }
        final accepted = await send(item);
        items.removeAt(0);
        if (accepted) {
          sent++;
        } else {
          discarded++;
        }
        await _write(scope, items);
      } catch (_) {
        break; // Fallo de red/servidor: conservar FIFO para reintentar.
      }
    }
    return PoliceOutboxResult(sent, discarded, items.length);
  }
}
).hasMatch(segments[5])) {
      return false;
    }
    if (segments[6] == 'ack') {
      return method == 'POST' && body.keys.every((key) => key == 'clientEventId');
    }
    if (segments[6] != 'status') return false;
    final status = body['status'];
    return method == 'PATCH' && status is String &&
        (status == 'en_route' || status == 'on_scene') &&
        body.keys.every((key) => key == 'status' || key == 'clientEventId');
  }

  static bool _isAllowedLocation(Map body) {
    if (body.length != 1 || !body.containsKey('location')) return false;
    final location = body['location'];
    if (location is! Map ||
        !location.keys.every((key) =>
            key == 'latitude' || key == 'longitude' || key == 'accuracy' ||
            key == 'source' || key == 'capturedAt')) {
      return false;
    }
    final latitude = location['latitude'];
    final longitude = location['longitude'];
    final accuracy = location['accuracy'];
    final source = location['source'];
    final capturedAt = location['capturedAt'];
    final parsedCapturedAt =
        capturedAt is String ? DateTime.tryParse(capturedAt) : null;
    final latestAllowedTime = DateTime.now().toUtc().add(const Duration(minutes: 5));
    return latitude is num && latitude.isFinite &&
        latitude >= -90 && latitude <= 90 &&
        longitude is num && longitude.isFinite &&
        longitude >= -180 && longitude <= 180 &&
        (accuracy == null || (accuracy is num && accuracy.isFinite && accuracy >= 0)) &&
        source is String &&
        const {'gps', 'network', 'fused', 'manual', 'unknown'}.contains(source) &&
        parsedCapturedAt != null &&
        !parsedCapturedAt.toUtc().isAfter(latestAllowedTime);
  }

  static bool _isValidStoredItem(Map<String, dynamic> item) {
    if (item['kind'] == 'action') {
      return _isAllowedAction(item['method'] as String, item['path'] as String, item['body'] as Map);
    }
    return item['kind'] == 'location' && item['method'] == 'POST' &&
        item['path'] == '/api/police/mobile/location' &&
        _isAllowedLocation(item['body'] as Map);
  }

  final PoliceOutboxStore _store;
  PoliceOutbox({PoliceOutboxStore? store})
      : _store = store ?? const SecurePoliceOutboxStore();

  Future<List<Map<String, dynamic>>> _read(PoliceOutboxScope scope) async {
    final raw = await _store.read(scope.storageKey);
    if (raw == null || raw.isEmpty) return [];
    dynamic decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      throw StateError('La cola offline policial está dañada; se conserva sin sobrescribir para evitar perder acciones pendientes.');
    }
    if (decoded is! List) {
      throw StateError('El formato de la cola offline policial no es válido; se conserva sin sobrescribir.');
    }
    final items = <Map<String, dynamic>>[];
    for (final value in decoded) {
      if (value is! Map) {
        throw StateError('La cola offline contiene un registro inválido; se conserva sin sobrescribir.');
      }
      final item = Map<String, dynamic>.from(value);
      if (item['scopeUid'] != scope.uid ||
          item['scopeServer'] != scope.serverOrigin) {
        throw StateError('La cola offline no coincide con el agente y servidor actuales; se bloquea su uso.');
      }
      if (item['id'] is! String ||
          item['method'] is! String ||
          item['path'] is! String ||
          item['body'] is! Map) {
        throw StateError('La cola offline contiene una acción incompleta; se conserva sin sobrescribir.');
      }
      if (!_isValidStoredItem(item)) {
        throw StateError('La cola offline contiene una operación fuera del contrato móvil; se conserva sin despachar.');
      }
      items.add(item);
    }
    return items;
  }

  Future<void> _write(
      PoliceOutboxScope scope, List<Map<String, dynamic>> items) async {
    if (items.isEmpty) {
      await _store.delete(scope.storageKey);
      return;
    }
    await _store.write(scope.storageKey, jsonEncode(items));
  }

  String _newId() =>
      'pol_${DateTime.now().microsecondsSinceEpoch}_${Random.secure().nextInt(1 << 32)}';

  Future<String> enqueueAction(
    PoliceOutboxScope scope,
    String method,
    String path,
    Map<String, dynamic> body,
  ) async {
    final normalizedMethod = method.toUpperCase();
    if (!_isAllowedAction(normalizedMethod, path, body)) {
      throw ArgumentError('Operación no admitida por el contrato móvil policial.');
    }
    final items = await _read(scope);
    final id = _newId();
    final payload = Map<String, dynamic>.from(body)..['clientEventId'] = id;
    items.add({
      'id': id,
      'kind': 'action',
      'scopeUid': scope.uid,
      'scopeServer': scope.serverOrigin,
      'method': normalizedMethod,
      'path': path,
      'body': payload,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    });
    await _write(scope, items);
    return id;
  }

  Future<void> enqueueLatestLocation(
      PoliceOutboxScope scope, Map<String, dynamic> body) async {
    if (!_isAllowedLocation(body)) {
      throw ArgumentError('Ubicación no admitida por el contrato móvil policial.');
    }
    final items = await _read(scope);
    items.removeWhere((item) => item['kind'] == 'location');
    items.add({
      'id': _newId(),
      'kind': 'location',
      'scopeUid': scope.uid,
      'scopeServer': scope.serverOrigin,
      'method': 'POST',
      'path': '/api/police/mobile/location',
      'body': body,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    });
    await _write(scope, items);
  }

  Future<int> pendingCount(PoliceOutboxScope scope) async =>
      (await _read(scope)).length;

  /// Borra solo la cola del agente y servidor actuales.
  Future<void> clear(PoliceOutboxScope scope) async => _write(scope, []);

  Future<PoliceOutboxResult> flush(
    PoliceOutboxScope scope,
    Future<bool> Function(Map<String, dynamic>) send,
  ) async {
    var items = await _read(scope);
    var sent = 0, discarded = 0;
    while (items.isNotEmpty) {
      final item = items.first;
      try {
        // Defensa adicional: nunca despachar registros de otro ámbito.
        if (item['scopeUid'] != scope.uid ||
            item['scopeServer'] != scope.serverOrigin) {
          items.removeAt(0);
          discarded++;
          await _write(scope, items);
          continue;
        }
        final accepted = await send(item);
        items.removeAt(0);
        if (accepted) {
          sent++;
        } else {
          discarded++;
        }
        await _write(scope, items);
      } catch (_) {
        break; // Fallo de red/servidor: conservar FIFO para reintentar.
      }
    }
    return PoliceOutboxResult(sent, discarded, items.length);
  }
}
