import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:local_auth/local_auth.dart';
import 'storage_service.dart';
import 'connectivity_service.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'fcm_service.dart';
import 'dart:convert';
import 'dart:developer';
import 'ci_normalizer.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final LocalAuthentication _localAuth = LocalAuthentication();
  final _storage = StorageService();

  // Login con CI o Email y Password
  Future<UserCredential?> login(String identifier, String password) async {
    try {
      String email = identifier;

      // Si parece una CI (solo números y puntos), intentamos resolver el correo real desde Firestore
      if (!identifier.contains('@')) {
        final cleanCI = normalizeParaguayanCi(identifier);

        try {
          // Buscamos en la colección 'users' el documento que tenga este DNI/CI
          final querySnapshot = await FirebaseFirestore.instance
              .collection('users')
              .where('dni', isEqualTo: cleanCI)
              .limit(1)
              .get();

          if (querySnapshot.docs.isNotEmpty) {
            email = querySnapshot.docs.first.get('email');
            log("CI asociada a una cuenta registrada.");
          } else {
            // Fallback para usuarios antiguos o si Firestore falla
            email = "$cleanCI@panicbutton.com";
            log("No se encontró CI en el índice de usuarios; se aplicó compatibilidad legacy.");
          }
        } catch (e) {
          log("No se pudo consultar el índice de CI; se aplicó compatibilidad legacy.");
          email = "$cleanCI@panicbutton.com";
        }
      }

      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Cargar perfil desde Firestore después del login (siempre intentamos sync)
      await syncProfile();

      // No guardar contraseñas ni CI para el acceso biométrico. Firebase Auth
      // mantiene la sesión de forma persistente y el SO protege el desbloqueo local.
      // Actualizar FCM Token después del login
      await FCMService().initialize();
      ConnectivityService().connect();

      return userCredential;
    } catch (e) {
      log("Error en login: ${e.runtimeType}");
      rethrow;
    }
  }

  // Registro de nuevo usuario
  Future<UserCredential?> register({
    required String ci,
    required String fullName,
    required String email,
    required String phone,
    required String emergencyName,
    required String emergencyPhone,
    required String password,
  }) async {
    try {
      final normalizedCi = normalizeParaguayanCi(ci);
      if (normalizedCi.isEmpty || !RegExp(r'^\\d+
      final dniQuery = await FirebaseFirestore.instance
          .collection('users')
          .where('dni', isEqualTo: normalizedCi)
          .limit(1)
          .get();

      if (dniQuery.docs.isNotEmpty) {
        log("DNI ya registrado.");
        throw 'dni-already-in-use';
      }

      log("CI no encontrada en el índice; procediendo con registro.");
      // 1. Crear usuario en Firebase Auth
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      log("Cuenta Firebase Auth creada.");

      if (userCredential.user != null) {
        // 2. Preparar datos del perfil
        final profileData = {
          'uid': userCredential.user!.uid,
          'dni': normalizedCi,
          'fullName': fullName,
          'email': email,
          'phone': phone,
          'emergencyContact': {'name': emergencyName, 'phone': emergencyPhone},
          'contacts': [
            {
              'name': emergencyName,
              'phone': emergencyPhone,
              'role': 'Contacto de Emergencia Principal',
            },
          ],
          'createdAt': FieldValue.serverTimestamp(),
          'bloodType': 'No especificado', // No inferir datos médicos
          'shareMedical': false,
        };

        // 3. Guardar en Firestore
        log("Guardando perfil en Firestore...");
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user!.uid)
            .set(profileData);

        // 4. Guardar localmente (Evitar FieldValue en JSON)
        log("Guardando perfil localmente...");
        final localProfileData = Map<String, dynamic>.from(profileData);
        localProfileData['createdAt'] = DateTime.now().toIso8601String();

        await _storage.saveUserProfile(jsonEncode(localProfileData));
        await _storage.saveContacts(jsonEncode(localProfileData['contacts']));
        await FCMService().initialize();
        ConnectivityService().connect();
        log("Registro completado con éxito");
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      log(
        "Error de Firebase en registro: CODE: ${e.code} | MESSAGE: ${e.message}",
      );
      rethrow;
    } catch (e) {
      log("Error inesperado en registro: ${e.runtimeType}");
      rethrow;
    }
  }

  Future<void> syncProfile() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    try {
      log("Sincronizando perfil de usuario.");
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      if (doc.exists) {
        final data = doc.data();
        if (data != null) {
          log("Perfil de usuario encontrado en Firestore.");
          data['uid'] = uid; 
          final sanitizedData = _sanitizeForLocal(data);
          await _storage.saveUserProfile(jsonEncode(sanitizedData));
          log("Perfil guardado localmente ok.");
          if (data['contacts'] != null) {
            await _storage.saveContacts(jsonEncode(data['contacts']));
          }
        }
      } else {
        log("¡ADVERTENCIA! El documento de perfil del usuario no existe en Firestore.");
      }
    } catch (e) {
      log("No se pudo sincronizar el perfil de usuario.");
    }
  }

  // Verificar si hay una sesión activa
  bool get isLoggedIn => _auth.currentUser != null;

  // Reanuda únicamente una sesión Firebase ya existente tras autenticación local.
  // Si Firebase no conserva una sesión válida, el usuario debe iniciar sesión
  // manualmente; nunca se recupera ni se almacena una contraseña.
  Future<bool> resumeSessionAfterBiometric() async {
    if (!await authenticateBiometric()) return false;
    if (_auth.currentUser == null) return false;
    await syncProfile();
    await FCMService().initialize();
    ConnectivityService().connect();
    return _auth.currentUser != null;
  }

  // Autenticación Biométrica
  Future<bool> authenticateBiometric() async {
    try {
      final bool canAuthenticateWithBiometrics =
          await _localAuth.canCheckBiometrics;
      final bool canAuthenticate =
          canAuthenticateWithBiometrics || await _localAuth.isDeviceSupported();

      if (!canAuthenticate) return false;

      return await _localAuth.authenticate(
        localizedReason:
            'Escanea tu huella para acceder al Sistema de Respuesta a Emergencias',
        biometricOnly: true,
      );
    } catch (e) {
      log("Error en autenticación biométrica: ${e.runtimeType}");
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    final user = _auth.currentUser;
    final activeEmergencyId = _storage.activeEmergencyId;
    final pending = user == null
        ? <Map<String, dynamic>>[]
        : await _storage.getPendingCriticalMessages(ownerUid: user.uid);
    final unresolvedCriticalMessage = pending.any((item) {
      final type = item['type']?.toString();
      return type == 'emergency_activated' ||
          type == 'emergency_resolved' ||
          type == 'emergency_cancelled' ||
          type == 'mobile_reinforcements_request' ||
          type == 'emergency_finalization_rejected';
    });
    if (activeEmergencyId != null || unresolvedCriticalMessage) {
      throw StateError(
        'No se puede cerrar sesión mientras exista una emergencia o un mensaje crítico pendiente de confirmación del servidor.',
      );
    }

    final tokenRevoked = await FCMService().unregisterCurrentUserToken();
    if (!tokenRevoked) {
      throw StateError(
        'No se pudo revocar el token de notificaciones. La sesión permanece abierta para evitar notificaciones dirigidas a otra cuenta.',
      );
    }

    ConnectivityService().disconnect();
    final backgroundService = FlutterBackgroundService();
    if (await backgroundService.isRunning()) {
      backgroundService.invoke('stopService');
      var stopped = false;
      for (var attempt = 0; attempt < 20; attempt++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        if (!await backgroundService.isRunning()) {
          stopped = true;
          break;
        }
      }
      if (!stopped) {
        await FCMService().initialize();
        ConnectivityService().connect();
        throw StateError(
          'El servicio de emergencia sigue activo. No se cerró la sesión para evitar que continúe enviando mensajes bajo otra identidad.',
        );
      }
    }
    await _auth.signOut();
    await _storage.clearUserData();
  }

  // Helper para sanitizar datos de Firestore para JSON local
  Map<String, dynamic> _sanitizeForLocal(Map<String, dynamic> data) {
    final sanitized = Map<String, dynamic>.from(data);
    data.forEach((key, value) {
      if (value is Timestamp) {
        sanitized[key] = value.toDate().toIso8601String();
      } else if (value is Map<String, dynamic>) {
        sanitized[key] = _sanitizeForLocal(value);
      } else if (value is List) {
        sanitized[key] = value.map((item) {
          if (item is Map<String, dynamic>) return _sanitizeForLocal(item);
          return item;
        }).toList();
      }
    });
    return sanitized;
  }

  // Restablecer contraseña con validación de Match DNI-Email
  Future<void> sendPasswordResetEmail({required String dni, required String email}) async {
    try {
      final cleanCI = normalizeParaguayanCi(dni);
      final querySnapshot = await _firestore
          .collection('users')
          .where('dni', isEqualTo: cleanCI)
          .where('email', isEqualTo: email.trim())
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        throw FirebaseAuthException(
          code: 'user-not-found',
          message:
              'La combinación de Cédula y Correo no coincide con nuestros registros.',
        );
      }

      // Llamada a la Cloud Function personalizada para enviar el email con la plantilla premium
      final result = await FirebaseFunctions.instance
          .httpsCallable('sendCustomPasswordReset')
          .call({'email': email.trim()});

      if (result.data['success'] != true) {
        throw Exception(result.data['message'] ?? 'Error desconocido enviando el email.');
      }
    } catch (e) {
      log("No se pudo enviar el correo de recuperación.");
      rethrow;
    }
  }
}
).hasMatch(normalizedCi)) {
        throw ArgumentError('La cédula debe contener únicamente números.');
      }
      log("Iniciando registro de ciudadano.");
      // 0. Verificar si el DNI ya está registrado
      final dniQuery = await FirebaseFirestore.instance
          .collection('users')
          .where('dni', isEqualTo: ci)
          .limit(1)
          .get();

      if (dniQuery.docs.isNotEmpty) {
        log("DNI ya registrado.");
        throw 'dni-already-in-use';
      }

      log("CI no encontrada en el índice; procediendo con registro.");
      // 1. Crear usuario en Firebase Auth
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      log("Cuenta Firebase Auth creada.");

      if (userCredential.user != null) {
        // 2. Preparar datos del perfil
        final profileData = {
          'uid': userCredential.user!.uid,
          'dni': ci,
          'fullName': fullName,
          'email': email,
          'phone': phone,
          'emergencyContact': {'name': emergencyName, 'phone': emergencyPhone},
          'contacts': [
            {
              'name': emergencyName,
              'phone': emergencyPhone,
              'role': 'Contacto de Emergencia Principal',
            },
          ],
          'createdAt': FieldValue.serverTimestamp(),
          'bloodType': 'No especificado', // No inferir datos médicos
          'shareMedical': false,
        };

        // 3. Guardar en Firestore
        log("Guardando perfil en Firestore...");
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user!.uid)
            .set(profileData);

        // 4. Guardar localmente (Evitar FieldValue en JSON)
        log("Guardando perfil localmente...");
        final localProfileData = Map<String, dynamic>.from(profileData);
        localProfileData['createdAt'] = DateTime.now().toIso8601String();

        await _storage.saveUserProfile(jsonEncode(localProfileData));
        await _storage.saveContacts(jsonEncode(localProfileData['contacts']));
        await FCMService().initialize();
        ConnectivityService().connect();
        log("Registro completado con éxito");
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      log(
        "Error de Firebase en registro: CODE: ${e.code} | MESSAGE: ${e.message}",
      );
      rethrow;
    } catch (e) {
      log("Error inesperado en registro: ${e.runtimeType}");
      rethrow;
    }
  }

  Future<void> syncProfile() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    try {
      log("Sincronizando perfil de usuario.");
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      if (doc.exists) {
        final data = doc.data();
        if (data != null) {
          log("Perfil de usuario encontrado en Firestore.");
          data['uid'] = uid; 
          final sanitizedData = _sanitizeForLocal(data);
          await _storage.saveUserProfile(jsonEncode(sanitizedData));
          log("Perfil guardado localmente ok.");
          if (data['contacts'] != null) {
            await _storage.saveContacts(jsonEncode(data['contacts']));
          }
        }
      } else {
        log("¡ADVERTENCIA! El documento de perfil del usuario no existe en Firestore.");
      }
    } catch (e) {
      log("No se pudo sincronizar el perfil de usuario.");
    }
  }

  // Verificar si hay una sesión activa
  bool get isLoggedIn => _auth.currentUser != null;

  // Reanuda únicamente una sesión Firebase ya existente tras autenticación local.
  // Si Firebase no conserva una sesión válida, el usuario debe iniciar sesión
  // manualmente; nunca se recupera ni se almacena una contraseña.
  Future<bool> resumeSessionAfterBiometric() async {
    if (!await authenticateBiometric()) return false;
    if (_auth.currentUser == null) return false;
    await syncProfile();
    await FCMService().initialize();
    ConnectivityService().connect();
    return _auth.currentUser != null;
  }

  // Autenticación Biométrica
  Future<bool> authenticateBiometric() async {
    try {
      final bool canAuthenticateWithBiometrics =
          await _localAuth.canCheckBiometrics;
      final bool canAuthenticate =
          canAuthenticateWithBiometrics || await _localAuth.isDeviceSupported();

      if (!canAuthenticate) return false;

      return await _localAuth.authenticate(
        localizedReason:
            'Escanea tu huella para acceder al Sistema de Respuesta a Emergencias',
        biometricOnly: true,
      );
    } catch (e) {
      log("Error en autenticación biométrica: ${e.runtimeType}");
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    final user = _auth.currentUser;
    final activeEmergencyId = _storage.activeEmergencyId;
    final pending = user == null
        ? <Map<String, dynamic>>[]
        : await _storage.getPendingCriticalMessages(ownerUid: user.uid);
    final unresolvedCriticalMessage = pending.any((item) {
      final type = item['type']?.toString();
      return type == 'emergency_activated' ||
          type == 'emergency_resolved' ||
          type == 'emergency_cancelled' ||
          type == 'mobile_reinforcements_request' ||
          type == 'emergency_finalization_rejected';
    });
    if (activeEmergencyId != null || unresolvedCriticalMessage) {
      throw StateError(
        'No se puede cerrar sesión mientras exista una emergencia o un mensaje crítico pendiente de confirmación del servidor.',
      );
    }

    final tokenRevoked = await FCMService().unregisterCurrentUserToken();
    if (!tokenRevoked) {
      throw StateError(
        'No se pudo revocar el token de notificaciones. La sesión permanece abierta para evitar notificaciones dirigidas a otra cuenta.',
      );
    }

    ConnectivityService().disconnect();
    final backgroundService = FlutterBackgroundService();
    if (await backgroundService.isRunning()) {
      backgroundService.invoke('stopService');
      var stopped = false;
      for (var attempt = 0; attempt < 20; attempt++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        if (!await backgroundService.isRunning()) {
          stopped = true;
          break;
        }
      }
      if (!stopped) {
        await FCMService().initialize();
        ConnectivityService().connect();
        throw StateError(
          'El servicio de emergencia sigue activo. No se cerró la sesión para evitar que continúe enviando mensajes bajo otra identidad.',
        );
      }
    }
    await _auth.signOut();
    await _storage.clearUserData();
  }

  // Helper para sanitizar datos de Firestore para JSON local
  Map<String, dynamic> _sanitizeForLocal(Map<String, dynamic> data) {
    final sanitized = Map<String, dynamic>.from(data);
    data.forEach((key, value) {
      if (value is Timestamp) {
        sanitized[key] = value.toDate().toIso8601String();
      } else if (value is Map<String, dynamic>) {
        sanitized[key] = _sanitizeForLocal(value);
      } else if (value is List) {
        sanitized[key] = value.map((item) {
          if (item is Map<String, dynamic>) return _sanitizeForLocal(item);
          return item;
        }).toList();
      }
    });
    return sanitized;
  }

  // Restablecer contraseña con validación de Match DNI-Email
  Future<void> sendPasswordResetEmail({required String dni, required String email}) async {
    try {
      final cleanCI = dni.replaceAll('.', '').trim();
      final querySnapshot = await _firestore
          .collection('users')
          .where('dni', isEqualTo: cleanCI)
          .where('email', isEqualTo: email.trim())
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        throw FirebaseAuthException(
          code: 'user-not-found',
          message:
              'La combinación de Cédula y Correo no coincide con nuestros registros.',
        );
      }

      // Llamada a la Cloud Function personalizada para enviar el email con la plantilla premium
      final result = await FirebaseFunctions.instance
          .httpsCallable('sendCustomPasswordReset')
          .call({'email': email.trim()});

      if (result.data['success'] != true) {
        throw Exception(result.data['message'] ?? 'Error desconocido enviando el email.');
      }
    } catch (e) {
      log("No se pudo enviar el correo de recuperación.");
      rethrow;
    }
  }
}
