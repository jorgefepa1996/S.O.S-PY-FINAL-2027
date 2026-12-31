import 'dart:async';

class _PendingEmergencyAcknowledgement {
  _PendingEmergencyAcknowledgement(this.emergencyId);

  final String emergencyId;
  final Completer<bool> completer = Completer<bool>();
}

/// Correlaciona respuestas del servidor con el mensaje SOS exacto que las originó.
class EmergencyAcknowledgementRegistry {
  final Map<String, _PendingEmergencyAcknowledgement> _pending = {};

  Future<bool> waitForAck({
    required String messageId,
    required String emergencyId,
    required Future<void> Function() send,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final pending = _pending.putIfAbsent(
      messageId,
      () => _PendingEmergencyAcknowledgement(emergencyId),
    );
    if (pending.emergencyId != emergencyId) {
      throw StateError('El messageId ya está asociado a otra emergencia');
    }

    try {
      await send();
      return await pending.completer.future.timeout(
        timeout,
        onTimeout: () => false,
      );
    } finally {
      if (identical(_pending[messageId], pending)) {
        _pending.remove(messageId);
      }
    }
  }

  /// Devuelve false si el ACK no corresponde exactamente a una espera pendiente.
  bool complete(
    String messageId,
    String emergencyId, {
    required bool accepted,
  }) {
    final pending = _pending[messageId];
    if (pending == null ||
        pending.emergencyId != emergencyId ||
        pending.completer.isCompleted) {
      return false;
    }
    pending.completer.complete(accepted);
    return true;
  }
}
