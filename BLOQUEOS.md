# BLOQUEOS — S.O.S-PY-FINAL-2027

## GitHub Actions
- Runner GitHub-hosted: asignación confirmada en nueve ejecuciones del workflow `.github/workflows/runner-health.yml`, todas exitosas.
- Esto sólo valida el smoke test de runner. No valida Flutter, Dart, Android ni los ocho controles CI.

## Integración de app ciudadana — 2026-12-22
- Fuente: `DOC-20261220-WA0021.zip`; SHA-256 `e494314b13767517561d65090e03a114146a8fc09c69e2b0c1243f1cbbb86dfc`; integridad ZIP PASS.
- Ruta fuente: `SOS.PY_FINAL_INTEGRADO/mobile/panic_button_flutter-master/`.
- Inventario original: 208 archivos y 2.131.131 bytes.
- Paquete de transferencia preparado: `SOSPY-citizen-app-import.zip`, 208 archivos, 1.414.203 bytes, SHA-256 `3a2c0ca394bdced3dbe90465cba9e79c9cf2ab81032406f2561521bba9927f66`; prueba de integridad ZIP PASS.
- El paquete conserva `pubspec.lock` y los dos tests Dart; elimina la línea de ruta Java absoluta de Windows y excluye configuraciones/secretos privados.
- La aplicación ciudadana aún NO está en GitHub. La conexión GitHub disponible acepta contenido de texto/base64 como parámetro, pero no tiene una operación de carga de archivo binario ni acceso al sistema de archivos del contenedor. No hay un puente técnico disponible en esta sesión para enviar los bytes del paquete a GitHub.
- No crear una copia parcial que aparente ser la app ni declarar importación completa. El bloqueo requiere una capacidad de transferencia binaria/push autenticado que no está expuesta en las herramientas actuales.

## Preparación de seguridad
- Actualizado `.gitignore` raíz para excluir `.env*` (con excepciones para ejemplos), `google-services.json`, `GoogleService-Info.plist`, `firebase_options.dart`, service-account JSON, `key.properties`, keystores y extensiones de claves/certificados privados.
- Excepciones de lockfiles: `!**/pubspec.lock` y `!**/package-lock.json`; por tanto, los lockfiles requeridos no deben quedar ignorados.
- Debe comprobarse el ignore efectivo al materializar la app; `.gitignore` no sustituye el escaneo de secretos antes del commit.

## Bloqueos técnicos de la app ciudadana (fuente ZIP)
- `lib/main.dart` importa `lib/firebase_options.dart`, ausente. El análisis/compilación puede fallar por URI inexistente.
- Android aplica Google Services, pero falta `google-services.json`.
- `android/gradle.properties` contenía `org.gradle.java.home=C:\\Program Files\\Android\\Android Studio\\jbr`; esa línea fue retirada del paquete para dejar que Gradle use el JDK del entorno Ubuntu.
- No existe `key.properties` ni keystore; no intentar build release firmado.
- No se ejecutó `flutter analyze`, `flutter test` ni build porque la app aún no está importada y Flutter/Dart no están instalados en este entorno de trabajo.

## Estado de la app policial
- `mobile/police_response_app`: 10 archivos, sin `pubspec.lock`, pruebas ni scaffold Android/iOS.
- El script `scripts/bootstrap-police-platforms.sh` genera plataformas sin sobrescribir carpetas existentes.
- Firebase institucional y endpoint backend no están configurados. `https://TU-SERVIDOR` es un marcador.
- No inventar project ID, package ID, endpoint, secretos ni credenciales.

## Límites de auditoría
- Búsqueda heurística por nombres y patrones: no encontró los archivos de secretos habituales en la app ciudadana. No garantiza ausencia absoluta de secretos y no inspecciona historial Git, que no existe en el ZIP.
- El repositorio es público: no subir secretos ni datos personales.
