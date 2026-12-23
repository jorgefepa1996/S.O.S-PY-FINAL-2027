# Configuración Firebase — app ciudadana

## Alcance
Este procedimiento prepara la configuración oficial de Firebase para `mobile/panic_button_flutter-master`. No contiene ni genera credenciales, identificadores de proyecto ni archivos ficticios.

## Estado detectado
- Dependencias ya declaradas: `firebase_core`, `firebase_auth`, `cloud_firestore`, `cloud_functions` y `firebase_messaging`.
- El archivo `lib/firebase_options.dart` ya está publicado para Android, materializado con los valores extraídos de la configuración oficial descargada; no fue ejecutado FlutterFire CLI en este entorno.
- `android/app/google-services.json` está publicado y se verificó que `project_id` y `package_name` coinciden con el proyecto y la app registrados.
- Gradle declara y aplica el plugin Google Services.
- El `applicationId` Android definitivo es `py.sospy.ciudadana`.
- iOS sigue pendiente: falta registrar la app iOS, aprobar su Bundle Identifier y obtener `ios/Runner/GoogleService-Info.plist` y sus opciones Dart oficiales.

## Datos que debe aportar el propietario
1. Para Android, el proyecto y el package ID ya están confirmados y configurados.
2. Para iOS, definir/aprobar el Bundle Identifier y registrar la app en el mismo proyecto Firebase.
3. Acceso autorizado al proyecto Firebase para descargar el archivo iOS oficial y ejecutar FlutterFire CLI al habilitar esa plataforma.

## Generación local
Para Android, `lib/firebase_options.dart` ya contiene los valores copiados del `google-services.json` oficial. El archivo limita explícitamente la inicialización a Android; no usarlo como configuración iOS.

Cuando iOS esté aprobado y registrado, desde la raíz de la app ciudadana ejecutar:

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=sos-py-final-2027 --platforms=ios
```

Usar la CLI oficial para generar/actualizar las opciones multiplataforma y descargar `GoogleService-Info.plist` a `ios/Runner/`.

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
Android tiene configuración cliente derivada del archivo oficial y una prueba de consistencia añadida; el workflow remoto de análisis y tests está en ejecución/pendiente. No se ha validado aún un APK. iOS permanece bloqueado hasta aprobar Bundle Identifier, registrar la app y obtener su configuración oficial. No inventar valores.
