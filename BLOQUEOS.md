# BLOQUEOS — S.O.S-PY-FINAL-2027

## Importación de app ciudadana — 2026-12-22
- Paquete exacto: 208 archivos, 1.414.203 bytes; SHA-256 `3a2c0ca394bdced3dbe90465cba9e79c9cf2ab81032406f2561521bba9927f66`.
- Workflow `.github/workflows/import-citizen-zip.yml`: run `51169513204`, estado `completed/success`; verificación, extracción y commit correctos.
- Commit de importación: `d5e58e041dc6eb141c3298d6ac7be06f4c5aede1`.
- Verificados en `main`: `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, configuración Gradle Kotlin DSL y las dos pruebas Flutter conservadas.
- El ZIP temporal fue retirado del repositorio tras la importación.
- La ejecución exitosa valida transferencia e inventario; no equivale a pruebas Flutter ni build Android.

## Configuración y validación Flutter
- `pubspec.yaml` declara Dart `^3.11.1`; `pubspec.lock` declara Flutter `>=3.38.4` y Dart `>=3.11.1 <4.0.0`.
- Workflow de CI preparado para Flutter 3.38.4, `flutter pub get --enforce-lockfile`, `flutter analyze` y `flutter test`. Pendiente verificar su primera ejecución.
- `lib/main.dart` importa `lib/firebase_options.dart`, ausente en la rama `main`. No generar valores ficticios. El analizador puede señalar este import faltante.
- Android aplica el plugin Google Services; no está publicado `android/app/google-services.json`. No ejecutar build Android hasta disponer de configuración autorizada.
- No existe `key.properties` ni keystore; no intentar build release firmado.
- La ruta Java absoluta de Windows fue eliminada del paquete.

## Preparación de seguridad
- `.gitignore` raíz excluye secretos y configuraciones Firebase específicas, y conserva lockfiles.
- La búsqueda heurística no encontró archivos de secretos habituales en el paquete; no garantiza ausencia absoluta ni inspecciona historial Git.
- El repositorio es público: no subir secretos ni datos personales.

## Estado de la app policial
- `mobile/police_response_app`: 10 archivos, sin `pubspec.lock`, pruebas ni scaffold Android/iOS.
- `scripts/bootstrap-police-platforms.sh` genera plataformas sin sobrescribir carpetas existentes.
- Firebase institucional y endpoint backend no están configurados. `https://TU-SERVIDOR` es un marcador.
- No inventar project ID, package ID, endpoint, secretos ni credenciales.

## Incidencia CI Flutter — 2026-12-22
- Run `51171620773`, job `158042687577`: falló `flutter pub get --enforce-lockfile` antes de ejecutar análisis o pruebas.
- Causa observada en log: Flutter 3.38.4 instala Dart 3.10.3, pero `pubspec.yaml` exige `^3.11.1`.
- Se cambió el pin del workflow a Flutter 3.50.4, versión recomendada por el resolvedor de Pub.
- Estado: corrección publicada; pendiente nueva ejecución para confirmar que el SDK resuelve dependencias y permite ejecutar analyze/test. No marcar validación como aprobada hasta obtener esos resultados.

## Incidencia lockfile Flutter — 2026-12-22
- Run `51179264886`: Flutter 3.50.4 / Dart 3.14.4 instalados correctamente.
- `flutter pub get --enforce-lockfile` falló porque `pubspec.lock` está desincronizado con `pubspec.yaml` (22 cambios propuestos; `another_telephony` quedó como dependencia obsoleta no declarada).
- Búsqueda de código para `another_telephony` sin resultados en el repositorio.
- Workflow ajustado para ejecutar `flutter pub get` y, en pushes a `main`, publicar el lockfile regenerado; permisos `contents: write` limitados a este workflow.
- Estado: pendiente ejecución y revisión. Analyze/tests aún no han sido ejecutados en el run anterior.


## Incidencia de publicación lockfile — run 51179778220
- Flutter 3.50.4 / Dart 3.14.4 y flutter pub get finalizaron correctamente.
- El lockfile se regeneró en el runner, pero no quedó publicado en main: el push fue rechazado por non-fast-forward (el remoto avanzó desde el checkout del runner).
- flutter test --no-pub terminó con 6/6 pruebas aprobadas.
- flutter analyze quedó omitido debido al fallo del paso de publicación.
- Workflow corregido en commit 062391fd26db227a7fc98102c146092d65de2f37: fetch + rebase antes de push; el paso de publicación continúa sin bloquear analyze/tests y la validación final verifica también el resultado de publicación.
- Pendiente: confirmar en el siguiente run que pubspec.lock se publica y que analyze/tests se ejecutan. No declarar CI aprobado antes de ello.

## Diagnóstico Flutter CI — run 51180093161
- `flutter pub get`: success con Flutter 3.50.4 / Dart 3.14.4.
- `flutter test --no-pub`: 6/6 pruebas aprobadas.
- `flutter analyze --no-pub`: failure por errores reales de código/configuración: falta `lib/firebase_options.dart` (referencias desde `main.dart`, `services/background_service.dart` y `services/cleanup_service.dart`); `DefaultFirebaseOptions` queda sin definir; `AppTheme.orange500` no existe en `theme.dart`.
- No generar `firebase_options.dart` con valores inventados. Se necesita configuración Firebase autorizada del proyecto (o una decisión explícita de arquitectura para desacoplar Firebase en desarrollo).
- La publicación del lockfile falló antes del rebase: `git rebase origin/main` reportó cambios sin guardar en el working tree después de `flutter pub get`.
- Corrección publicada en commit `6d5418e3d5c9ce9448fae489ddd89ad6a6c86e62`: rebase con `--autostash`.
- Run de comprobación de la corrección: `51181110912`, pendiente de ejecución al actualizar este documento.
- Estado: no aprobar validación global hasta confirmar publicación del lockfile y resolver los errores de análisis.

## Firebase pendiente: configuración legítima del proyecto
- Confirmado en CI (run `51181110912`): faltan `lib/firebase_options.dart` y `DefaultFirebaseOptions` en `main.dart` y `background_service.dart`; `cleanup_service.dart` también importa el archivo inexistente.
- La configuración y credenciales Firebase fueron excluidas del ZIP de importación por seguridad. No crear `firebase_options.dart`, `google-services.json` ni `GoogleService-Info.plist` con valores inventados.
- Para cerrar este bloqueo se requiere que el propietario del proyecto genere/descargue la configuración oficial para Android/iOS desde Firebase Console (o ejecute FlutterFire CLI autenticado en el proyecto Firebase correcto) y la entregue por un canal privado. No publicar secretos en repositorios públicos.
- Hasta disponer de esa configuración no se puede validar la inicialización real de Firebase, FCM, Auth ni el servicio en segundo plano.
- No se modifica aún la inicialización para omitir Firebase: eso cambiaría comportamiento de autenticación y notificaciones y requiere decisión explícita sobre el modo offline/desarrollo.
