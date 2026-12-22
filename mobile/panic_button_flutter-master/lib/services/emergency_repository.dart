import 'package:cloud_firestore/cloud_firestore.dart';

class EmergencyRepository {
  static final EmergencyRepository _instance = EmergencyRepository._internal();
  factory EmergencyRepository() => _instance;
  EmergencyRepository._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Crea un nuevo registro de emergencia en el historial.
  Future<void> createEmergencyRecord({
    required String emergencyId,
    required Map<String, dynamic> userProfile,
    required List<dynamic> contacts,
    required double latitude,
    required double longitude,
    required Map<String, String> addressInfo,
    required String triggerType,
  }) async {
    try {
      await _firestore.collection('emergency_history').doc(emergencyId).set({
        'emergencyId': emergencyId,
        'activatedAt': FieldValue.serverTimestamp(),
        'status': 'activated',
        'triggerType': triggerType,
        'userProfile': userProfile,
        'contacts': contacts,
        'initialLocation': GeoPoint(latitude, longitude),
        'lastLocation': GeoPoint(latitude, longitude),
        'locationDetails': addressInfo,
        'userId': userProfile['uid'] ?? userProfile['userId'] ?? 'anonymous',
        'userName': userProfile['fullName'] ?? userProfile['name'] ?? 'Usuario',
      });
    } catch (e) {
      print('❌ [EmergencyRepository] Error creando registro inicial: $e');
      rethrow;
    }
  }

  /// Actualiza el estado de una emergencia activa.
  Future<void> updateEmergencyStatus({
    required String emergencyId,
    required String status,
    String? closureType,
  }) async {
    try {
      final updateData = {
        'status': closureType != null 
            ? (closureType == 'resolve' ? 'resolved_by_user' : 'cancelled_by_user')
            : status,
        'lastUpdate': FieldValue.serverTimestamp(),
      };

      if (closureType != null) {
        updateData['deactivatedAt'] = FieldValue.serverTimestamp();
      }

      await _firestore
          .collection('emergency_history')
          .doc(emergencyId)
          .update(updateData);
    } catch (e) {
      print('❌ [EmergencyRepository] Error actualizando estado: $e');
    }
  }

  /// Registra un log de cambio de estado o mensaje del dashboard.
  Future<void> addEmergencyLog({
    required String emergencyId,
    required String status,
    required String message,
    required String source,
    String? type,
  }) async {
    try {
      await _firestore
          .collection('emergency_history')
          .doc(emergencyId)
          .collection('logs')
          .add({
            'status': status,
            'message': message,
            'timestamp': FieldValue.serverTimestamp(),
            'source': source,
            'type': type,
          });
    } catch (e) {
      print('❌ [EmergencyRepository] Error añadiendo log: $e');
    }
  }

  /// Registra el estado de un SMS enviado.
  Future<void> logSmsStatus({
    required String emergencyId,
    required String phone,
    required String status,
  }) async {
    try {
      await _firestore
          .collection('emergency_history')
          .doc(emergencyId)
          .collection('sms_logs')
          .doc(phone)
          .set({
        'phone': phone,
        'status': status,
        'lastUpdate': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      print('❌ [EmergencyRepository] Error registrando estado de SMS: $e');
    }
  }
}
