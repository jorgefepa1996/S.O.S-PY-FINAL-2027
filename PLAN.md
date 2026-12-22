# PLAN — S.O.S-PY-FINAL-2027

## Objetivo
Integrar las aplicaciones de S.O.S.PY de forma segura y construir controles independientes en GitHub Actions para Dart, Flutter y Android.

## Estado verificado
- [x] Repositorio público y workflow mínimo de runner verificado.
- [x] ZIP maestro verificado: 8.991.621 bytes, 574 entradas, 481 archivos; SHA-256 `e494314b13767517561d65090e03a114146a8fc09c69e2b0c1243f1cbbb86dfc`.
- [x] Paquete ciudadano preparado y validado: 208 archivos; SHA-256 `3a2c0ca394bdced3dbe90465cba9e79c9cf2ab81032406f2561521bba9927f66`.
- [x] Workflow `.github/workflows/import-citizen-zip.yml` ejecutado con éxito (run `51169513204`): validó hash, 208 archivos, lockfile, dos tests y ruta Java.
- [x] App ciudadana importada en `mobile/panic_button_flutter-master/`; commit `d5e58e041dc6eb141c3298d6ac7be06f4c5aede1`.
- [x] Verificación remota: `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, configuración Android Kotlin DSL y dos archivos de pruebas presentes.
- [x] Se confirmó Dart `^3.11.1` en pubspec. La primera ejecución de CI demostró que Flutter 3.38.4 incluye Dart 3.10.3 y no satisface esa restricción; se ajustó CI a Flutter 3.50.4, versión sugerida por el resolvedor de dependencias.
- [ ] Reejecutar `flutter pub get --enforce-lockfile`, `flutter analyze` y `flutter test` con Flutter 3.50.4; la primera ejecución falló antes del análisis por incompatibilidad del SDK.
- [ ] Resolver configuración Firebase legítimamente: faltan `lib/firebase_options.dart` y `android/app/google-services.json`; no inventar configuración.
- [ ] Incorporar scaffold policial auditado.
- [ ] Crear ocho controles CI independientes.

## Hallazgos y decisiones
- `lib/main.dart` importa `lib/firebase_options.dart`, que no está en la rama `main`; el análisis puede reportar ese error hasta que se incorpore la configuración autorizada.
- Android aplica Google Services; falta `google-services.json`. Esto bloquea la configuración/build Android que aplique el plugin, no es requisito para ejecutar análisis Dart y pruebas unitarias.
- No existe `key.properties` ni keystore; no intentar build release firmado.
- No inventar valores Firebase, endpoints, package IDs ni secretos.
- No modificar lógica de negocio durante la importación; excluir credenciales y configuración privada.
- El ZIP no contiene metadatos Git; no se reconstruye historial.
- Se conserva el repositorio `jorgefepa1996/S.O.S-PY-FINAL-2027`.

## Requisito funcional documentado — 2026-12-22
- [x] Se creó `docs/ARQUITECTURA-FUNCIONAL.md` para registrar el enrolamiento con cédula frente/dorso, selfie y prueba de vida, muestra/plantilla de voz, búsqueda dirigida desde Dashboard por cédula, fuentes policiales y móviles participantes, análisis asistido por IA y confirmación humana.
- [x] Se documentaron límites: no vigilancia continua ni activación remota silenciosa; fuentes sujetas a acceso legítimo; coincidencias no concluyentes ni acciones automáticas.
- [x] Se marcaron como pendientes la implementación, integraciones, autorizaciones, evaluación de precisión, protección, conservación y auditoría. La documentación no acredita disponibilidad operativa.

## Decisión funcional añadida — 2026-12-22
- [x] Se incorporó la confirmación del responsable: los teléfonos registrados y habilitados pueden recibir automáticamente órdenes de búsqueda y ejecutar en segundo plano las tareas permitidas, sin exigir abrir manualmente la aplicación para cada orden.
- [x] Se especificaron autenticación del dispositivo, alcance por búsqueda/expediente, vigencia, cancelación y auditoría de emisión/recepción/ejecución/rechazo/expiración.
- [x] Se aclaró que la recepción automática no habilita encender cámara o micrófono en silencio, eludir permisos ni mantener vigilancia continua. La captura nueva requiere controles visibles, permisos y habilitación aplicable.
- [x] Se documentaron límites de ejecución impuestos por Android/iOS y que no se garantiza ejecución inmediata si el sistema operativo la restringe.
- [x] Actualización publicada en `docs/ARQUITECTURA-FUNCIONAL.md`, commit `55073f9a5b30387626d675f76d2a9e0a8113b2d3`.
- [ ] Diseñar e implementar el protocolo de órdenes remotas y su ejecución móvil; permanece fuera del código hasta completar análisis de amenazas, autorización y diseño verificable.

## Diagnóstico de CI — 2026-12-22
- [x] Primera ejecución del workflow: run `51171620773`, job `158042687577`.
- [x] Checkout y configuración de Flutter finalizaron correctamente.
- [x] `flutter pub get --enforce-lockfile` falló porque Flutter 3.38.4 instaló Dart 3.10.3, incompatible con `sdk: ^3.11.1`.
- [x] Análisis y pruebas quedaron omitidos; no hay resultados de tests todavía.
- [x] Se actualizó el workflow para usar Flutter 3.50.4, sugerido por el resolvedor. Pendiente comprobar el resultado real.

## Próxima tarea atómica
Reejecutar la validación Flutter con el SDK corregido; revisar logs de `pub get`, análisis y pruebas antes de modificar código de la aplicación.


## Diagnóstico CI Flutter — run 51179264886
- [x] Flutter 3.50.4 / Dart 3.14.4 instalados correctamente.
- [x] `flutter pub get --enforce-lockfile` detectó que el lockfile no corresponde al manifiesto: 22 cambios de dependencias y eliminación de `another_telephony`, que no figura en `pubspec.yaml`.
- [x] Búsqueda de código en el repositorio para `another_telephony`: sin resultados.
- [x] Workflow actualizado para regenerar `pubspec.lock` con `flutter pub get` y publicar el lockfile actualizado en pushes a `main`; después ejecutará analyze y tests.
- [ ] Esperar run posterior al commit `efe702b`; confirmar actualización del lockfile, analyze y tests.

## Próxima tarea atómica
Revisar el run de CI disparado por el cambio del workflow; si la resolución termina bien, revisar y corregir errores demostrados por analyze/tests antes de continuar.


## Diagnóstico CI Flutter — run 51179778220
- [x] Flutter 3.50.4 / Dart 3.14.4 y resolución de dependencias completados correctamente.
- [x] flutter pub get regeneró el lockfile en el runner; el archivo remoto main aún conservaba la versión anterior al revisar el run.
- [x] flutter test --no-pub se ejecutó: 6/6 pruebas pasaron (3 de outbox y 3 de shake detector).
- [x] Causa del fallo de publicación identificada en logs: git push fue rechazado por actualización remota no incorporada (fetch first / non-fast-forward).
- [ ] flutter analyze no se ejecutó en este run porque el paso anterior falló.
- [x] Workflow corregido en commit 062391fd26db227a7fc98102c146092d65de2f37: obtiene origin/main, rebasea el commit del lockfile y publica; el paso de publicación no impide que analyze/tests se ejecuten; la comprobación final exige publicación exitosa en pushes a main.
- [ ] Verificar el siguiente run: publicación remota del lockfile, analyze y tests.

## Próxima tarea atómica
Comprobar el run disparado por 062391f; no avanzar hasta confirmar lockfile publicado, flutter analyze ejecutado y flutter test exitoso, corrigiendo cualquier error real.

## Resultado y siguiente paso — run 51180093161
- [x] Flutter 3.50.4 / Dart 3.14.4 y `flutter pub get`: success.
- [x] `flutter test --no-pub`: 6/6 pruebas aprobadas.
- [x] Se aislaron los errores de análisis: archivo `firebase_options.dart` ausente y referencias `DefaultFirebaseOptions` en tres archivos; getter `AppTheme.orange500` inexistente.
- [x] Se identificó la causa exacta del fallo de publicación: el rebase encontró modificaciones sin guardar en el working tree.
- [x] Corrección del workflow publicada: `git rebase --autostash origin/main`, commit `6d5418e3d5c9ce9448fae489ddd89ad6a6c86e62`.
- [ ] Verificar run `51181110912` para confirmar publicación del lockfile.
- [ ] Resolver `AppTheme.orange500` con un cambio de código validado.
- [ ] Obtener configuración Firebase legítima o acordar desacoplamiento de inicialización para el modo de desarrollo; no fabricar opciones ni credenciales.
- [ ] Repetir `flutter analyze` y pruebas tras cada corrección.

## Próxima tarea atómica
Confirmar que el run `51181110912` termina y que el lockfile queda publicado; después corregir el primer error de análisis que no dependa de credenciales (getter `orange500`) y volver a validar.

## Firebase — bloqueo de configuración
- [x] Confirmar en CI que la publicación del lockfile se ejecuta correctamente: run `51181110912`, `LOCKFILE_PUBLISH_RESULT=success`.
- [x] Corregir el getter `AppTheme.orange500` faltante, commit `0defd77a843004dc9f7b972a467f28741a36cc1a`.
- [ ] Validar el nuevo commit con `flutter analyze` y `flutter test`.
- [ ] Obtener configuración Firebase oficial del proyecto (sin fabricar credenciales ni publicar secretos).
- Bloqueo: `firebase_options.dart` no está en el repo; también faltan los archivos de configuración nativa Firebase. La validación completa de Firebase queda detenida hasta recibir la configuración oficial.
