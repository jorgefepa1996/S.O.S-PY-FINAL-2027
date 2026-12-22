# Configuración Firebase — app ciudadana

## Alcance
Este procedimiento prepara la configuración oficial de Firebase para `mobile/panic_button_flutter-master`. No contiene ni genera credenciales, identificadores de proyecto ni archivos ficticios.

## Estado detectado
- Dependencias ya declaradas: `firebase_core`, `firebase_auth`, `cloud_firestore`, `cloud_functions` y `firebase_messaging`.
- El código importa `lib/firebase_options.dart` y usa `DefaultFirebaseOptions.currentPlatform`, pero ese archivo no está publicado.
- Android aplica el plugin Google Services; falta `android/app/google-services.json`.
- iOS tiene estructura Flutter, pero falta `ios/Runner/GoogleService-Info.plist`.
- El Gradle actual declara `applicationId = com.example.panic_button_flutter`. Es un identificador provisional de plantilla; no se debe registrar en Firebase hasta que el propietario confirme el ID institucional definitivo.

## Datos que debe aportar el propietario
1. ID del proyecto Firebase oficial (no el nombre visible).
2. Confirmación del identificador Android definitivo.
3. Confirmación de si iOS forma parte del alcance y, en ese caso, su Bundle ID definitivo.
4. Acceso autorizado al proyecto Firebase para registrar las aplicaciones y descargar sus archivos oficiales.

## Generación local
Desde la raíz de la app ciudadana:

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=ID_REAL_DEL_PROYECTO --platforms=android,ios
```

Reemplazar `ID_REAL_DEL_PROYECTO` por el ID confirmado. Si iOS no está aprobado/en alcance, omitir esa plataforma. El comando debe generar `lib/firebase_options.dart`; descargar además el archivo Android `google-services.json` y colocarlo en `android/app/`. Para iOS, descargar `GoogleService-Info.plist` y colocarlo en `ios/Runner/`.

No enviar archivos de configuración por chats públicos ni subirlos al repositorio público. Aunque algunos campos de configuración Firebase identifican la app y no son contraseñas por sí solos, estos archivos deben manejarse según la política de seguridad del proyecto. Nunca incluir claves privadas de cuentas de servicio, JSON de service accounts, keystores ni contraseñas.

## Validación
Ejecutar:

```bash
flutter pub get
flutter analyze
flutter test
```

La configuración no se considera terminada hasta que el análisis deje de reportar los imports/referencias Firebase ausentes y las pruebas pasen. El resultado anterior de 6/6 pruebas no validaba Firebase real.

## Bloqueo actual
No se puede generar una configuración funcional sin el ID del proyecto Firebase oficial y los identificadores de aplicación aprobados. No inventar valores ni reutilizar el ID provisional `com.example.panic_button_flutter`.
