# BLOQUEOS — S.O.S-PY-FINAL-2027

## Configuración Firebase de la app ciudadana
- Run de validación: `51181659954`, commit `0defd77a843004dc9f7b972a467f28741a36cc1a`.
- `flutter pub get`: success; publicación del lockfile: success; pruebas Flutter: 6/6 success.
- `flutter analyze`: failure por cinco errores vinculados a configuración Firebase ausente:
  - `lib/main.dart`: import `firebase_options.dart` no encontrado y dos referencias `DefaultFirebaseOptions` sin definir.
  - `lib/services/background_service.dart`: import `../firebase_options.dart` no encontrado y referencia `DefaultFirebaseOptions` sin definir.
  - `lib/services/cleanup_service.dart`: import `../firebase_options.dart` no encontrado.
- `AppTheme.orange500` fue añadido y ya no aparece como error en el análisis.
- El análisis reporta 321 issues en total; los cinco errores anteriores bloquean el resultado, mientras los demás son warnings e infos de lint/deprecación.
- Android aplica Google Services; falta `android/app/google-services.json`. Para iOS, si está en alcance, también se necesita `ios/Runner/GoogleService-Info.plist`.
- No generar `firebase_options.dart`, `google-services.json` ni `GoogleService-Info.plist` con valores ficticios.
- El propietario debe generar/descargar la configuración oficial para el proyecto Firebase correcto desde Firebase Console o FlutterFire CLI autenticado y entregarla por un canal privado. No publicar secretos en el repositorio público ni en mensajes.
- Hasta disponer de esa configuración no se puede validar la inicialización real de Firebase, FCM, Auth ni el servicio en segundo plano.
- No modificar aún la inicialización para omitir Firebase: eso cambiaría comportamiento de autenticación y notificaciones y requiere decisión explícita sobre el modo offline/desarrollo.

## App policial
- El scaffold existente está identificado en `mobile/police_response_app/`; el inventario preliminar previo registró 10 archivos, sin `pubspec.lock`, pruebas ni scaffold Android/iOS.
- `scripts/bootstrap-police-platforms.sh` existe para generar plataformas sin sobrescribir carpetas existentes.
- Firebase institucional y endpoint backend no están configurados; cualquier texto tipo `https://TU-SERVIDOR` es un marcador, no una API real.
- No inventar project ID, package ID, endpoint, secretos ni credenciales. Auditar el scaffold antes de decidir su siguiente cambio.

## Otros límites de validación
- No existe `key.properties` ni keystore; no ejecutar build release firmado.
- La validación Flutter 6/6 cubre las pruebas unitarias existentes, no build Android, integración Firebase ni pruebas en dispositivos reales.
- El repositorio público debe permanecer libre de secretos, datos personales y credenciales institucionales.
