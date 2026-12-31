# App policial — estado del scaffold nativo

El scaffold Android/iOS se genera desde el SDK Flutter mediante `scripts/bootstrap-police-platforms.sh`. El script no sobrescribe plataformas existentes y copia un scaffold limpio generado por `flutter create`.

## Android
- Permisos declarados: red, ubicación precisa/aproximada y background, servicio foreground de ubicación, notificaciones y wake lock.
- Servicio foreground de `flutter_background_service` registrado.
- `allowBackup=false` evita copias Android no revisadas.
- El seguimiento requiere permisos del agente, notificación visible y pruebas reales por versión Android.

## iOS
- Textos de uso de ubicación y modos `location` y `remote-notification`.
- Esto NO demuestra seguimiento continuo equivalente a Android. La implementación debe revisarse con `CLLocationManager`, autorización Always, capacidades, APNs y políticas Apple antes de prometer seguimiento continuo.
- No se habilita cámara ni micrófono en la app policial.

## Configuración externa
- Registrar application ID / bundle ID institucionales.
- Generar Firebase por ambiente; nunca versionar `google-services.json`, `GoogleService-Info.plist` ni `firebase_options.dart`.
- Configurar APNs, FCM, URL HTTPS, certificados y perfiles de firma.
- Ejecutar `flutter pub get`, `flutter analyze`, `flutter test`, build APK y build iOS sin firma en macOS.

Generar el scaffold no equivale a compilar, firmar, certificar ni autorizar el uso operativo.

## Endurecimiento del servidor — 2026-12-23

- Se eliminó la entrada manual del servidor desde la pantalla de acceso.
- La app ahora requiere `POLICE_API_BASE_URL` y `POLICE_API_ALLOWED_HOSTS` definidos durante un build autorizado.
- Se valida HTTPS, origen raíz y coincidencia exacta del host; se rechazan credenciales embebidas, puertos alternativos, rutas, query y fragmentos.
- La misma validación se repite antes de iniciar seguimiento de fondo y dentro del isolate del servicio.
- Si falta la configuración, el botón de acceso queda deshabilitado y no se autentica al agente.
- El host oficial no fue proporcionado; por tanto, la app permanece bloqueada y no puede usarse con cuentas reales.
- No se ejecutó bootstrap Android/iOS ni se generaron identificadores o credenciales.
