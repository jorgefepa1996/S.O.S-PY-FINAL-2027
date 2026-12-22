import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

class EmergencyNotificationService {
  static final EmergencyNotificationService _instance =
      EmergencyNotificationService._internal();
  factory EmergencyNotificationService() => _instance;
  EmergencyNotificationService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> notifyContacts({
    required List<dynamic> contacts,
    required String emergencyId,
    required Position position,
    required String userName,
    bool isTest = false,
  }) async {
    for (var contact in contacts) {
      final String? phone = contact['phone']
          ?.toString()
          .replaceAll(' ', '')
          .replaceAll('-', '');
      if (phone == null || phone.isEmpty) continue;

      try {
        try {
          // 1. Verificar si el contacto tiene la app (buscar por teléfono)
          final userQuery = await _firestore
              .collection('users')
              .where('phone', isEqualTo: phone)
              .limit(1)
              .get()
              .timeout(const Duration(seconds: 5));

          if (userQuery.docs.isNotEmpty) {
            final contactUid = userQuery.docs.first.id;
            // Enviar notificación vía Firestore
            await _firestore.collection('notifications').add({
              'to': contactUid,
              'title': isTest ? '🧪 PRUEBA DE SISTEMA' : '🚨 ¡ALERTA DE EMERGENCIA!',
              'body': isTest 
                  ? 'Esta es una prueba de $userName.' 
                  : '$userName necesita ayuda inmediatamente.',
              'timestamp': FieldValue.serverTimestamp(),
              'data': {
                'emergencyId': emergencyId,
                'latitude': position.latitude,
                'longitude': position.longitude,
                'userName': userName,
                'type': 'emergency_alert',
              },
            });
            print("🔔 [Notif] Notificación enviada a $phone via Firestore");
          }
        } catch (fe) {
          print("⚠️ [Notif] Error al buscar usuario en Firestore ($phone): $fe");
        }

        // No se envían SMS automáticamente. La alerta SOS principal viaja al servidor;
        // los contactos con cuenta reciben notificación push por el canal autorizado.
      } catch (e) {
        print("❌ [Notif] Error general al notificar a $phone: $e");
      }
    }
  }

}
