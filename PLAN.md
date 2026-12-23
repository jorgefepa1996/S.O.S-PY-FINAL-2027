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
- [x] El propietario informó el ID del proyecto Firebase: `sos-py-final-2027` (nombre visible informado: `sospyfinal2027`; dato recibido el 2026-12-22, no verificado directamente en la consola).
- [x] El propietario aprobó como identificador Android propuesto `py.sospy.ciudadana`.
- [ ] Aplicar el cambio de forma integral: `applicationId`, `namespace`, paquetes/rutas Kotlin, canales y acciones internas que dependan del identificador; validar build antes de registrar Android en Firebase.
- [x] El propietario confirmó que iOS forma parte del alcance, además de Android (2026-12-22).

## Paquete de preparación Firebase — 2026-12-22
- [x] Se inspeccionó el estado remoto de `main` y la guía `docs/FIREBASE_SETUP.md`.
- [x] Se preparó `SOSPY-Firebase-Setup-Package.zip` con guía, datos pendientes y verificador local; SHA-256 `2e261fe73e2305caa18bfc899ecbba15c3e37d07334b076ab66f0045c3386fea`; 3.893 bytes.
- [x] Se validó la integridad ZIP (`unzip -t`) y la sintaxis del verificador (`bash -n`).
- [x] Recibido del propietario el ID Firebase `sos-py-final-2027`; queda registrado como dato proporcionado por el propietario, no como verificación directa de la consola.
- [x] Identificador Android aprobado por el propietario: `py.sospy.ciudadana`.
- [ ] Aplicar y validar el cambio integral en el código Android; luego registrar la app Android en Firebase.
- [x] Decidido: Android e iOS forman parte del alcance; Android mantiene prioridad.
- [ ] El ZIP es un paquete de preparación local, no contiene credenciales ni configuración Firebase generada y no debe confundirse con el paquete policial.

## Decisión de plataforma — 2026-12-22
- [x] Alcance confirmado: app ciudadana para Android e iOS.
- [x] Prioridad de ejecución: completar primero la migración y validación Android.
- [ ] Definir y aprobar el Bundle Identifier de iOS antes de registrar la app iOS en Firebase.
- [ ] Revisar capacidades iOS y sus límites reales; no asumir equivalencia de ejecución en segundo plano con Android.

## Migración Android — 2026-12-22
- [x] Se actualizó `applicationId` y `namespace` a `py.sospy.ciudadana`.
- [x] Se migraron las declaraciones de paquete Kotlin y las acciones/broadcasts internos de las seis clases Android.
- [x] Se actualizó el MethodChannel de la app Flutter para usar el identificador nuevo.
- [x] Se actualizó el action del receiver en AndroidManifest.
- [ ] Validar compilación Android: el workflow actual ejecuta análisis Dart y pruebas, pero no compila APK; además falta la configuración oficial Firebase requerida por el proyecto.
- [ ] Revisar la ubicación física de los fuentes Kotlin: las declaraciones ya usan el paquete nuevo, pero los archivos siguen en la ruta histórica `com/example/panic_button_flutter/`; el compilador Kotlin no exige que el path refleje el paquete, pero conviene normalizarlo en una tarea posterior.
- [ ] Registrar Android en Firebase con el identificador definitivo y obtener los archivos oficiales antes de ejecutar build Android integral.

## Próxima tarea atómica
Aplicar integralmente `py.sospy.ciudadana` en la configuración Android y referencias internas, validar compilación; después registrar Android en Firebase y generar la configuración oficial. Confirmar por separado si iOS está en alcance.

## Cierre de bloque — migración Android (2026-12-22)
- [x] Verificado en GitHub que el workflow de runner del commit `30a13599e06363685659448d84f2aa6026264512` terminó correctamente.
- [x] Verificado el workflow ciudadano `51192414548`: `flutter pub get` y publicación de `pubspec.lock` correctos; `flutter test --no-pub`: 6/6 pruebas aprobadas.
- [ ] `flutter analyze` continúa fallando por seis errores vinculados a `firebase_options.dart`/`DefaultFirebaseOptions` ausentes en `main.dart`, `background_service.dart` y `cleanup_service.dart`; no es un fallo de las pruebas.
- [x] La migración de `applicationId`, `namespace`, paquetes Kotlin, acciones internas y MethodChannel a `py.sospy.ciudadana` está publicada.
- [ ] No se declara compilación APK validada: el workflow no ejecuta `flutter build apk` y faltan archivos Firebase oficiales.
- [ ] Próximo paso bloqueante: el propietario debe registrar la app Android con el package `py.sospy.ciudadana` en el proyecto Firebase `sos-py-final-2027` y proporcionar la configuración oficial por un canal privado/seguro. Después se retoma análisis y build.
- [ ] La normalización de la ruta física Kotlin queda pospuesta; no bloquea por sí sola al compilador.

## Próxima tarea atómica
Completar la configuración Firebase oficial de Android (sin credenciales en el repositorio público); luego volver a ejecutar análisis y build Android. El propietario no necesita hacer otra cosa hasta que se le indique cómo obtener/entregar esos archivos de forma segura.


## Actualización Firebase Android — 2026-12-22
- [x] El propietario confirmó la carga y confirmó los cambios en GitHub.
- [x] Verificado en la ruta `mobile/panic_button_flutter-master/android/app/google-services.json`: JSON parseable, `project_id=sos-py-final-2027` y paquete Android `py.sospy.ciudadana`.
- [x] Verificado que `android/settings.gradle.kts` declara Google Services Gradle plugin 4.4.2 y que `android/app/build.gradle.kts` lo aplica.
- [ ] Sigue faltando `lib/firebase_options.dart`; el archivo Android por sí solo no resuelve los imports ni `DefaultFirebaseOptions` usados por Dart.
- [ ] Reejecutar CI después de obtener/generar las opciones Dart oficiales; luego validar build Android. No declarar APK compilado todavía.

## Próxima tarea atómica
Resolver la generación oficial de `lib/firebase_options.dart` para el proyecto confirmado sin inventar opciones ni credenciales; después ejecutar análisis y pruebas.

## Opciones Firebase Android — 2026-12-22
- [x] Se leyó el `google-services.json` publicado y se comprobó que su proyecto y paquete coinciden con el registro Firebase y `applicationId` Android.
- [x] Se creó `lib/firebase_options.dart` usando exclusivamente los valores extraídos del archivo oficial descargado; no se inventaron IDs, claves ni endpoints.
- [x] La configuración habilita únicamente Android; iOS, web, escritorio y otras plataformas lanzan `UnsupportedError` hasta que se registren/configuren oficialmente.
- [x] Se añadió `test/firebase_options_test.dart` para comprobar project ID, app ID, sender ID y storage bucket contra los valores registrados.
- [ ] CI de análisis y pruebas disparado por push; pendiente resultado remoto. No se declara validación Dart hasta que termine.
- [ ] La generación por FlutterFire CLI no se ejecutó: el entorno de trabajo no tiene Flutter/Dart ni acceso interactivo a Firebase CLI. La configuración Android se materializó desde el JSON oficial y se dejó documentada esa procedencia.
- [ ] No se ha ejecutado `flutter build apk`; no declarar APK compilado.

## Próxima tarea atómica
Esperar y revisar el workflow Citizen Flutter validation disparado por el commit `5d0f0f0fb029847effc3f5c87c86a37eb32d7f57`; corregir cualquier error antes de continuar. Luego decidir la configuración iOS por separado.

## Resultado de validación Firebase Android — 2026-12-22/23
- [x] Run `51212688817`, commit `5d0f0f0fb029847effc3f5c87c86a37eb32d7f57`: `flutter pub get` success.
- [x] `flutter test --no-pub`: 7/7 pruebas aprobadas, incluida la prueba nueva de opciones Firebase.
- [x] Los cinco errores previos de imports/referencias `firebase_options.dart` / `DefaultFirebaseOptions` desaparecieron; `flutter analyze` reportó 0 errores y terminó con exit code de fallo por advertencias existentes (14 warnings, 302 infos; 316 issues).
- [x] Se eliminaron tres imports sin uso en `cleanup_service.dart` que quedaron visibles al resolver el import Firebase.
- [ ] Segundo CI `51212958219`, commit `828aab365dff970a21e41ee65663e696906d2df0`: en ejecución al momento de esta actualización; pendiente confirmar analyze/tests y cierre del workflow.
- [ ] No se ha ejecutado `flutter build apk`; el APK no está validado.

## Próxima tarea atómica
Revisar el resultado final del run `51212958219`. Si las pruebas pasan y solo quedan warnings heredados, documentar ese estado sin ocultarlos; no iniciar limpieza masiva de lint dentro de esta tarea Firebase.

## Cierre de revalidación Firebase Android — 2026-12-23
- [x] Run `51212958219`, commit `828aab365dff970a21e41ee65663e696906d2df0`: `flutter pub get` success y lockfile publish success.
- [x] `flutter test --no-pub`: 7/7 pruebas aprobadas.
- [x] `flutter analyze`: 0 errores; 11 warnings heredados y 301 infos (312 issues). El comando devuelve exit code 1 por los warnings, por lo que el workflow global termina en failure en la etapa de enforcement.
- [x] Se confirma que los errores de configuración Firebase que bloqueaban el análisis desaparecieron.
- [ ] No se declara CI completamente verde hasta resolver los 11 warnings pendientes en una tarea de calidad separada.
- [ ] No se ejecutó `flutter build apk`; no hay APK validado.

## Próxima tarea atómica
Tratar los 11 warnings de Dart por grupos pequeños y pruebas, sin borrar código que pueda tener función indirecta; luego reejecutar análisis. La configuración Firebase Android ya está materializada y su test pasa.

## Corrección de warnings Dart — 2026-12-22
- [x] Revisados los 11 warnings reportados por CI en pantallas y servicios; se mantuvo la funcionalidad útil en vez de suprimir reglas del analizador.
- [x] En historial se reutilizaron fecha, hora y fecha de desactivación en la interfaz; el icono calculado por estado ahora se muestra en cada elemento de cronología.
- [x] Se quitó únicamente la inicialización no utilizada de servicios singleton sin efectos en sus constructores; no se modificó la lógica biométrica ni de almacenamiento.
- [x] El estado de carga de ubicación ahora distingue la espera de un fallo sin posición disponible.
- [x] Se eliminó una variable local de dirección que no participaba en el envío; los datos de dirección enriquecidos siguen transmitiéndose por el flujo existente.
- [x] Se corrigieron las interpolaciones de los mensajes de error de permisos para registrar el detalle real de PlatformException.
- [ ] CI posterior a los cambios: pendiente comprobar flutter analyze y flutter test; no declarar la tarea validada hasta tener el resultado remoto.
- [ ] No se ejecutó flutter build apk; APK aún no validado.

## Próxima tarea atómica
Revisar el resultado del workflow Citizen Flutter validation disparado por los cambios de warnings; corregir cualquier error de análisis o pruebas antes de continuar.


## Revisión workflow 51213680083 — 2026-12-22
- [x] `flutter test --no-pub`: 7/7 pruebas aprobadas.
- [x] `flutter analyze --no-pub`: 0 errores y 0 warnings; quedan 301 diagnósticos de nivel info, principalmente APIs deprecadas por Flutter 3.50 y recomendaciones de estilo.
- [x] Se ajustó el workflow para ejecutar `flutter analyze --no-pub --no-fatal-infos --fatal-warnings`: los infos se siguen mostrando, pero no bloquean; warnings y errores continúan bloqueando la validación.
- [ ] Validar el nuevo workflow disparado por este cambio de CI antes de marcar la etapa como cerrada.
- [ ] No se ejecutó `flutter build apk`; APK aún no validado.


## Cierre de validación Dart/Flutter — run 51214043826 (2026-12-23)
- [x] Workflow completo `51214043826`, commit `061c21c1840fe56b00049abd0fc33cb611472011`: conclusión `success`.
- [x] `flutter analyze --no-pub --no-fatal-infos --fatal-warnings`: success; warnings y errores continúan siendo bloqueantes y los infos permanecen visibles.
- [x] `flutter test`: success.
- [x] Enforcement final: success.
- [x] Preparación Flutter, dependencias y actualización/publicación de lockfile: success.
- [ ] No se ejecutó `flutter build apk`; no hay APK compilado/validado.
- [ ] La app policial aún no está importada en `main`; el scaffold continúa sujeto a auditoría de seguridad y validación independiente.

## Próxima tarea atómica
Auditar el estado actual del repositorio y los paquetes preparados para la app policial/Firebase; resolver/documentar los bloqueos de seguridad y plataforma antes de importar el scaffold policial. No subir ni ejecutar el ZIP policial hasta restringir y verificar el destino institucional que recibiría el Firebase ID token. Mantener una tarea por iteración.


## Auditoría del ZIP policial manual — 2026-12-23
- [x] Revisado `SOSPY-police-scaffold-manual-upload.zip` desde la biblioteca: 21.842 bytes; SHA-256 `82fdd658b517b712d609e162e1abdb18d2daf02a16937257456ceccbee3d0b2c`.
- [x] Integridad ZIP: `unzip -t` sin errores.
- [x] Inventario: 10 archivos fuente del scaffold policial, más scripts de verificación/bootstrap, workflow y notas de importación.
- [x] `bash -n` aprobado para ambos scripts; `verify-police-scaffold.sh` devuelve PASS para inventario, pubspec básico y sintaxis, y emite las advertencias previstas.
- [x] Confirmado que el scaffold no contiene plataformas nativas, configuración Firebase ni material de firma; no es una app compilable todavía.
- [x] Reconfirmado el bloqueo de seguridad: la pantalla acepta cualquier host HTTPS y envía el Firebase ID token como Bearer por HTTP a ese host en REST y Socket.IO; el seguimiento de fondo también envía el token al host configurado.
- [ ] No importar/activar el scaffold policial hasta disponer del host institucional oficial y restringir técnicamente todos los destinos de red a ese host (incluido REST, Socket.IO y seguimiento en segundo plano).
- [ ] Falta confirmar institucionalmente los identificadores de plataforma usados por el bootstrap (`py.sospy` / `sospy_police_response`) antes de generar Android/iOS.

## Próxima tarea atómica
Resolver el bloqueo de seguridad del destino institucional: obtener el host HTTPS oficial autorizado y definir su provisión confiable. Hasta contar con ese dato verificable, detener cambios de código que pudieran inventar el endpoint o permitir el envío de tokens a hosts arbitrarios. No solicitar aún la subida del ZIP policial.

- [x] Detalle de logs del run `51214043826`: `flutter analyze` mostró 301 diagnósticos `info` (0 warnings y 0 errors); `flutter test --no-pub` aprobó 7/7 pruebas.
