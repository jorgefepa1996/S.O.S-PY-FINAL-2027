import 'package:local_auth/local_auth.dart';
import 'package:flutter/services.dart';

class BiometricService {
  static final BiometricService _instance = BiometricService._internal();
  factory BiometricService() => _instance;
  BiometricService._internal();

  final LocalAuthentication auth = LocalAuthentication();

  Future<bool> canCheckBiometrics() async {
    try {
      return await auth.canCheckBiometrics;
    } catch (e) {
      return false;
    }
  }

  Future<bool> isBiometricAvailable() async {
    try {
      final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
      final bool canAuthenticate =
          canAuthenticateWithBiometrics || await auth.isDeviceSupported();
      return canAuthenticate;
    } catch (e) {
      return false;
    }
  }

  Future<bool> authenticate() async {
    try {
      final bool didAuthenticate = await auth.authenticate(
        localizedReason: 'Autentícate para desactivar el pánico',
        // Usamos parámetros directos para mayor compatibilidad si AuthenticationOptions da problemas
        // local_auth version ^3.0.1 debería soportar options, pero si falla, probamos el estilo anterior.
        // wait, si el usuario dice que no hay parámetro 'options', usaremos lo básico.
      );
      return didAuthenticate;
    } on PlatformException catch (e) {
      print('Biometric auth error: ${e.code} - ${e.message}');
      return false;
    } catch (e) {
      print('Biometric auth general error: $e');
      return false;
    }
  }
}
