# BLOQUEOS — S.O.S-PY-FINAL-2027

## GitHub Actions
- Runner GitHub-hosted: asignación confirmada en nueve ejecuciones del workflow `.github/workflows/runner-health.yml`, todas exitosas.
- Esto sólo valida el smoke test de runner. No valida Flutter, Dart, Android ni los ocho controles CI.

## Integración de app ciudadana — 2026-12-22
- Fuente: `DOC-20261220-WA0021.zip`; SHA-256 `e494314b13767517561d65090e03a114146a8fc09c69e2b0c1243f1cbbb86dfc`; integridad ZIP PASS.
- Ruta fuente: `SOS.PY_FINAL_INTEGRADO/mobile/panic_button_flutter-master/`.
- Inventario: 208 archivos y 2.131.131 bytes.
- La aplicación ciudadana aún NO está en GitHub. La integración disponible permitió modificar archivos de texto, pero no transferir los bytes del ZIP ni hacer push de un directorio local. No se creó una copia parcial que aparentara ser la app.
- Requiere una vía autenticada de carga/push de archivos para completar la importación.

## Preparación de seguridad
- Actualizado `.gitignore` raíz en commit `0b442a39eb68d22a3514fa4c902004b05c2e04df`.
- Ahora excluye `.env*` (con excepciones para ejemplos), `google-services.json`, `GoogleService-Info.plist`, `firebase_options.dart`, service-account JSON, `key.properties`, keystores y extensiones de claves/certificados privados.
- Debe comprobarse el ignore efectivo al materializar la app; `.gitignore` no sustituye el escaneo de secretos antes del commit.

## Bloqueos técnicos de la app ciudadana (fuente ZIP)
- `lib/main.dart` importa `lib/firebase_options.dart`, ausente. El análisis/compilación puede fallar por URI inexistente.
- Android aplica Google Services, pero falta `google-services.json`.
- `android/gradle.properties` contiene `org.gradle.java.home=C:\\Program Files\\Android\\Android Studio\\jbr`, incompatible con runner Ubuntu. La corrección prevista es eliminar sólo esa línea y dejar que Gradle use el JDK del entorno.
- No existe `key.properties` ni keystore; no intentar build release firmado.
- No se ejecutó `flutter analyze`, `flutter test` ni build porque la app aún no está importada y Flutter/Dart no están instalados en este entorno de trabajo.

## Estado de la app policial
- `mobile/police_response_app`: 10 archivos, sin `pubspec.lock`, pruebas ni scaffold Android/iOS.
- El script `scripts/bootstrap-police-platforms.sh` genera plataformas sin sobrescribir carpetas existentes.
- Firebase institucional y endpoint backend no están configurados. `https://TU-SERVIDOR` es un marcador.
- No inventar project ID, package ID, endpoint, secretos ni credenciales.

## Límites de auditoría
- Búsqueda inicial heurística por nombres y patrones: no encontró los archivos de secretos habituales en las dos apps. No garantiza ausencia absoluta de secretos y no inspecciona historial Git, que no existe en el ZIP.
- El repositorio es público: no subir secretos ni datos personales.
