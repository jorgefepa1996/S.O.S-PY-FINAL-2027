# BLOQUEOS — S.O.S-PY-FINAL-2027

## GitHub Actions
- Runner GitHub-hosted: asignación confirmada en nueve ejecuciones del workflow `.github/workflows/runner-health.yml`, todas exitosas.
- Esto sólo valida el smoke test de runner. No valida Flutter, Dart, Android ni los ocho controles CI.

## Integración de app ciudadana — 2026-12-22
- Fuente: `DOC-20261220-WA0021.zip`; SHA-256 `e494314b13767517561d65090e03a114146a8fc09c69e2b0c1243f1cbbb86dfc`; integridad ZIP PASS.
- Ruta fuente: `SOS.PY_FINAL_INTEGRADO/mobile/panic_button_flutter-master/`.
- Paquete: `SOSPY-citizen-app-import.zip`, 208 archivos, 1.414.203 bytes, SHA-256 `3a2c0ca394bdced3dbe90465cba9e79c9cf2ab81032406f2561521bba9927f66`.
- Revalidación local: `unzip -t` PASS; extracción temporal produjo 208 archivos. Se verificaron `pubspec.yaml`, `pubspec.lock`, `test/shake_detector_test.dart`, `test/services/storage_service_outbox_test.dart` y `android/gradle.properties`. No aparece la ruta absoluta Java de Windows.
- Se comprobó publicación por bloques: GitHub permite crear blobs base64, árboles y commits, pero esas herramientas no pueden leer el sistema de archivos del contenedor. El contenedor tampoco resuelve `github.com` por DNS ni tiene credenciales Git configuradas.
- Dividir el ZIP no resuelve la falta de canal para transportar los bytes. No se crea una app parcial ni se declara importación completa.
- Estado real: app ciudadana todavía NO está en GitHub. Se necesita un canal de transferencia binaria/push autenticado, por ejemplo navegador con carga de archivos o cliente Git con autenticación autorizada.

## Preparación de seguridad
- `.gitignore` raíz excluye `.env*` (con excepciones para ejemplos), `google-services.json`, `GoogleService-Info.plist`, `firebase_options.dart`, service-account JSON, `key.properties`, keystores y extensiones de claves/certificados privados.
- Excepciones de lockfiles: `!**/pubspec.lock` y `!**/package-lock.json`; comprobar ignore efectivo al materializar la app. `.gitignore` no sustituye el escaneo de secretos.

## Bloqueos técnicos de la app ciudadana
- `lib/main.dart` importa `lib/firebase_options.dart`, ausente.
- Android aplica Google Services, pero falta `google-services.json`.
- La línea `org.gradle.java.home=C:\\Program Files\\Android\\Android Studio\\jbr` fue retirada del paquete.
- No existe `key.properties` ni keystore; no intentar build release firmado.
- No se ejecutó `flutter analyze`, `flutter test` ni build; Flutter/Dart no están instalados en este entorno.

## Estado de la app policial
- `mobile/police_response_app`: 10 archivos, sin `pubspec.lock`, pruebas ni scaffold Android/iOS.
- `scripts/bootstrap-police-platforms.sh` genera plataformas sin sobrescribir carpetas existentes.
- Firebase institucional y endpoint backend no están configurados. `https://TU-SERVIDOR` es un marcador.
- No inventar project ID, package ID, endpoint, secretos ni credenciales.

## Límites de auditoría
- Búsqueda heurística por nombres y patrones: no encontró archivos de secretos habituales en la app ciudadana. No garantiza ausencia absoluta ni inspecciona historial Git.
- El repositorio es público: no subir secretos ni datos personales.
