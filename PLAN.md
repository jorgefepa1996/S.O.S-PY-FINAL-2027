# PLAN — S.O.S-PY-FINAL-2027

## Objetivo
Integrar las aplicaciones de S.O.S.PY de forma segura y construir controles independientes en GitHub Actions para Dart, Flutter y Android.

## Estado verificado
- [x] Repositorio público y workflow mínimo de runner verificado.
- [x] ZIP maestro verificado: 8.991.621 bytes, 574 entradas, 481 archivos; SHA-256 `e494314b13767517561d65090e03a114146a8fc09c69e2b0c1243f1cbbb86dfc`.
- [x] Paquete ciudadano preparado y validado: 208 archivos; SHA-256 `3a2c0ca394bdced3dbe90465cba9e79c9cf2ab81032406f2561521bba9927f66`.
- [x] App ciudadana importada en `mobile/panic_button_flutter-master/`; import workflow run `51169513204` success; commit `d5e58e041dc6eb141c3298d6ac7be06f4c5aede1`.
- [x] `pubspec.lock` actualizado y publicado correctamente por CI: run `51181659954`, `LOCKFILE_PUBLISH_RESULT=success`.
- [x] Flutter 3.50.4 / Dart 3.14.4 instalados y `flutter pub get` correcto en run `51181659954`.
- [x] Se corrigió `AppTheme.orange500` en commit `0defd77a843004dc9f7b972a467f28741a36cc1a`; el análisis ya no reporta ese getter inexistente.
- [x] `flutter test --no-pub`: 6/6 pruebas aprobadas en run `51181659954`.
- [ ] `flutter analyze` sigue fallando por cinco errores de configuración Firebase ausente; no se considera validación completa.
- [ ] Incorporar configuración Firebase oficial y privada: `lib/firebase_options.dart`, `android/app/google-services.json` y, si iOS está en alcance, `ios/Runner/GoogleService-Info.plist`.
- [ ] Auditar el scaffold policial antes de incorporarlo.
- [ ] Crear ocho controles CI independientes, con alcance y validaciones verificables.

## Hallazgos y decisiones
- `lib/main.dart`, `lib/services/background_service.dart` y `lib/services/cleanup_service.dart` importan `firebase_options.dart`, que no existe en `main`; faltan también las referencias `DefaultFirebaseOptions` usadas por main y background service.
- Run `51181659954`: `flutter analyze` reportó 321 issues, incluidos cinco errores de URI/identificador por Firebase; los restantes son warnings e infos (incluidas APIs deprecadas). El getter `orange500` ya no aparece como error.
- Android aplica Google Services; falta `google-services.json`. No validar build Android con Firebase hasta disponer de configuración autorizada.
- No existe `key.properties` ni keystore; no intentar build release firmado.
- No inventar valores Firebase, endpoints, package IDs ni secretos.
- No modificar lógica de negocio durante la importación; excluir credenciales y configuración privada.
- El ZIP maestro no contiene metadatos Git; no se reconstruye historial.
- Se conserva el repositorio `jorgefepa1996/S.O.S-PY-FINAL-2027`.

## Requisito funcional documentado — 2026-12-22
- [x] Se creó `docs/ARQUITECTURA-FUNCIONAL.md` para registrar el enrolamiento con cédula frente/dorso, selfie y prueba de vida, muestra/plantilla de voz, búsqueda dirigida desde Dashboard por cédula, fuentes policiales y móviles participantes, análisis asistido por IA y confirmación humana.
- [x] Se documentaron límites: no vigilancia continua ni activación remota silenciosa; fuentes sujetas a acceso legítimo; coincidencias no concluyentes ni acciones automáticas.
- [x] Se marcaron como pendientes la implementación, integraciones, autorizaciones, evaluación de precisión, protección, conservación y auditoría. La documentación no acredita disponibilidad operativa.

## Decisión funcional añadida — 2026-12-22
- [x] Los teléfonos registrados y habilitados pueden recibir automáticamente órdenes de búsqueda y ejecutar en segundo plano las tareas permitidas.
- [x] Se especificaron autenticación del dispositivo, alcance por búsqueda/expediente, vigencia, cancelación y auditoría de emisión/recepción/ejecución/rechazo/expiración.
- [x] La recepción automática no habilita encender cámara o micrófono en silencio, eludir permisos ni mantener vigilancia continua. La captura nueva requiere controles visibles, permisos y habilitación aplicable.
- [x] Se documentaron límites de ejecución impuestos por Android/iOS; no se garantiza ejecución inmediata si el sistema operativo la restringe.
- [ ] Diseñar e implementar el protocolo de órdenes remotas y su ejecución móvil después de análisis de amenazas, autorización y diseño verificable.

## Diagnóstico CI Flutter — run 51181659954
- [x] `flutter pub get`: success.
- [x] Publicación de `pubspec.lock`: success.
- [x] `flutter test --no-pub`: 6/6 success.
- [x] El arreglo de `AppTheme.orange500` está validado: ya no figura entre los errores.
- [ ] `flutter analyze`: failure por configuración Firebase ausente (imports de `firebase_options.dart` en main/background_service/cleanup_service y referencias `DefaultFirebaseOptions`).
- [ ] Warnings e infos de lint: revisar por grupos después de resolver los errores de configuración, sin hacer cambios masivos no relacionados.

## Bloqueo Firebase
La app no puede completar análisis ni validación de inicialización Firebase hasta recibir configuración oficial del proyecto correcto. Se excluyeron credenciales del ZIP por seguridad. No fabricar archivos ni valores. El propietario debe generar la configuración con Firebase Console/FlutterFire CLI autenticado y entregarla por canal privado. No se cambia la inicialización para saltar Firebase sin decisión explícita, porque afecta Auth, FCM y el servicio en segundo plano.

## Próxima tarea atómica
Auditar el scaffold policial existente (archivos, estructura, dependencias, plataformas y puntos de entrada) y documentar hallazgos antes de modificarlo. No implementar integración ni endpoints inventados.
