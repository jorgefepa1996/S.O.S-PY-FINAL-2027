# BLOQUEOS — S.O.S-PY-FINAL-2027

## GitHub Actions
- Runner GitHub-hosted: asignación confirmada en nueve ejecuciones del workflow `.github/workflows/runner-health.yml`, todas exitosas.
- Esto sólo valida el smoke test de runner. No valida Flutter, Dart, Android ni los ocho controles CI.

## Importación de app ciudadana — 2026-12-22
- Paquete: `SOSPY-citizen-app-import.zip`, 208 archivos, 1.414.203 bytes, SHA-256 `3a2c0ca394bdced3dbe90465cba9e79c9cf2ab81032406f2561521bba9927f66`.
- Integridad ZIP PASS; inventario y archivos críticos verificados localmente.
- Se publicó `.github/workflows/import-citizen-zip.yml`. La importación automatizada queda pendiente de que el usuario suba ese ZIP exacto a la raíz de `main`.
- El workflow rechazará el archivo si no coincide el SHA-256, si no contiene exactamente 208 archivos, si falta `pubspec.lock` o cualquiera de los dos tests, o si reaparece la ruta Java absoluta de Windows.
- Tras validar, extraerá los archivos bajo `mobile/panic_button_flutter-master/`, hará commit y retirará el ZIP del repositorio.
- El workflow aún no se ha ejecutado; no afirmar que la app está publicada hasta comprobar el run y el árbol remoto.
- Posible bloqueo posterior: si la política del repositorio impide escritura de `GITHUB_TOKEN`, el paso de commit/push fallará; ajustar Actions permissions sólo si el error lo confirma.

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
