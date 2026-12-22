# PLAN — S.O.S-PY-FINAL-2027

## Objetivo
Integrar las aplicaciones S.O.S.PY de forma segura y construir controles independientes en GitHub Actions para Dart, Flutter y Android.

## Estado verificado
- [x] Repositorio público y workflow mínimo de runner verificado.
- [x] ZIP maestro verificado: 8.991.621 bytes, 574 entradas, 481 archivos; SHA-256 `e494314b13767517561d65090e03a114146a8fc09c69e2b0c1243f1cbbb86dfc`.
- [x] Paquete ciudadano preparado y validado: 208 archivos; SHA-256 `3a2c0ca394bdced3dbe90465cba9e79c9cf2ab81032406f2561521bba9927f66`.
- [x] App ciudadana importada en `mobile/panic_button_flutter-master/`; import workflow run `51169513204` success; commit `d5e58e041dc6eb141c3298d6ac7be06f4c5aede1`.
- [x] `pubspec.lock` actualizado y publicado correctamente por CI: run `51181659954`, `LOCKFILE_PUBLISH_RESULT=success`.
- [x] Flutter 3.50.4 / Dart 3.14.4 y `flutter pub get` correctos en run `51181659954`.
- [x] Se corrigió `AppTheme.orange500` en commit `0defd77a843004dc9f7b972a467f28741a36cc1a`.
- [x] `flutter test --no-pub`: 6/6 pruebas aprobadas en run `51181659954`.
- [ ] `flutter analyze` sigue fallando por cinco errores de configuración Firebase ausente.
- [x] Auditoría inicial del scaffold policial fuente completada desde el ZIP maestro.
- [ ] Importar el scaffold policial auditado a GitHub en una tarea separada; actualmente `mobile/` en `main` contiene solo la app ciudadana.
- [ ] Resolver el host HTTPS institucional y su mecanismo seguro de provisión antes de permitir que la app policial envíe tokens Firebase.
- [ ] Obtener identificadores Android/iOS aprobados por la institución antes de generar plataformas nativas.
- [ ] Crear ocho controles CI independientes, con alcance y validaciones verificables.

## Hallazgos y decisiones
- Run `51181659954`: `flutter analyze` reportó 321 issues, incluidos cinco errores por `firebase_options.dart` ausente y referencias `DefaultFirebaseOptions`; el getter `orange500` ya no figura como error. Los restantes son warnings/infos.
- Para Firebase ciudadano se requieren configuración oficial del proyecto correcto; no fabricar opciones ni credenciales.
- El ZIP maestro contiene `mobile/police_response_app/` con 10 archivos de scaffold y `scripts/bootstrap-police-platforms.sh`, pero ninguno de ellos está actualmente importado en `main`.
- El scaffold policial no contiene `android/`, `ios/`, `pubspec.lock` ni pruebas Flutter. README declara expresamente que no es aún un proyecto ejecutable completo.
- El script de bootstrap fija `--org py.sospy` y el nombre `sospy_police_response`; no ejecutarlo hasta confirmar identificadores institucionales aprobados.
- El login policial inicializa Firebase sin opciones generadas; no podrá autenticarse hasta configurar Firebase institucional.
- Hallazgo de seguridad: el formulario policial permite introducir un host HTTPS arbitrario y después envía el Firebase ID token en el header Authorization a ese host. No desplegar ni probar con cuentas reales hasta restringir el destino a un host institucional confiable/provisionado. No inventar el host ni una allowlist.
- La cola policial usa almacenamiento seguro del dispositivo, pero los elementos no llevan un ámbito explícito de UID/servidor; revisar aislamiento de identidad antes de habilitar uso multiagente en un mismo dispositivo.
- El código declara seguimiento de fondo solo para Android en UI; la función iOS de background no implementa el ciclo de seguimiento. No prometer equivalencia iOS.
- No existe `key.properties` ni keystore; no intentar build release firmado.
- No inventar valores Firebase, endpoints, package IDs ni secretos.

## Requisito funcional documentado — 2026-12-22
- [x] Se documentó el enrolamiento con cédula frente/dorso, selfie y prueba de vida, muestra/plantilla de voz, búsqueda dirigida desde Dashboard por cédula, fuentes autorizadas, análisis asistido por IA y confirmación humana.
- [x] Se documentaron límites: no vigilancia continua ni activación remota silenciosa; fuentes sujetas a acceso legítimo; coincidencias no concluyentes ni acciones automáticas.
- [ ] Implementación, integraciones, autorizaciones, evaluación de precisión, protección, conservación y auditoría permanecen pendientes.

## Decisión funcional añadida — 2026-12-22
- [x] Los teléfonos registrados y habilitados pueden recibir automáticamente órdenes de búsqueda y ejecutar en segundo plano las tareas permitidas.
- [x] Se especificaron autenticación del dispositivo, alcance por búsqueda/expediente, vigencia, cancelación y auditoría de emisión/recepción/ejecución/rechazo/expiración.
- [x] La recepción automática no habilita encender cámara o micrófono en silencio, eludir permisos ni mantener vigilancia continua. La captura nueva requiere controles visibles, permisos y habilitación aplicable.
- [x] Se documentaron límites de ejecución impuestos por Android/iOS; no se garantiza ejecución inmediata si el sistema operativo la restringe.
- [ ] Diseñar e implementar el protocolo de órdenes remotas después de análisis de amenazas, autorización y diseño verificable.

## Diagnóstico CI Flutter — run 51181659954
- [x] `flutter pub get`: success.
- [x] Publicación de `pubspec.lock`: success.
- [x] `flutter test --no-pub`: 6/6 success.
- [x] El arreglo de `AppTheme.orange500` está validado.
- [ ] `flutter analyze`: failure por configuración Firebase ciudadana ausente (imports de `firebase_options.dart` en main/background_service/cleanup_service y referencias `DefaultFirebaseOptions`).
- [ ] Warnings e infos de lint: revisar por grupos después de resolver los errores de configuración.

## Configuración Firebase — app ciudadana (2026-12-22)
- [x] Inspeccionados los archivos reales de `main`: dependencias Firebase declaradas y referencias a `firebase_options.dart` confirmadas.
- [x] Confirmado que faltan `lib/firebase_options.dart`, `android/app/google-services.json` e `ios/Runner/GoogleService-Info.plist`.
- [x] Documentado el procedimiento oficial de configuración sin fabricar credenciales ni publicar secretos (`docs/FIREBASE_SETUP.md`).
- [ ] Configuración funcional bloqueada hasta recibir el ID real del proyecto Firebase y confirmar los identificadores Android/iOS.

## Próxima tarea atómica
Cargar el paquete manual `SOSPY-police-scaffold-manual-upload.zip` en la raíz del repositorio, comprobar los 10 archivos en `mobile/police_response_app/`, y verificar el workflow `Police scaffold validation`. Después resolver el host HTTPS institucional y el aislamiento UID/servidor antes de pruebas con cuentas reales.


## Paquete manual de scaffold policial — 2026-12-22
- [x] Paquete ZIP preparado con rutas relativas exactas a la raíz del repositorio: 10 archivos fuente originales, bootstrap original, validador y workflow CI.
- [x] Validación local: `bash -n` de ambos scripts y `scripts/verify-police-scaffold.sh` aprobados; ZIP íntegro.
- [ ] Carga manual del paquete a `main` y verificación del commit/ejecución CI pendientes.
- [x] No se añadieron plataformas Android/iOS, Firebase, credenciales ni IDs institucionales inventados.
- [ ] El host HTTPS arbitrario aún debe restringirse antes de enviar tokens Firebase; el bootstrap conserva `py.sospy` y `sospy_police_response` sin aprobación confirmada.
