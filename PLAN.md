# Integración de Claude y seguridad CI — 2026-12-31
- [x] PR #11 fusionado en `main`; commit `9dcf322f7071393ceaf665af9d2e1188cf376f71`.
- [x] Workflow ciudadano de solo lectura ejecutado en GitHub Actions: run `53036345579`, analyze/tests SUCCESS.
- [x] Se conserva el control de solo lectura al incorporar validación de build Android y artefacto.
- [ ] Reconciliar los 19 commits posteriores del bundle Claude (HEAD `41c75fbed14f4b18b55b70668376dc5cd31d0ae9`) con la rama de integración existente; no sobrescribir `main`.
- [ ] Completar PR #12 y ejecutar CI de integración.

## Dashboard — corrección atómica de compilación (2026-12-30)
- [x] Revisar el resultado del CI `52788436477`: instalación `npm ci` y tests Jest SUCCESS; build FAILURE por advertencias ESLint tratadas como errores.
- [x] Corregir la primera advertencia independiente: eliminar el import `ConnectionStatus` no utilizado de `src/App.tsx` (commit `ec070491013ef11db9d493e93cad4f35cc4240b3`).
- [ ] Ejecutar CI de nuevo y continuar con la siguiente advertencia real; no declarar el build aprobado hasta SUCCESS.

- [!] Primera ejecución `52784747870` detectó lockfile desincronizado (`yaml@2.9.1` ausente) y requerimiento de motor Node `>=24.12.0` en dependencia Firebase transitiva. Se ajustó workflow a Node `24.12.0`, regeneración controlada de lockfile y publicación del lock reconciliado como artifact para revisión.
- [ ] Nueva ejecución `52784933845` pendiente; no declarar build aprobada.

## Dashboard — primera validación web automatizada (2026-12-30)
- [x] Revisar árbol real del Dashboard: React/TypeScript, pantalla de login, centro de emergencias, mapa, historial, analítica, auditoría, gestión de usuarios y componente `SospyAIAssistant`.
- [x] Confirmar que el repositorio ya contiene políticas y pruebas de IA (`ai_assistant_policy`, `ai_audio_policy`, `ai_authorized_identity_search`, contexto y frescura de fuentes); no se debe recrear la IA desde cero.
- [x] Corregir `src/App.test.tsx`: el test heredado buscaba el enlace genérico de Create React App; ahora comprueba la pantalla real de acceso del operador y su botón.
- [x] Añadir `.github/workflows/dashboard-web-validation.yml` para `npm ci`, tests React y build de producción.
- [ ] CI Dashboard run `52784747870` pendiente; no declarar build web validada hasta su conclusión.
- [ ] Próxima tarea atómica: resolver cualquier fallo de CI y luego preparar captura visual real del Dashboard en entorno local aislado, sin credenciales por defecto ni servicios institucionales.

---

## App policial — APK debug compilada y artefacto verificado (2026-12-30)
- [x] CI `52775020699` SUCCESS para commit `359dcbe72ad30433bc7dced66d2e02c7987afcb9`: bootstrap Android/iOS, dependencias, `flutter analyze`, 41 tests, build Android debug y publicación del artefacto.
- [x] Artefacto `18252205636` descargado; ZIP íntegro; SHA-256 del ZIP `9be8dce4d10ec62293d6c7566fb49d024288f5fe5f71342a5e8b1338b3b8a179`.
- [x] APK extraído: `/mnt/data/sospy-police-debug.apk`, 151 MB; SHA-256 `b1511ad06a11e1d16d8bd3010411f1845513ae46c98527872ff2260b09fe4160`; integridad ZIP interna correcta.
- [ ] Pendiente instalación y recorrido visual en dispositivo Android físico. APK debug, no release firmada ni validación institucional.
- [ ] Próxima tarea: revisar Dashboard existente y preparar una vista/recorrido visual verificable; en paralelo, definir contratos y límites de la primera capacidad de IA asistiva sin inventar servicios ni dependencias.

---

## App policial — corrección de prueba de flujo demo (2026-12-30)
- [x] CI run 52773692460 diagnosticado: scaffold, bootstrap y `flutter analyze` SUCCESS; 40 tests SUCCESS y 1 widget test FAILED; por eso APK build y artifact fueron omitidos.
- [x] Causa inmediata observada: tras pulsar registro, el test no encontraba el agente en la pantalla siguiente. Se ajustó el test para quitar el foco/teclado antes de desplazar y pulsar el botón.
- [x] Cambio publicado en commit `212face48babfbf5b3fafdce7eb3bb36ff85ec25`.
- [ ] CI run 52774139746 sigue IN_PROGRESS al registrar esta nota. No marcar prueba ni APK verificadas hasta que tests, build APK y publicación de artifact finalicen SUCCESS.
- [ ] Tras CI: inspeccionar artifact, extraer APK y verificar integridad/hash. Es APK debug de validación, no release firmada ni prueba física.

---

## APK ciudadana — compilación y artefacto verificados (2026-12-30)
- [x] CI run 52698569337 SUCCESS para commit 530a52d2f15b4008fd3898a8187e4254a4aaf292: análisis, 41 pruebas, build Android debug, publicación y enforcement.
- [x] Artefacto GitHub 18219306585 descargado; ZIP íntegro (testzip=None).
- [x] APK extraído e inspeccionado: flutter-apk/app-debug.apk; 171886673 bytes; SHA-256 add1c5f03c66834b97c79b5b4c14607a80b33aacebd3f2de202e0c2088a029e1; archivo ZIP íntegro, AndroidManifest.xml presente, 24 DEX y 13 bibliotecas .so.
- [ ] Pendiente: prueba de instalación/ejecución en dispositivo Android real. Es APK debug, no release firmada; no equivale a validación integral del producto.
- Próxima tarea atómica: conectar la recuperación local de contraseña demo a la interfaz de login, manteniendo aislamiento de Firebase/servicios reales y añadiendo validación automatizada.

---

## Corrección CI ciudadano — 2026-12-30
- [x] Causa del APK omitido identificada en el run 52694930318: los pasos `analyze` y `tests` usan `continue-on-error: true`; la condición del build consultaba `steps.*.outcome`, que puede ser `failure` aunque la conclusión final del paso sea `success`.
- [x] Workflow corregido para condicionar el build con `steps.analyze.conclusion` y `steps.tests.conclusion`; se conserva el resultado `outcome` para detectar fallos reales en la etapa de compilación y publicación.
- [ ] Pendiente CI posterior al cambio para confirmar analyze, tests, build APK y publicación del artefacto. No declarar APK generada hasta verificar el run y su artifact.

---

S.O.S-PY — actualización de ejecución (2026-12-30)

- [x] Auditoría inicial de arranque ciudadano: se detectó que `main.dart` inicializaba Firebase y registraba el handler FCM antes de leer `is_simulation_mode`.
- [x] Corrección atómica: cargar primero `StorageService`; en modo demostración omitir `Firebase.initializeApp` y el registro del handler de mensajes en segundo plano. El modo institucional conserva ambos pasos.
- [x] Añadida política de arranque aislada y pruebas para demo, modo institucional y fallo de inicialización.
- [ ] CI Flutter pendiente para confirmar `flutter analyze`, `flutter test` y build Android debug.
- Hallazgo adicional de auditoría: recuperación de contraseña está desactivada en demo (la pantalla informa que no está disponible). El requisito del plan exige recuperación local demo; queda como tarea separada, sin mezclar con esta corrección.
- Alcance aún no auditado completamente: integridad del registro, perfil/expediente demo y recuperación institucional mediante Cloud Function.

---

# PRIORIDAD MAESTRA VIGENTE — SIMULACIÓN INTEGRAL S.O.S-PY (2026-12-29)

Esta sección prevalece sobre cualquier nota histórica que indique otro componente activo o contradiga el alcance de demostración solicitado.

## Alcance y conteo correcto
- 4 componentes principales de software: (1) app ciudadana, (2) app policial, (3) backend, (4) Dashboard.
- 7 líneas transversales: (5) ORIÓN IA/asistencia operativa, (6) seguridad y ciberseguridad, (7) identidad documental y biometría, (8) infraestructura/servidores, (9) integración institucional, (10) comunicaciones y geolocalización, (11) pruebas/auditoría/despliegue.
- Total: 11 líneas de trabajo, no 11 aplicaciones independientes. Identidad documental y biometría son parte de la base del registro y del expediente único; no son un agregado opcional ni una etapa para dejar al final.

## Objetivo inmediato obligatorio: demostración funcional integrada
Entregar dos APK de demostración (ciudadana y policial) y un Dashboard conectado a un entorno backend de simulación, usando exclusivamente datos ficticios:
- Crear cuenta, iniciar/cerrar sesión y recuperar acceso en modo demo sin depender de Firebase institucional, SMS, correo real ni host 911.
- Mostrar explícitamente MODO DEMOSTRACIÓN y separar almacenamiento, sesiones, tokens, notificaciones y endpoints del entorno institucional.
- Permitir recorrer las pantallas y funciones existentes; las operaciones que no puedan ejecutarse localmente deben mostrarse como simulaciones explícitas, no como acciones reales.
- Crear emergencias ficticias desde la app ciudadana y comprobar su recepción en Dashboard; simular asignación y estados de unidad desde la app policial/Dashboard conforme a contratos reales existentes.
- Prohibido enviar SOS, coordenadas, FCM, Socket.IO o credenciales a servicios reales desde el modo demo. Nunca presentar cuentas ficticias como agentes o identidades verificadas.
- El expediente demo debe contemplar los campos y etapas de identidad documental, rostro/prueba de vida y voz como datos ficticios o resultados simulados. No recolectar biometría real de personas para la demo.

## Orden de ejecución
1. Auditar y corregir la ruta ciudadana de registro/login/recuperación, y diseñar el aislamiento demo reutilizando dependencias presentes. Añadir pruebas unitarias antes de integrar pantallas.
2. Integrar registro/login/recuperación demo en la app ciudadana y bloquear en modo demo cualquier transporte a Firebase, FCM, Socket.IO y backend real. Validar tests/analyze.
3. Implementar modo demo aislado en la app policial: alta/login local ficticio, navegación y acciones operativas simuladas, sin exigir Firebase ni host institucional. Validar tests/analyze/build.
4. Implementar/activar entorno backend de simulación y contratos de eventos compatibles con el Dashboard; sin exponer el backend institucional ni reutilizar credenciales reales.
5. Conectar Dashboard al entorno demo y demostrar ciclo completo: alta/entrada ciudadana → emergencia ficticia → recepción Dashboard → asignación simulada → aceptación/en camino/en escena → cierre simulado.
6. Ejecutar pruebas de integración/E2E, análisis y builds; inspeccionar ambas APK y verificar aislamiento de red y datos. Corregir todos los fallos antes de entregar.
7. Incorporar la identidad visual acordada y completar las líneas transversales según dependencias y evidencias.
8. Solo después de superar validaciones, entregar ambas APK y guía de ejecución de la simulación.

## Reglas de avance
- Una tarea atómica por iteración; revisar estado real antes de modificar; pruebas mínimas en cada cambio; actualizar PLAN/TODO/BLOQUEOS.
- Mantener `main` intacta y trabajar en `integration/orionpy-unified-import`.
- No afirmar función implementada/verificada por documentación o scaffold solamente. Estados: definida, en desarrollo, implementada, verificada.
- No generar APK de entrega hasta que ambas apps y el Dashboard completen el flujo de simulación y se inspeccione el aislamiento.
- La demo no reemplaza ni habilita el entorno institucional. Credenciales, host, Firebase, permisos y aprobaciones oficiales siguen siendo requisitos separados para producción.

---

## Seguimiento adicional GPS policial — 2026-12-26

- [x] Alinear la validación local del timestamp GPS con el backend: no admitir capturas a más de cinco minutos en el futuro.
- [x] Añadir prueba de rechazo para +6 minutos y aceptación para +4 minutos.
- [ ] CI de la ampliación temporal: commit de código `b007f3f339fd1d42183f1cd259ab9ebabf742094`; pruebas añadidas en `ddcb6b84635644807fd57af1c743c079d6ae3840`. Pendiente confirmar una ejecución CI que valide el commit final.
- [x] Bloque previo de validación GPS (coordenadas/rangos/campos): CI `52007715302` SUCCESS para `cc34b88de16d2f4c3b4170dcef16d249fca4c792`.

## Estado verificado de la app policial — 2026-12-26 (actualización)

- Rama activa confirmada: `integration/orionpy-unified-import`; `main` permanece sin cambios.
- [x] Cola offline de acciones: valida ACK y transiciones `en_route|on_scene`; rechaza métodos, rutas, segmentos y estados fuera del contrato, y bloquea registros persistidos no admitidos sin borrarlos.
- [x] CI run `52007412357`, commit `72823e9e2ac0427bcea3391f0dd290c518de4939`: SUCCESS en validación del scaffold, instalación Flutter, dependencias y pruebas.
- [ ] En desarrollo: validar el esquema de ubicación GPS que se guarda en la cola offline contra `POST /api/police/mobile/location`.
- [x] CI de la validación de ubicación: run `52007715302`, commit `cc34b88de16d2f4c3b4170dcef16d249fca4c792`: SUCCESS.
- La autoridad para resolver emergencias desde la app policial, los identificadores institucionales, Firebase policial y el host HTTPS institucional continúan como bloqueos externos; no se simulan ni se sustituyen por valores inventados.

## Identidad oficial y estado de integración — 2026-12-26

- Nombre vigente del producto: **S.O.S-PY**. No renombrar el producto, repositorio ni documentación de identidad hasta que el 100 % del alcance esté implementado y verificado con evidencia.
- Repositorio: `jorgefepa1996/S.O.S-PY-FINAL-2027`.
- Rama de trabajo: `integration/sospy-unified-import`; `main` permanece intacta.
- Último CI ciudadano consultado: run `51924042283`; `flutter analyze` y `flutter test` aprobados; build Android debug APK en ejecución. No declarar compilación completa hasta resultado terminal.
- La aplicación ciudadana continúa siendo el componente activo; no iniciar el componente policial antes de cerrar sus pendientes verificables.

## GPS condicionado a emergencia activa — 2026-12-26

- [x] El servicio de fondo ya no mantiene un stream GPS permanente: supervisa el ID local y abre el stream solo mientras hay una emergencia activa.
- [x] Al cerrar la emergencia o detener el servicio, cancela el stream y el supervisor.
- [x] Evita ticks de supervisión concurrentes y detiene nuevas aperturas si el servicio se apaga.
- [x] Se añadió estado y solicitud de `locationAlways` en Android; el usuario ve por separado el permiso de ubicación en segundo plano.
- [x] La pantalla de permisos aclara que Android puede mostrar su indicador de volumen.
- [ ] CI Flutter actual `51922392956` pendiente.


## Minimización de ubicación — 2026-12-26

- [x] Eliminada la consulta HTTP directa a Nominatim que enviaba latitud/longitud a un proveedor externo.
- [x] La app conserva geocodificación mediante el proveedor nativo del sistema operativo; la procedencia y condiciones de ese servicio deben quedar reflejadas en privacidad antes del piloto.
- [ ] CI Flutter `51922392956` pendiente para validar.


## Aislamiento de cuentas, notificaciones y datos de identidad — 2026-12-26

- [x] Outbox crítica separada por UID Firebase; el socket solo transmite y procesa ACK de la misma identidad autenticada.
- [x] Migración legacy controlada: solo mensajes cuyo UID se puede demostrar desde el payload original; mensajes huérfanos/no atribuibles permanecen aislados y no se envían.
- [x] Pruebas de aislamiento entre UIDs, ACK con UID incorrecto, preservación de outbox tras limpieza de sesión y migración legacy.
- [x] Logout bloqueado si existe emergencia o mensaje crítico sin ACK; revoca token FCM, desconecta socket, espera detención del servicio de fondo y luego limpia datos de perfil.
- [x] Listener de renovación FCM único, cancelable durante logout y reactivable tras login; Firestore usa merge para token nuevo.
- [x] Eliminada consulta de CI a `turuc.com.py`; la app no envía cédulas a un servicio privado no oficial. El registro permite ingreso manual hasta disponer de integración oficial autorizada.
- [x] Logs de autenticación ya no imprimen CI, DNI, correo ni UID.
- [ ] CI Flutter run `51921718105` pendiente para analizar y probar estos cambios.


## Seguridad de conexión y cierre de evidencia — 2026-12-26

- [x] Retirado el endpoint heredado Render como valor por defecto; el servidor principal solo se acepta si coincide con `SOSPY_API_BASE_URL` compilado en la app.
- [x] Añadida política de endpoint exacto: HTTPS, sin userinfo/query/fragment/path arbitrario; fallback únicamente si está autorizado por build o localhost/emulador en debug.
- [x] `ConnectivityService.connect` y `testConnection` bloquean hosts no autorizados antes de transmitir Firebase ID token.
- [x] Eliminado el campo manual de API key sin uso de la pantalla de configuración; el cliente usa Firebase ID token.
- [x] Pruebas unitarias de allowlist añadidas.
- [x] Cierre de emergencia ahora detiene evidencia solo tras ACK; cancelar el diálogo conserva la captura.
- [ ] No hay hostname oficial aprobado incluido en el build: el cliente permanece offline/outbox hasta configurar `SOSPY_API_BASE_URL` legítimo.
- [ ] CI Flutter del estado más reciente: run `51920830880` pendiente.
- [ ] Prueba física de volumen con pantalla bloqueada sigue pendiente; el servicio actualmente deja pasar las teclas para preservar el control normal de volumen, por lo que no se garantiza ausencia del overlay/sonido del sistema.
- [ ] iOS requiere Bundle Identifier aprobado y Firebase iOS oficial; no inventar estos datos.


## Avance funcional — contrato SOS, refuerzos y cierre (2026-12-26)

- [x] El móvil espera ACK correlacionado por `messageId + emergencyId` para SOS, refuerzos, resolución y cancelación.
- [x] Los refuerzos se validan contra el UID Firebase autenticado y una emergencia activa propiedad del mismo usuario.
- [x] El backend registra `citizen_reinforcement_requested` en la bitácora SQLite con ID idempotente y detalles minimizados; no almacena coordenadas crudas en el evento.
- [x] Los refuerzos generan notificación persistida y visible por el flujo de notificaciones existente del Dashboard.
- [x] Resolución/cancelación del móvil usan los eventos que el backend realmente procesa (`emergency_resolved` / `emergency_cancelled`), y el teléfono no limpia el estado local hasta recibir ACK.
- [x] El backend responde ACK solo tras persistir; reintentos de cierre ya finalizado se reconocen idempotentemente.
- [x] Rechazo de solicitud de finalización remota también se persiste con auditoría y ACK; el móvil espera confirmación y conserva la emergencia activa.
- [x] Pruebas agregadas para contrato minimizado/idempotente de refuerzo y rechazo, además de persistencia/idempotencia SQLite.
- [x] CI backend run `51920268183`: SUCCESS; npm lockfile sincronizado, npm ci, Firebase Admin 13.x, sintaxis JavaScript, persistencia SQLite y contrato de mensajes ciudadanos PASS.
- [ ] CI Flutter run `51920233739`: análisis/tests/build APK pendientes de resultado terminal; ejecución incluye Java 17.
- [ ] Prueba física Android con pantalla bloqueada/proceso terminado y prueba iOS siguen pendientes; no declarar la app ciudadana cerrada hasta validarlas.
- [ ] Completar inventario de otros flujos ciudadanos y resolver lo que falte antes de iniciar el componente policial.


# PLAN — S.O.S-PY-FINAL-2027

## Toolchain Android — corrección de compatibilidad (2026-12-26)

- El run `51918744616` confirmó que Flutter 3.50.4 exige Gradle 9.3.1 y AGP 9.1.1; el proyecto seguía con Gradle 8.14 / AGP 8.11.1 / Kotlin 2.2.20.
- Actualizados: Gradle Wrapper 9.3.1, AGP 9.1.1, Kotlin Gradle Plugin 2.4.20, Google Services 4.6.0 y flags de compatibilidad AGP 9. JDK 17 queda fijado en CI.
- [ ] Run `51919093262` debe confirmar analyze, tests y build APK debug.

## Estado operativo vigente — 2026-12-26

- **Componente activo:** aplicación ciudadana `mobile/panic_button_flutter-master/`, rama `integration/sospy-unified-import`. No iniciar app policial hasta cerrar este componente.
- **SOS:** ACK del backend verificado por `messageId + emergencyId`; outbox se conserva ante timeout/rechazo, la UI no afirma recepción sin ACK, y el ID confirmado queda persistido.
- **Atajo físico Android:** canal MethodChannel corregido; gatillo nativo se guarda en FlutterSharedPreferences y lo consume el isolate de fondo. iOS no ofrece atajo de volumen en esta implementación.
- **Validación:** run `51918588441` pasó `flutter analyze` y `flutter test` (19 pruebas). El APK no se pudo compilar porque el runner usó JDK 25.0.5.1, incompatible con el parser Kotlin; workflow fijado a JDK 17 y run `51918744616` está pendiente.
- **No verificado aún:** build APK con JDK 17, prueba física con pantalla bloqueada, entrega real contra backend desplegado, iOS y cierre integral de la app ciudadana.
- **Pendientes funcionales detectados:** el backend no maneja `mobile_reinforcements_request`; el cliente envía `emergency_finalization_confirmed` aunque el backend acepta `emergency_resolved` / `emergency_cancelled`. Resolver estos contratos antes de aceptar la app.
- **Regla:** cada función de este componente debe implementarse, validarse y documentarse antes de pasar a la siguiente; no declarar 100 % sin evidencia.


## Objetivo
Integrar las aplicaciones S.O.S.PY de forma segura y construir controles independientes en GitHub Actions para Dart, Flutter y Android.

## Orden maestro de ejecución vigente — 2026-12-23

Este orden gobierna el trabajo desde esta actualización. Las secciones históricas posteriores se conservan como registro de decisiones y resultados; si una nota histórica contradice este estado vigente, prevalece esta sección y el estado remoto verificado.

1. **Desarrollar y completar componentes:** auditar cada fuente y completar lo que falte sin inventar APIs, credenciales, identificadores ni integraciones. Componentes: app ciudadana, app policial, backend y dashboard.
2. **Importar al repositorio:** incorporar los componentes auditados con su estructura, dependencias, licencias, documentación y exclusión de secretos. Registrar inventarios y commits.
3. **Integrar:** conectar contratos y flujos entre app ciudadana, app policial, dashboard y backend (REST/Socket.IO/Firebase), con autenticación, autorización, límites y auditoría. No declarar una conexión operativa hasta demostrarla.
4. **Validar cada componente y la integración:** ejecutar instalación reproducible de dependencias, análisis estático, pruebas unitarias/integración, compilaciones y verificaciones de seguridad; corregir fallos antes de avanzar.
5. **Desplegar y probar el conjunto:** desplegar backend y dashboard en infraestructura propia autorizada, generar APKs instalables y realizar pruebas controladas con datos ficticios. Probar alertas, recepción, órdenes permitidas, cancelación, desconexiones, persistencia y auditoría.

### Estado real de los componentes (verificado en GitHub y registros del proyecto)
- **Ciudadana:** importada en `mobile/panic_button_flutter-master/`. Firebase Android configurado con archivos oficiales recibidos; análisis Dart y pruebas automatizadas aprobados en el workflow `51214043826` (0 warnings, 301 infos; pruebas aprobadas). Aún no se ha ejecutado `flutter build apk` ni se ha validado instalación física.
- **Policial:** scaffold endurecido preparado en paquete aparte, pero no importado a `main`; faltan plataformas nativas completas, lockfile y validación remota de sus pruebas. No se dispone de hostname propio definitivo ni Firebase policial configurado; la app debe permanecer bloqueada hasta tener configuración real y segura.
- **Backend/dashboard:** fuente auditada dentro del ZIP integrado, pero no importada a `main`; dependencias/tests no validados porque el intento local de `npm ci` falló por DNS `EAI_AGAIN`. No existe URL desplegada.
- **Infraestructura:** S.O.S-PY utilizará servidor propio. Lightsail São Paulo fue seleccionado provisionalmente, pero no se creó instancia ni dominio, y no hay autorización de gasto registrada.
- **Prueba integral:** todavía no realizada. Ningún APK de este proyecto se declara disponible/instalable y no se declara el sistema apto para emergencias reales.

### Reglas de avance y aceptación
- Trabajar una tarea atómica por iteración y actualizar este plan con evidencia verificable.
- No desplegar ni conectar componentes que aún no superaron sus validaciones mínimas.
- No usar datos personales/reales ni credenciales operativas en pruebas; no activar sensores silenciosamente ni eludir permisos del sistema.
- No solicitar ni asumir acceso al servidor policial: el backend es infraestructura propia de S.O.S-PY.
- No crear infraestructura de pago ni adquirir dominio sin autorización explícita del propietario.
- Al cerrar cada bloque, registrar archivos/commits, workflows, pruebas, fallos y la siguiente tarea.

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

## Endurecimiento fail-closed del servidor policial — 2026-12-23
- [x] Revisado el código del scaffold policial y localizado el flujo que permitía introducir cualquier host HTTPS y enviar el Firebase ID token.
- [x] Preparado paquete endurecido: eliminada la entrada manual de servidor; acceso bloqueado si faltan los defines de build.
- [x] Añadida validación exacta de host mediante `POLICE_API_BASE_URL` y `POLICE_API_ALLOWED_HOSTS`: solo HTTPS, origen raíz, sin userinfo, puerto alternativo, ruta, query ni fragmento.
- [x] La validación se aplica antes de Firebase Authentication, y se repite al iniciar seguimiento de fondo y dentro de su isolate.
- [x] Añadidas pruebas unitarias para host autorizado y entradas maliciosas/no permitidas; workflow actualizado para ejecutar `flutter pub get` y `flutter test`.
- [x] Verificador estático del paquete: PASS; sintaxis Bash: PASS; comprobación ZIP: PASS.
- [ ] No se ejecutó Flutter/Dart localmente porque el entorno no dispone de esos SDK; las pruebas Dart quedan pendientes del workflow remoto.
- [ ] Host HTTPS institucional oficial todavía no proporcionado; no se configuró ningún dominio ficticio. Sin ese dato la app permanece bloqueada y no se puede probar con cuentas reales.
- [ ] El paquete endurecido todavía no está importado en `main`; no se ejecutó bootstrap ni se generaron plataformas nativas o identificadores institucionales.

## Infraestructura propia S.O.S-PY — decisión inicial (2026-12-22)
- [x] El propietario confirmó que S.O.S-PY utilizará servidor propio, independiente de infraestructura policial.
- [x] Se localizó el backend fuente en el archivo integrado de continuidad: `dashboard/emergency-dashboard-master/`; aún no está importado en la rama `main` del repositorio.
- [x] Auditoría preliminar: backend Node.js (Express + Socket.IO), SQLite (`sqlite3`), Firebase Admin; `package.json` exige Node >=18.17.
- [x] La base SQLite se crea actualmente en `__dirname/emergencies.db`; el path no está externalizado por variable de entorno. Los directorios de evidencias y backups sí usan variables de entorno, con defaults locales.
- [x] El `render.yaml` heredado configura plan gratuito. No es aceptable para persistencia: Render indica que los sistemas de archivos son efímeros por defecto y que los discos persistentes solo se adjuntan a servicios pagos. Además, Render no ofrece región de ejecución en Sudamérica.
- [x] Railway no ofrece región de ejecución en Sudamérica; Fly.io anuncia consolidación de regiones y la región GRU se migra a SJC en 2027, por lo que no se selecciona para esta primera etapa.
- [x] Proveedor seleccionado para la primera etapa de servidor propio: **Amazon Lightsail**, instancia Linux en São Paulo (`sa-east-1`). Motivos: región sudamericana disponible, VPS con disco SSD persistente, IP estática y DNS integrados; plan de 2 GB publicado a USD 12/mes como referencia de cómputo.
- [x] El despliegue será una instancia única para desarrollo/piloto controlado, no una declaración de alta disponibilidad ni aptitud para emergencias reales. Se requieren copias externas probadas, endurecimiento del sistema y revisión de seguridad antes de producción.
- [ ] El propietario debe crear/autorizar la cuenta AWS y aprobar cualquier gasto. No se creó ninguna instancia ni se generó gasto.
- [ ] Falta decidir/adquirir un dominio propio y configurar DNS/TLS; no inventar un hostname. El subdominio HTTPS final se fijará después de controlar el dominio.
- [ ] Adaptar la ruta SQLite a un volumen/directorio persistente explícito y revisar las rutas de evidencias/backups antes de desplegar.
- [ ] Importar el backend y sus módulos completos desde el ZIP auditado a GitHub, con inventario y CI de Node.js.
- [ ] Revisar y probar restauración de backups, permisos de archivos, límites de subida, secretos, autenticación y health checks antes de exponerlo públicamente.

## Auditoría backend/dashboard completada — 2026-12-23

- [x] Inventariado el subárbol fuente `dashboard/emergency-dashboard-master/` del ZIP integrado: 198 archivos, 9.829.993 bytes; no existe un backend separado en ese ZIP: Express/Socket.IO y React están en la misma aplicación.
- [x] Documentada la estructura funcional, módulos, rutas, namespaces, componentes UI, documentación, pruebas y configuración en `docs/BACKEND_DASHBOARD_AUDIT.md`.
- [x] Validación estática: `node --check` en 92 archivos JavaScript, 0 errores; 17 pruebas Node de políticas/servicios PASS; 11 scripts Python SQLite PASS ejecutados individualmente.
- [x] La prueba `evidence_upload_policy.test.js` pasa al ejecutar desde el árbol ZIP completo, porque requiere el directorio hermano de la app ciudadana como fixture.
- [ ] No se instalaron dependencias ni se ejecutaron `npm ci`, `npm test`, build React, Playwright ni arranque completo Express/SQLite/Firebase.
- [ ] Hallazgo bloqueante: `package.json` declara `firebase-admin ^13.0.2`, pero `package-lock.json` fija `^11.11.1` y resuelve 11.11.1.
- [ ] Hallazgo de persistencia: `database.js` fija SQLite en `__dirname/emergencies.db`; externalizar ruta configurable y validada antes de despliegue.
- [ ] La plantilla de entorno omite variables obligatorias de sesión/admin/Firebase; completar documentación sin secretos.
- [ ] E2E Playwright desactualizado: credenciales fijas `admin/admin123` y socket móvil sin Firebase ID token.
- [ ] `npm test` no orquesta los 17 tests Node y 11 scripts Python; definir suite CI completa. No desplegar el `render.yaml` heredado (plan Free sin disco persistente).
- [ ] La compatibilidad real de contratos REST/Socket.IO con ambas apps móviles y la recuperación coordinada de SQLite/evidencias siguen sin probar.
- Decisión: no importar ni desplegar todavía. La siguiente tarea atómica será alinear manifiesto/lockfile y conseguir instalación reproducible con npm en runner. Mantener intacta la lógica funcional en esa tarea.

## Próxima tarea atómica

**Alinear `package.json` y `package-lock.json` del backend/dashboard y validar instalación reproducible con `npm ci` en un runner con acceso a npm.** Resolver el desfase de Firebase Admin sin actualizar dependencias arbitrariamente; luego ejecutar la suite de validación definida. No desplegar ni importar todavía el árbol de aplicación hasta resolver este bloqueo.


## Revisión de importación del backend — 2026-12-23
- [x] Releído el estado remoto de `main`: no existe aún directorio `backend/` ni dashboard/backend importado; el repositorio conserva la app ciudadana y documentación.
- [x] Inspeccionados los dos ZIP fuente materializados. El ZIP integrado contiene `dashboard/emergency-dashboard-master/` (198 archivos extraídos, aprox. 9.83 MB); incluye backend Node/Express/Socket.IO, SQLite, Firebase Admin, dashboard React, pruebas y documentación.
- [x] Comparados `server.js` y `database.js` entre el ZIP integrado y `SOSPY_BACKEND_PATCH_2026-12-21.zip`: `server.js` es idéntico; el `database.js` del parche elimina la cola `evidenceLimitTransactionQueue` que serializa transacciones de límites de evidencias en una conexión SQLite compartida. Decisión: conservar como fuente base el `database.js` integrado; no aplicar el parche sin una prueba de regresión específica.
- [x] Revisados `package.json`, `package-lock.json`, `.gitignore`, `render.yaml` y ejemplo de entorno. Node requerido >=18.17; los scripts actuales incluyen pruebas Node seleccionadas y frontend React.
- [ ] Importación detenida antes de escribir código: `npm ci --no-audit --no-fund` no pudo descargar metadatos de `registry.npmjs.org` por error de red/DNS `EAI_AGAIN`; no se instalaron dependencias ni se ejecutaron las pruebas.
- [ ] No se modificó ni desplegó el backend; no se añadió el manifiesto heredado `render.yaml` porque usa plan gratuito y no resuelve persistencia.
- [ ] Próxima tarea: reintentar validación de dependencias y pruebas en un runner de GitHub Actions con acceso a npm; después importar el backend desde el ZIP integrado conservando la serialización SQLite y sin copiar secretos/datos operativos.


## Dependencias backend — CI de instalación reproducible (2026-12-23)

- [x] Importado `dashboard/emergency-dashboard-master/package.json` desde el ZIP auditado, conservando `firebase-admin ^13.0.2` y las dependencias/scripts fuente.
- [x] Añadido `.github/workflows/backend-dependencies.yml`: Node.js 22, generación de lockfile desde el manifiesto, `npm ci`, comprobación de `firebase-admin` 13.x y publicación automática del lockfile solo después de una instalación correcta.
- [x] Primer disparo de CI detectó un defecto del workflow: `actions/setup-node` intentaba configurar caché npm con un `package-lock.json` todavía inexistente. Se eliminó esa caché inicial; la generación del lockfile debe ocurrir antes de cualquier configuración que dependa de él.
- [ ] Pendiente de validación: el primer run `51262612603` falló en setup-node antes de generar el lockfile; `npm ci` no llegó a ejecutarse. Tras corregir el workflow se publicaron commits `a424d9b` y `3bb70f4`, pero todavía no aparece un nuevo run asociado en Actions.
- [ ] No existe aún `package-lock.json` en el repositorio: no afirmar que las versiones están alineadas hasta que el runner genere el archivo, `npm ci` termine correctamente y el commit del lockfile sea visible.
- [ ] Esta tarea no ejecuta build React, tests Node, Playwright, integración móvil ni despliegue.
- Próximo paso: conseguir un run del workflow corregido; corregir cualquier fallo de instalación antes de cerrar la tarea.


## Dependencias backend — cierre CI (2026-12-23)
- [x] Lockfile generado desde el manifiesto y publicado por GitHub Actions.
- [x] Run `51263591920`: `npm ci` success; `npm ls firebase-admin` y verificación de versión success; `firebase-admin@13.10.0`.
- [x] Lockfile remoto verificado: raíz `firebase-admin ^13.0.2`, paquete resuelto `13.10.0`, lockfileVersion 3. Commit `38dcad40cc03ee945b9e7dec5d735905000b90df`.

## Persistencia SQLite — parche preparado (2026-12-23)
- [x] Inspeccionado el `database.js` original del ZIP integrado y confirmada la ruta fija `__dirname/emergencies.db`.
- [x] Preparado parche con `SOSPY_DATABASE_PATH` absoluto, creación/validación de directorio dedicado, permisos `0700` para directorio y `0600` para DB, manteniendo migraciones y backups existentes.
- [x] Añadida prueba de persistencia real con cierre/reapertura de `EmergencyDatabase` y comprobación de backup previo a migraciones.
- [x] Sintaxis Node y pruebas locales del helper: PASS.
- [ ] Integrar los archivos fuente del parche en `main` y ejecutar `node tests/database_path.test.js` en GitHub Actions. El backend fuente todavía no está importado en el repositorio; el ZIP completo preparado está disponible para importación.
- No desplegar todavía.


## Intento de integración SQLite — 2026-12-23
- [x] Recuperados desde Library el parche `SOSPY_SQLITE_PERSISTENCE_PATCH.zip` y el ZIP fuente integrado; verificada la integridad del ZIP y comparado el `database.js` parcheado con la fuente integrada. El cambio funcional se limita a resolver la ruta configurable y preparar/permisar el directorio/archivo SQLite; conserva el resto de la clase.
- [x] Confirmado que `main` ya contiene `package.json`, `package-lock.json` y el workflow de dependencias, pero no contiene `database.js` ni `police_workflow.js`.
- [ ] No se publicaron todavía los archivos de ejecución del parche. La interfaz GitHub disponible en esta sesión no admite subir directamente el ZIP ni transferir sus archivos binarios locales; para crear el `database.js` completo se requiere el contenido UTF-8 del archivo, no un archivo parcial ni una implementación reconstruida.
- [ ] No se disparó un workflow SQLite: hacerlo antes de incorporar `database.js` y sus dependencias daría una validación falsa o fallida por archivos ausentes.
- **Estado:** tarea ABIERTA. No afirmar persistencia configurable integrada ni prueba real aprobada. No desplegar.


## Recepción del parche SQLite y validación previa — 2026-12-23
- [x] Recibido nuevamente el archivo `SOSPY_SQLITE_PERSISTENCE_PATCH.zip` como adjunto accesible en el entorno; integridad ZIP PASS (7 archivos), SHA-256 `fa019be619838a49fbcbf7662beb82c137634d7778c1a3fa3db894eea642adc3`.
- [x] `node --check` PASS para `database.js`, `database_path.js`, `police_workflow.js` y `tests/database_path.test.js`; comprobaciones del helper de rutas PASS.
- [ ] Los archivos aún no están incorporados en `main`. La conexión GitHub disponible no expone una operación de carga desde una ruta local; el contenido binario del ZIP está disponible en el runtime, pero no hay un puente directo de transferencia desde ese archivo al API GitHub en esta sesión.
- [ ] Por tanto no se ejecutó `npm ci` ni la prueba integrada de cierre/reapertura de `EmergencyDatabase` en Actions. No marcar esta tarea como terminada ni desplegar.


## Reanudación y auditoría de transferencia SQLite — 2026-12-24
- [x] Confirmado el repositorio y la rama: `jorgefepa1996/S.O.S-PY-FINAL-2027`, `main`; HEAD observado antes de esta actualización: `bc3904d5e3bec4898239fd0076878a8a762fe45e`.
- [x] Confirmado acceso de escritura del perfil propietario y recuperado el ZIP del parche desde Library.
- [x] Integridad del ZIP verificada: 7 archivos, 21.595 bytes, SHA-256 `fa019be619838a49fbcbf7662beb82c137634d7778c1a3fa3db894eea642adc3`; `unzip -t` PASS.
- [x] `node --check` PASS para `database.js`, `database_path.js`, `police_workflow.js` y `tests/database_path.test.js`.
- [x] Confirmado que `database.js` todavía no existe en `main`; el workflow actual de dependencias sí existe y contiene la generación/validación del lockfile.
- [x] Decisión de integración: conservar el workflow actual y fusionar sus pasos de sintaxis/prueba SQLite; no reemplazarlo por la variante simplificada del ZIP, que eliminaría la generación/validación vigente del lockfile.
- [ ] Integración de los 7 archivos y prueba real de cierre/reapertura siguen pendientes. El conector GitHub disponible acepta contenido textual/base64 para crear blobs, pero no ofrece una operación que tome directamente el archivo ZIP materializado en el entorno; no se ha transferido ni reconstruido parcialmente `database.js`.
- [ ] Bloqueo operativo: falta un canal de transferencia binaria directa desde el ZIP de Library al GitHub API. No publicar un archivo truncado ni declarar integración/CI aprobados. No desplegar.
- **Próximo paso:** transferir el ZIP íntegro o sus blobs completos mediante un canal compatible; después integrar en `main`, fusionar el workflow existente, ejecutar `npm ci`, `node --check` y `node tests/database_path.test.js` en GitHub Actions, y corregir cualquier fallo antes de cerrar.


## Reanudación SQLite — 2026-12-24 (auditoría posterior a recuperar el ZIP)
- [x] ZIP recuperado desde el adjunto: 7 archivos, 81.281 bytes descomprimidos; SHA-256 del ZIP `fa019be619838a49fbcbf7662beb82c137634d7778c1a3fa3db894eea642adc3`; `unzip -t` PASS.
- [x] `node --check` PASS en los cuatro archivos JavaScript del parche.
- [x] Pruebas aisladas de `database_path.js`: ruta por defecto, ruta absoluta, rechazo de ruta relativa/raíz, creación de directorio y permisos 0700: PASS.
- [ ] Prueba de integración `tests/database_path.test.js`: no ejecutable en este contenedor porque no está instalada la dependencia `sqlite3` (`MODULE_NOT_FOUND`). Debe ejecutarse en GitHub Actions tras `npm ci`.
- [x] Confirmado que `main` sigue en `bc3904d5e3bec4898239fd0076878a8a762fe45e` antes de los cambios de documentación; workflow existente conserva generación de lockfile, `npm ci` y verificación de Firebase Admin 13.x.
- [ ] Integración de los 7 archivos no realizada. Aunque el ZIP está disponible en el entorno de contenedor, las herramientas GitHub expuestas no admiten una ruta local/archivo como fuente: `create_blob` requiere el contenido completo como string y no puede leer el sistema de archivos del contenedor. No reconstruir ni truncar el `database.js` de 70.462 bytes.
- **Bloqueo operativo vigente:** falta un puente de transferencia de archivo desde el adjunto montado a GitHub (por ejemplo, una acción de carga de archivo binario o una sesión de repositorio con acceso al archivo). No declarar integración ni prueba real aprobadas. No desplegar.
- **Próximo paso:** transferir los archivos originales completos; incorporar los paths del parche al workflow existente sin eliminar la generación/publicación del lockfile; ejecutar `npm ci`, `node --check` y `node tests/database_path.test.js` en Actions; corregir fallos antes de cerrar.

## Reanudación de transferencia SQLite — 2026-12-24
- [x] Recuperado el ZIP original de persistencia desde Library; tamaño 21.595 bytes y SHA-256 `fa019be619838a49fbcbf7662beb82c137634d7778c1a3fa3db894eea642adc3`.
- [x] Verificados los 7 archivos del paquete y la integridad del ZIP. El archivo principal `database.js` tiene 70.462 bytes.
- [x] Inspeccionada la prueba `tests/database_path.test.js`: valida ruta absoluta, directorio privado, inserción, cierre, reapertura y lectura del mismo registro, permisos 0600 y backup previo a migración.
- [ ] Publicar los 7 archivos íntegros en rama de integración. Bloqueo: la API GitHub conectada no acepta una ruta local; su creación de blob exige el contenido completo como string/Base64. No reconstruir ni truncar el archivo grande.
- [ ] Integrar los pasos de validación en el workflow existente sin perder generación de lockfile, `npm ci` ni comprobación Firebase Admin 13.x. No sustituirlo por la variante simplificada del ZIP.
- [ ] Ejecutar sintaxis y prueba real Node/SQLite tras la transferencia. No desplegar.


## Integración SQLite — corrección de plantilla de entorno (2026-12-24)
- [x] Publicado directamente por el asistente en `integration/sqlite-persistence` el archivo `dashboard/emergency-dashboard-master/server/ENVIRONMENT.example` (625 bytes), recuperado byte a byte del ZIP original; commit `d7f94ee8d829179c4f688cbd0176c5ffcca80436`, blob `ad3cb5bb0bc80bd0c25aba6c9618d585872dad3c`.
- [x] Verificado el contenido remoto mediante lectura de GitHub: incluye `SOSPY_DATABASE_PATH` y las rutas de evidencias/backups; no contiene secretos reales.
- [ ] Pendiente fusionar el workflow de validación sin eliminar generación/publicación del lockfile, `npm ci` ni comprobación Firebase Admin 13.x.
- [ ] Pendiente ejecutar `npm ci`, `node --check` y `node tests/database_path.test.js` en entorno con dependencias; aún no se declara prueba SQLite real aprobada.
- Próxima tarea atómica: revisar y fusionar el workflow de la rama con el workflow existente, preservando sus pasos de lockfile y agregando validaciones de sintaxis y persistencia.


## CI SQLite configurado en rama de integración — 2026-12-24
- [x] Actualizado `.github/workflows/backend-dependencies.yml` en `integration/sqlite-persistence`, commit `1bfa6f17bbe0c549480a90cef77845e726c4faba`.
- [x] Conservados Node 22, generación del lockfile, `npm ci`, comprobación de Firebase Admin 13.x y publicación automática del lockfile cuando cambie.
- [x] Añadidos filtros de cambios para los archivos SQLite y pasos `node --check` de los cuatro archivos JavaScript, más prueba `node tests/database_path.test.js` que verifica persistencia tras cerrar/reabrir.
- [ ] Aún no se ejecutó Actions: se evita consumir créditos hasta terminar revisión del árbol completo y la configuración.
- [ ] Próxima tarea: auditoría final de los archivos de integración y duplicado `02_database.js`; confirmar que el `database.js` principal y las dependencias auxiliares corresponden al ZIP antes de disparar validación.


## Auditoría de integridad SQLite — 2026-12-24
- [x] Comparados los seis archivos no-workflow del ZIP con GitHub mediante SHA de blob: README (`01_README_SQLITE_PERSISTENCE.md`), `database.js`, `database_path.js`, `police_workflow.js`, `server/ENVIRONMENT.example` y `tests/database_path.test.js`; todos coinciden exactamente.
- [x] Confirmado que el README se publicó con prefijo `01_` (ruta correcta: `01_README_SQLITE_PERSISTENCE.md`).
- [x] Confirmado que `02_database.js` y `database.js` tenían el mismo blob SHA `bdf48affb102b2dd8f16378b49eed04b94b736a9` y tamaño 70.462 bytes; eliminado únicamente el duplicado `02_database.js` en esta rama. Se conserva `database.js` como archivo canónico.
- [x] Árbol del paquete revisado: se conserva `package.json`, `package-lock.json`, los módulos auxiliares, plantilla y test en sus rutas.
- [ ] Workflow fusionado deliberadamente no es idéntico al workflow del ZIP: preserva las tareas preexistentes de lockfile/npm/Firebase y agrega validaciones.
- [ ] Próxima tarea: ejecutar validaciones de la rama integrada; aún no se han consumido créditos de Actions.


## Validación automatizada SQLite — 2026-12-24
- [x] Corregida la inicialización del esquema institucional en `database.js`: creación de `auth_users`, `auth_audit_logs` e índices ahora se ejecuta secuencialmente, con propagación de errores antes de resolver la inicialización.
- [x] GitHub Actions PASS en la rama `integration/sqlite-persistence`, ejecución #5, run ID `51650054016`, commit `7504da5ea563553a425c54c85f00eb6560c1b106`.
- [x] `npm ci`: PASS (1667 paquetes instalados).
- [x] Firebase Admin: `13.10.0`, comprobación 13.x PASS.
- [x] `node --check`: PASS en `database.js`, `database_path.js`, `police_workflow.js` y `tests/database_path.test.js`.
- [x] `node tests/database_path.test.js`: PASS; la prueba confirmó persistencia del registro después de cerrar y reabrir la base SQLite real.
- [x] Lockfile alineado; no fue necesario crear otro commit.
- La ejecución anterior #4 detectó `SQLITE_ERROR: no such table: main.auth_users`; se corrigió la inicialización secuencial y el nuevo run completo aprobó.
- Próxima tarea: revisión de cambios de la rama y decisión de integración; no se desplegó ni se modificó `main`.


## Revisión de integración SQLite contra main — 2026-12-24
- [x] Comparación GitHub `main...integration/sqlite-persistence`: 24 commits exclusivos de la rama; `main` tiene 2 commits adicionales; estado divergido, merge-base `1b9b17c47faea96bfe4a06dc06ffef9d5a592767`.
- [x] Comparados árboles completos (300 entradas en main, 305 en la rama): no hay rutas de archivo existentes con blobs distintos fuera de los cambios esperados. Main conserva un archivo adicional `ENVIRONMENT.example` en raíz; no se elimina ni se sobrescribe al integrar. La rama aporta los módulos SQLite, test y README.
- [x] `package.json` y `package-lock.json` son idénticos entre main y la rama (mismos SHA); `sqlite3 ^5.1.7` ya está declarado en main.
- [x] Revisados workflow, test real de `EmergencyDatabase`, módulo de rutas, dependencia de workflow policial, plantilla y README. README actualizado para reflejar el run exitoso.
- [ ] Integración no ejecutada. Preparar PR en borrador y comprobar que GitHub lo considera mergeable; mantenerlo sin fusionar hasta aprobación final.


## Estado de PR controlado — 2026-12-24
- [x] Creado PR #1 en borrador hacia `main`: https://github.com/jorgefepa1996/S.O.S-PY-FINAL-2027/pull/1.
- [x] Revisados 10 archivos del diff (1818 adiciones, 2 eliminaciones) y metadatos del PR.
- [ ] GitHub informa `mergeable=false`, `mergeable_state=dirty`. No fusionar. Próximo paso: aislar el conflicto que impide mergeabilidad y resolverlo únicamente en rama de integración; volver a comparar y ejecutar validaciones.


## Auditoría final PR SQLite #1 — 2026-12-24
- [x] Revisado el alcance del PR y la resolución de merge: `mergeable_state=clean`.
- [x] Restaurar el historial íntegro de los tres documentos desde el commit previo a la auditoría; verificar encabezados, contenido histórico y ausencia de eliminaciones en el diff.
- [x] Completar revisión estática del código SQLite, helper de rutas, prueba y workflow; registrar los hallazgos de seguridad pendientes.
- [ ] Corregir los bloqueos técnicos (transacciones compartidas y validación de rutas/ancestros) y ampliar pruebas antes de solicitar autorización de merge.
- [ ] Mantener PR en borrador; no fusionar ni desplegar.


## Hallazgos de auditoría y condición de aprobación — 2026-12-24
- [x] Recuperado el contenido histórico completo de PLAN.md, TODO.md y BLOQUEOS.md; la comparación con main no muestra eliminaciones en esos documentos.
- [x] Confirmado que CI run #5 aprobó npm ci, sintaxis y persistencia básica; no equivale a auditoría de seguridad ni ejecutó npm audit.
- [ ] Resolver la concurrencia de transacciones sobre la conexión SQLite compartida.
- [ ] Endurecer validación de todos los componentes de ruta frente a symlinks y agregar pruebas.
- [ ] Completar pruebas de cierre público, concurrencia, errores de backup/migración y política de integridad.
- [ ] Revisar necesidad de contents:write en workflow y auditoría de dependencias.
- Decisión: no solicitar autorización de merge todavía; PR queda en borrador.


## Cola transaccional SQLite compartida — 2026-12-24
- [x] Reemplazada la cola exclusiva de evidencias por `transactionQueue`, única por instancia/conexión `EmergencyDatabase`.
- [x] `assignPoliceUnit`, `transitionPoliceAssignment` y `createEmergencyEvidenceRecordWithinLimits` pasan por `_runSerializedTransaction`; las tres transacciones `BEGIN IMMEDIATE` quedan serializadas en FIFO.
- [x] La cola continúa después de una operación rechazada y conserva el error para el llamador.
- [x] Añadida prueba concurrente de tres operaciones representativas y recuperación tras rollback fallido simulado.
- [ ] Ejecutar validación de sintaxis y prueba SQLite real tras completar la revisión del cambio; CI completo se repetirá después de resolver validación de rutas, según el orden acordado.
- [ ] Próxima tarea: revisar la implementación y cobertura de esta cola; después abordar validación de cada componente ancestral de la ruta SQLite.
- No se modificó `main`, no se fusionó ni desplegó. PR #1 permanece en borrador.


## Validación de ancestros de ruta SQLite — 2026-12-24
- [x] Sustituida la creación recursiva ciega por recorrido componente a componente desde la raíz del sistema de archivos.
- [x] Cada componente existente se inspecciona con `lstat`; se rechazan symlinks, junctions detectables y componentes que no sean directorios.
- [x] Los directorios faltantes se crean uno por uno y se vuelven a inspeccionar tras creación; se mantiene modo 0700 en el directorio de datos final.
- [x] El archivo SQLite final se valida como archivo regular y se rechazan enlaces simbólicos.
- [x] Añadidas pruebas para symlink ancestral (con dos niveles descendientes) y symlink del archivo final.
- [ ] Ejecutar la prueba SQLite integrada y CI en GitHub Actions; no marcar PASS hasta obtener resultados.
- Limitación documentada: lstat y la apertura posterior de SQLite no son una operación atómica; existe una ventana TOCTOU ante cambios concurrentes maliciosos. Node.js no ofrece aquí un recorrido seguro basado en `openat`/descriptor relativo portable. La validación reduce el riesgo, no promete eliminar esa carrera.
- [ ] Después de CI: revisar cierre público, política FK, workflow permissions y auditoría de dependencias.


## Resultado CI rutas y concurrencia — 2026-12-24
- [x] GitHub Actions run #9: SUCCESS — https://github.com/jorgefepa1996/S.O.S-PY-FINAL-2027/actions/runs/51657376426.
- [x] `npm ci` y verificación Firebase Admin 13.x: PASS.
- [x] `node --check` para `database.js`, `database_path.js`, `police_workflow.js` y `tests/database_path.test.js`: PASS.
- [x] `node tests/database_path.test.js`: PASS, incluye transacciones concurrentes/recuperación y rechazo de symlink ancestral/archivo final.
- [x] Generación/consistencia de lockfile: paso completado sin fallo.
- [ ] Permanecen pendientes: `EmergencyDatabase.close()` público, política de FK, revisión de `contents: write`, `npm audit` y limitación TOCTOU documentada.
- PR sigue en borrador; no fusionar ni desplegar.


## Ciclo de cierre SQLite — 2026-12-24
- [x] EmergencyDatabase.close() devuelve una promesa y espera la resolución de schemaReady y de la cola transaccional antes de cerrar el handle.
- [x] El cierre bloquea nuevas transacciones serializadas mientras está en curso; llamadas simultáneas comparten la misma promesa y el cierre exitoso es idempotente.
- [x] Los errores de sqlite3.Database.close se propagan al llamador; si falla el cierre, se libera el estado de cierre para permitir reintento.
- [x] Ampliada la prueba pública: espera de transacción pendiente, rechazo de nuevas transacciones durante el cierre, cierre repetido, propagación de error simulado y reintento.
- [ ] Ejecutar CI con la prueba integrada antes de declarar PASS.
- Próxima tarea tras validar: definir y probar la política de aceptación de violaciones de claves foráneas. No modificar main, no fusionar ni desplegar.


## Validación del cierre público — GitHub Actions run #11 — 2026-12-24
- [x] SUCCESS: https://github.com/jorgefepa1996/S.O.S-PY-FINAL-2027/actions/runs/51657785490 (commit de código/test f5feea0bb86f5387ed3a2dbcd3cb776879d41267).
- [x] npm ci, verificación Firebase Admin 13.x y sintaxis JavaScript: PASS.
- [x] node tests/database_path.test.js: PASS; incluye espera de transacción pendiente, rechazo de nueva transacción durante cierre, cierre idempotente, propagación de error simulado y reintento.
- [ ] Siguiente tarea: política de integridad de claves foráneas y pruebas correspondientes. Después revisar permisos del workflow y npm audit.


## Corrección de aserción y validación definitiva close() — 2026-12-24
- Run #11 aprobó la versión de código pero precedió a la incorporación efectiva de la cobertura pública de close(); no usarlo como evidencia de esas pruebas.
- Run #13 detectó que el test esperaba una excepción síncrona cuando el método devuelve una promesa rechazada. Se corrigió la prueba con await assert.rejects.
- [x] Run #14 SUCCESS: https://github.com/jorgefepa1996/S.O.S-PY-FINAL-2027/actions/runs/51658112929 (head 76239022142d423c55c68f5f572ba0511632e5db).
- [x] Sintaxis, npm ci, Firebase Admin 13.x y test SQLite completo PASS; ahora sí cubre espera de transacción pendiente, cierre concurrente compartiendo promesa, rechazo de nuevas transacciones, idempotencia, propagación de error simulado y reintento.
- Próxima tarea: política y pruebas de integridad FK; luego permisos del workflow y npm audit.


## Integridad de claves foráneas — 2026-12-24
- [x] verifyIntegrity() mantiene quick_check como bloqueo ante corrupción física.
- [x] Política definida: cualquier fila devuelta por PRAGMA foreign_key_check bloquea el arranque normal al rechazar la cadena de migraciones/schemaReady. No se aplica reparación ni borrado automático.
- [x] El diagnóstico conserva el total, la lista de violaciones y una muestra de tabla/rowid/tabla padre; integrityCheckOk solo pasa a true si ambas verificaciones están limpias.
- [x] Test de base limpia (0 violaciones) y test de base heredada con FK huérfana; verifica rechazo de schemaReady, contador y estado de integridad falso.
- [x] GitHub Actions run #18 SUCCESS: https://github.com/jorgefepa1996/S.O.S-PY-FINAL-2027/actions/runs/51662049094 (head 8240356adadd9a978ec6b3c52a440903106a4b99). npm ci, Firebase Admin 13.x, sintaxis y test SQLite PASS.
- [ ] Próxima tarea: revisar y reducir permisos del workflow; luego ejecutar npm audit y evaluar hallazgos.


## Puertas de readiness y validación final FK — 2026-12-24
- [x] Ajustado el ciclo de inicio: authReady y schemaReady solo se resuelven después de que las migraciones y verifyIntegrity() finalicen correctamente.
- [x] Si quick_check o foreign_key_check falla, ambas promesas de readiness se rechazan; ningún consumidor que espere cualquiera de las dos recibe señal de listo.
- [x] Test actualizado: DB limpia resuelve ambas readiness; DB heredada con FK huérfana rechaza ambas, conserva contador y deja integrityCheckOk=false.
- [x] CI final run #20 SUCCESS: https://github.com/jorgefepa1996/S.O.S-PY-FINAL-2027/actions/runs/51662226856 (head 6f9bc6f928f7904b4ffc0913ab35bcc8cc44971e). npm ci, Firebase Admin 13.x, sintaxis y test SQLite PASS.
- [ ] Siguiente: reducir permisos del workflow; después ejecutar npm audit.


## Permisos mínimos backend CI — 2026-12-24
- [x] Revisado .github/workflows/backend-dependencies.yml: el único uso de escritura era el paso que regeneraba, commiteaba y empujaba package-lock.json.
- [x] Eliminado el commit/push automático y la regeneración de lockfile en CI. npm ci valida el lockfile existente y falla si no satisface package.json; no se silencian desajustes ni se muta el repositorio.
- [x] Permisos reducidos a contents: read a nivel del job; no hay permissions: write ni token de escritura.
- [ ] CI run #21, disparado por el cambio del workflow, está en cola; validar instalación, sintaxis y pruebas SQLite antes de marcar PASS.
- Próxima tarea después del CI: ejecutar npm audit y evaluar cada hallazgo sin actualizar dependencias a ciegas.


## Auditoría de dependencias npm — 2026-12-24
- [x] Workflow read-only validado: CI run #21 SUCCESS; el log confirma GITHUB_TOKEN Contents: read y Metadata: read, sin permisos de escritura. npm ci, Firebase Admin, sintaxis y SQLite PASS.
- [x] Añadida auditoría completa y de dependencias no-dev al workflow; run #23 SUCCESS como ejecución de CI, con hallazgos audit registrados en el paso tolerante a errores.
- [!] npm audit: 51 vulnerabilidades (2 críticas, 24 altas, 16 moderadas, 9 bajas). `npm audit --omit=dev` devuelve exactamente los mismos totales.
- [!] Hay dependencias directas vulnerables: firebase-admin (moderada; fix reportado requiere 14.7.0 major), react-scripts (alta; npm sugiere un salto mayor no utilizable como actualización automática) y sqlite3 (alta; fix reportado 6.0.1 major). Entre las transitivas figuran tar y websocket-driver con advisories críticos.
- [!] `package.json` declara react-scripts y varias herramientas/test/build bajo `dependencies`, no `devDependencies`; por eso `--omit=dev` no reduce el conjunto auditado. No cambiar clasificación sin verificar imports y ejecución del servidor/build.
- No se ejecutó `npm audit fix` ni se alteraron versiones/lockfile. La remediación requiere una tarea separada por grupos, compatibilidad, pruebas y CI.
- Run #23: https://github.com/jorgefepa1996/S.O.S-PY-FINAL-2027/actions/runs/51662773274 (commit `fe1a9f29f990e336b8a73e48ce8be85d135cc15a`).


## Triaje y remediación npm — primera corrección crítica — 2026-12-24
- [x] Trazado el camino de `websocket-driver`: `react-scripts@5.0.1` → `webpack-dev-server@4.15.2` → `sockjs@0.3.24` → `websocket-driver@0.7.5` anidado. La copia raíz `0.8.3` no estaba siendo usada por SockJS.
- [x] Añadido override acotado `sockjs.websocket-driver = 0.8.3` en `dashboard/emergency-dashboard-master/package.json`; actualizado `package-lock.json` eliminando la copia anidada vulnerable y usando la versión 0.8.3 existente en raíz.
- [x] CI run #28 SUCCESS con `npm ci` desde lockfile ya publicado, comprobación explícita de que SockJS resuelve `websocket-driver@0.8.3`, sintaxis y test SQLite.
- [x] Auditoría posterior: 50 vulnerabilidades (1 crítica, 23 altas, 17 moderadas, 9 bajas), frente a 51 (2 críticas, 24 altas, 16 moderadas, 9 bajas). `websocket-driver` deja de aparecer como vulnerable; sigue crítica `tar` por el camino de `sqlite3@5.1.7` / `node-gyp@8.4.1`.
- [ ] Próxima tarea atómica: resolver `tar` crítico en la cadena de `sqlite3` sin introducir incompatibilidad de `node-gyp`/Node ni cambiar API SQLite a ciegas. Evaluar upgrade `sqlite3@6.0.1` y su estado de mantenimiento antes de adoptarlo.
- [ ] Después: remediar cadena antigua `react-scripts@5.0.1` (CRA) que concentra la mayoría de vulnerabilidades altas; requiere plan de migración/compatibilidad, no `npm audit fix --force`.
- CI #28: https://github.com/jorgefepa1996/S.O.S-PY-FINAL-2027/actions/runs/51663918952.


## Triaje de `sqlite3` → `node-gyp` → `tar` — 2026-12-24
- [x] Confirmada la cadena en el lockfile: `sqlite3@5.1.7` declara `tar ^6.1.11` y `node-gyp@8.4.1` declara `tar ^6.1.2`; `node-gyp` también llega por `make-fetch-happen@9.1.0` → `cacache@15.3.0` → `tar`.
- [x] Confirmado que la resolución actual es `tar@6.2.1`, versión que sigue afectada por advisories críticos reportados por `npm audit`.
- [!] El fix automático de npm propone `sqlite3@6.0.1` (major). El paquete está marcado como deprecated/unmaintained y sus prebuilds documentados requieren Node 20.17.0+; el proyecto declara `engines.node >=18.17`. No se puede asumir compatibilidad de runtime ni de persistencia.
- [!] Un override a `tar@7.x` para dependencias que declaran `^6` fuerza una versión fuera del rango publicado por `sqlite3`/`node-gyp`. No se aplicó porque aún no hay validación de compatibilidad del extractor usado por `node-gyp` y de instalación en los runtimes soportados.
- [ ] Bloqueado hasta definir y probar una ruta que mantenga soporte Node 18.17 o actualizar formalmente la matriz mínima de Node y verificar `npm ci`, build nativo cuando aplique, pruebas SQLite de persistencia/cierre/reapertura y auditoría.
- No se modificaron `package.json` ni `package-lock.json` en esta iteración; no se declara corregida la vulnerabilidad `tar`.


## Prueba aislada de compatibilidad tar 7.x — 2026-12-24
- [x] Creada la rama independiente `test/tar7-sqlite-node18-node22`; no modifica `package.json` ni `package-lock.json` del PR.
- [x] Añadido `.github/workflows/tar7-sqlite-compatibility.yml`: matriz Node 18.20.8 y 22, `tar@7.5.24` solo en el workspace de CI, Python 3.11, instalación de `sqlite3` desde código fuente, consulta SQL real y suite `tests/database_path.test.js`.
- [x] Corregidos dos defectos del propio arnés detectados en las primeras ejecuciones: newline JSON literal y comprobación de resolución antes de instalar `node_modules`.
- [ ] Ejecución vigente: Actions run `51665508998` (`https://github.com/jorgefepa1996/S.O.S-PY-FINAL-2027/actions/runs/51665508998`), aún en curso al actualizar este plan. No se considera validado hasta que ambas matrices finalicen correctamente.
- [!] La compatibilidad de API/build no equivale a remediación de seguridad: los advisories actuales de `tar` 7.x incluyen problemas cuya corrección requiere 8.0.2+, mientras que `node-gyp@13.2.0` eleva el mínimo de Node y no conserva el soporte Node 18. No aplicar `tar` 7.x al PR aunque la prueba técnica pase; usar el resultado solo para documentar compatibilidad y diseñar la ruta segura.


## Resultado de prueba aislada tar 7.x — 2026-12-24
- [x] Actions run `51665508998` SUCCESS: ambas matrices finalizaron correctamente en Node 18.20.8 y Node 22.24.0.
- [x] En ambos entornos, `sqlite3@5.1.7` compiló desde código fuente; `node-gyp@8.4.1` y las rutas de SQLite/node-gyp resolvieron `tar@7.5.24`; pasó la consulta SQL real y `node tests/database_path.test.js`.
- [x] Evidencia conservada en rama aislada `test/tar7-sqlite-node18-node22`, commit `497956ff103102203bd33794408305b57cac9e27`; no se aplicó el override al PR ni se cambió el lockfile de integración.
- [!] Esto valida compatibilidad técnica acotada, no seguridad: `npm audit` sigue mostrando `tar` crítico y advisories de la rama 7.x que requieren tar 8.0.2+. Se descarta tar 7.x como remediación final.
- [!] La instalación reportó advertencias EBADENGINE: dependencias Firebase y Playwright del lockfile exigen Node >=20 y una dependencia Firebase exige >=24.12. La prueba de persistencia pasó, pero no acredita que toda la aplicación cumpla el engines declarado `>=18.17` ni que Node 22 sea compatible con cada paquete. Debe resolverse en la siguiente ruta.
- [ ] Próxima tarea atómica: diseñar y validar una sustitución de la cadena vulnerable de SQLite/build que elimine `tar` sin override fuera de rango, manteniendo Node 18 y 22; incluir revisión de engines reales del lockfile. No modificar dependencias hasta seleccionar una opción mantenida y comprobar compatibilidad.


## Selección de candidato SQLite compatible Node 18/22 — 2026-12-24
- [x] Revisadas alternativas oficiales: `node:sqlite` solo existe desde Node 22.5 y permanecía en desarrollo activo en Node 22; no cubre Node 18 ni es la ruta común adecuada para ambos runtimes. Fuente: https://nodejs.org/download/release/v22.23.0/docs/api/sqlite.html
- [x] Descartado `better-sqlite3` actual como ruta común: su línea 12 elevó el mínimo a Node 20 y la 13 requiere Node 22; no cubre Node 18. Fuentes: https://github.com/WiseLibs/better-sqlite3/releases y https://unstale.sh/npm/better-sqlite3/
- [x] Descartado `sql.js` / SQLite WASM para el almacenamiento principal: aunque sql.js soporta Node >=18.3, trabaja con base virtual en memoria e importa/exporta el archivo completo; SQLite WASM oficial indica que Node solo tiene soporte en memoria y sin persistencia. No ofrece el modelo de archivo persistente que usa este backend. Fuentes: https://github.com/sql-js/sql.js/ y https://github.com/sqlite/sqlite-wasm
- [x] **Candidato seleccionado para prueba aislada: `libsql@0.5.29` en modo local `file:`.** Es un fork compatible con SQLite, con API compatible con better-sqlite3 y API Promise opcional; declara engines Node >=10 y distribuye bindings N-API mediante `napi-rs`. El paquete npm declara solo `@neon-rs/load` y `detect-libc` como dependencias directas, evitando la cadena `node-gyp → make-fetch-happen → cacache → tar`. Fuentes: https://www.npmjs.com/package/libsql y https://github.com/tursodatabase/libsql-js/blob/main/package.json
- [!] La compatibilidad de engines/N-API es evidencia preliminar, no validación de los artefactos binarios para todas las plataformas del despliegue. La prueba siguiente debe ejecutar `npm ci`, comprobar binding local real en Node 18.20.8 y Node 22, abrir archivo persistente, transacciones concurrentes/rollback, `VACUUM INTO`, cierre/reapertura, suite existente completa y `npm audit` (incluyendo `--omit=dev`). No tocar el driver del PR hasta que todo pase.
- [!] `database.js` usa el contrato callback de `sqlite3` (`run/get/all`, `configure`, `close`); `libsql` ofrece API compatible con better-sqlite3/Promise, no es sustitución binaria directa. Será necesario un adaptador controlado o refactor explícito, preservando semántica de errores, `lastID/changes`, transacciones FIFO, backups, integridad y readiness.
- [!] Node 18 está EOL desde 2025-04-30 y ya no recibe parches de seguridad. Se mantendrá Node 18 solo como objetivo de compatibilidad técnica si se exige; no se debe certificar como runtime seguro de producción. Recomendación operativa: producción en Node 22 LTS o superior, con Node 18 únicamente en pruebas transitorias hasta retirarlo. Fuente: https://nodejs.org/en/about/previous-releases
- [ ] Próxima tarea atómica: crear una prueba aislada de `libsql@0.5.29` en Node 18/22 y medir la auditoría antes de cualquier cambio de aplicación.
- No se modificaron `package.json`, `package-lock.json` ni el código del driver. PR #1 sigue abierto en borrador; `main` intacta.


## Triaje crítico tar — decisión técnica 2026-12-26
- [x] Revisado el log de `npm audit --json` del run 51890542906 y el lockfile real: existe una única instalación física `node_modules/tar@6.2.1`; todas las rutas siguientes convergen en ella: (1) `sqlite3@5.1.7 -> tar ^6.1.11`; (2) `sqlite3@5.1.7 -> node-gyp@8.4.1 -> tar ^6.1.2`; (3) `sqlite3 -> node-gyp@8.4.1 -> make-fetch-happen@9.1.0 -> cacache@15.3.0 -> tar ^6.0.2`.
- [x] Confirmados los 25 avisos que npm agrega para tar: GHSA-34x7-hfp2-rc4v, GHSA-8qq5-rm4j-mr97, GHSA-83g3-92jg-28cx, GHSA-qffp-2rhf-9h96, GHSA-9ppj-qmqm-q256, GHSA-r6q2-hw4h-h46w, GHSA-vmf3-w455-68vh, GHSA-w8wr-v893-vjvp, GHSA-23hp-3jrh-7fpw (CRÍTICO), GHSA-8x88-c5mf-7j5w, GHSA-gvwx-54wh-qm9j, GHSA-r292-9mhp-454m, GHSA-mhqm-9wj8-w7r4, GHSA-hqgx-p3r3-2cfg, GHSA-gvrf-jx37-rjv5, GHSA-wpwg-r92p-fjjh, GHSA-qv2w-fc3h-pm27, GHSA-mpg7-vg3p-wc3m, GHSA-ffhw-4r4q-5cwv, GHSA-7c32-79xj-j3jp, GHSA-xm6h-2993-3ch9, GHSA-9hmx-4f52-v64x, GHSA-5qxq-cgm8-6j7r, GHSA-343g-5v7x-x325 y GHSA-9239-v992-p74f. El advisory crítico GHSA-23hp-3jrh-7fpw afecta `<=7.5.18` y su parche mínimo es 7.5.19; otros avisos de la misma familia afectan versiones hasta 8.0.1, por lo que el umbral global que reporta audit exige tar >=8.0.2.
- [x] Comparado `sqlite3@6.0.1`: declara Node `>=20.17.0`, usa `node-gyp@12.x` opcional y declara `tar ^7.5.10`. El repositorio node-sqlite3 está archivado desde 2026-07-01 y npm lo marca deprecated/unmaintained. Por tanto, el salto major no resuelve todos los avisos de tar: su rango permite 7.x, mientras hay advisories que requieren 8.0.2+. Forzar tar 8.x sería override fuera del rango declarado y tar 8 exige Node >=22 y contiene cambios de API; no se aprueba ese override.
- [x] Comparado `libsql@0.5.29` local: API orientada a better-sqlite3 con opción Promise; dos dependencias directas (`@neon-rs/load`, `detect-libc`) y bindings opcionales por plataforma; su árbol declarado evita `sqlite3/node-gyp/make-fetch-happen/cacache/tar`. El paquete no declara un engines.node explícito; no asumir compatibilidad de runtime hasta probar Node 22 y 24 y las plataformas de despliegue.
- [x] Medido el impacto del adaptador: `database.js` tiene ~73 KB y usa callbacks `run` (70), `all` (24), `get` (19), `configure('busyTimeout')` y `close`; depende de `lastID`, `changes`, transacciones FIFO, `VACUUM INTO`, PRAGMA de integridad, readiness y cierre/reintento. libsql no es drop-in; una migración exige adaptador/refactor y pruebas específicas.
- [x] Detectada restricción de runtime adicional: el lockfile contiene `@firebase/util@1.15.4` con `engines.node >=24.12.0` (anidado bajo `@firebase/database-types`), aunque otra copia `1.15.3` requiere Node >=20.0. El workflow Node 22 emite EBADENGINE; el manifiesto raíz aún dice >=18.17. La matriz de Node debe resolverse antes de certificar producción.
- **Decisión:** no actualizar `sqlite3` a 6.0.1 ni forzar `tar` 8.x. Mantener el driver y lockfile actuales sin cambios hasta completar una prueba aislada de `libsql@0.5.29` en Node 22 y 24.12+, con archivo local real, binding nativo, API adapter, concurrencia/rollback, backups, integridad, cierre/reapertura y suite funcional. Ejecutar `npm audit` completo y `--omit=dev` en ese entorno aislado.
- [ ] Próxima tarea atómica: crear el arnés/branch aislado de compatibilidad libsql (sin cambiar el driver, package.json ni package-lock del PR). Si falla, registrar el motivo y reevaluar; si pasa, diseñar el adaptador antes de migrar datos.
- No se modificaron dependencias, lockfile ni código funcional. `main` sigue intacta y PR #1 sigue draft/no merge.


### Rectificación y comparación adicional del triaje tar — 2026-12-26
- La metadata publicada de `libsql@0.5.29` no declara un campo `engines.node`; la nota anterior de `engines >=10` no debe tratarse como garantía oficial. La compatibilidad debe medirse en CI por runtime y plataforma.
- `node-gyp@13.2.0` ya documenta `tar@8.0.2`, pero su matriz de engines es `^22.22.2 || ^24.15.0 || >=26.0.0`. Esto demuestra que existe una línea upstream que consume tar 8.0.2, pero no es una solución drop-in para `sqlite3@6.0.1`, que declara `node-gyp@12.x` opcional/peer. Forzar node-gyp 13.x requeriría override fuera del contrato declarado y además el driver node-sqlite3 está archivado/deprecated. No se recomienda esa combinación.
- `tar@8.2.1` es la versión publicada más reciente observada al 2026-12-26; la rama 8 requiere Node >=22 y cambia API respecto a 7 (incluye eliminación de callbacks y comandos/streams diferentes). No debe forzarse dentro de las dependencias actuales que declaran rangos 6.x o 7.x.
- Alcance: el triaje cubre el lockfile y los siete archivos SQLite actualmente presentes en `dashboard/emergency-dashboard-master` de la rama de integración; no certifica todavía el árbol completo del dashboard/backend, que debe reauditarse después de la importación integral.


## Contrato real de persistencia con adaptador libsql — 2026-12-26
- [x] La sonda aislada libsql terminó SUCCESS en Node 22.24.0 y 24.12.0; logs confirman binding N-API 10, archivo local, rollback, cierre/reapertura y auditoría temporal 0/0.
- [x] Creada rama separada `test/libsql-backend-contract` desde `integration/sqlite-persistence`.
- [x] Añadido adaptador callback SOLO de prueba que inyecta `libsql@0.5.29` bajo el módulo `sqlite3`, sin tocar `database.js`, dependencias ni lockfile de aplicación.
- [x] Añadido workflow Node 22.24.0/24.12.0 que ejecuta el `tests/database_path.test.js` real del backend, incluyendo backups previos `VACUUM INTO`, cola FIFO, metadatos, cierre/reintento y rechazo de FK.
- [!] Pendiente resultado de Actions del contrato real. Este adaptador no es código de producción y no se promueve automáticamente.
- [ ] Si la suite pasa, extender el contrato con pruebas de `lastID/changes`, transacciones de asignación/estados y backup de base con contenido verificable; luego decidir migración y volver a la importación integral del dashboard/app policial.

- **GitHub Actions run `51892602190`** iniciado; jobs Node 22.24.0 y Node 24.12.0. Al último sondeo, Node 24 estaba configurando el runtime y Node 22 en cola. Resultado del contrato aún pendiente.

- Primer resultado del contrato (#51892602190): ambos Node fallaron en la primera aserción de reapertura porque libsql añade `_metadata` a cada fila y sqlite3 no lo hace. Es diferencia observable de API, no corrupción de datos. Se corrigió el shim de prueba para retirar metadatos internos y se dispara una nueva ejecución; no se tocó el backend.

- Segunda ejecución `51892667095`: job Node 24.12.0 terminó SUCCESS. La suite real `database_path.test.js` pasó incluyendo respaldo previo, persistencia/reapertura, FIFO, cierre idempotente/reintento y detección FK; auditorías temporal completa y producción: 0 vulnerabilidades. Job Node 22.24.0 sigue ejecutándose.


## Cierre del contrato extendido libsql — 2026-12-26
- [x] Matriz del contrato backend: Node 22.24.0 y Node 24.12.0, run `51892667095` SUCCESS. Ambos ejecutaron `tests/database_path.test.js`; audit temporal completa y producción: 0 vulnerabilidades.
- [x] Añadido `tests/libsql-compat/extended-contract.test.js`: valida `lastID`, `changes` en INSERT/UPDATE/DELETE, COMMIT, ROLLBACK, `VACUUM INTO ?`, reapertura del backup, contenido confirmado y `PRAGMA integrity_check`.
- [x] Primera ejecución extendida detectó que el shim mapeaba `changes` desde una propiedad incorrecta (`rowsAffected)); el test no se debilitó. Se corrigió el adaptador para priorizar `result.changes`.
- [x] Run final `51893387413` SUCCESS en Node 22.24.0 y 24.12.0. En ambos: suite existente PASS, contrato extendido PASS y audit full/production 0/0.
- [!] Alcance exacto: esto valida un shim de prueba sobre libsql local. No aprueba migrar el driver de producción, no valida backend completo, autenticación Firebase, dashboard ni despliegue institucional.
- [x] Recuperados los ZIP originales `emergency-dashboard-master.zip` (SHA-256 `2ef04c24499c82c93cbe777b3b2c81984c8bde204b9e7a8902754c7496c03cf4`) y `panic_button_flutter-master.zip` (SHA-256 `321bef363328dd346e78c6b03fd933692ea2f98108f7311918a92c9b45c96f76`), además del scaffold policial endurecido (SHA-256 `6bd7660f72064cfb5b825f42c288eb25ad82be76f25d26b994d7e1a9c7d08d0d`).
- [x] Inventario: ZIP dashboard original 124 archivos; ZIP ciudadano 282 entradas; scaffold policial 26 entradas/10 archivos funcionales. El ZIP unificado del 24-12 contiene 493 archivos y conserva versiones más recientes de backend/UI y scaffold policial.
- [!] Se detectó que el `server.js` del ZIP original está obsoleto e inseguro (CORS universal y rutas/socket sin autenticación integral). No se importará por encima del backend endurecido. La versión del ZIP unificado incluye autenticación JWT/Firebase, RBAC, allowlist CORS, rate limiting y rutas de auditoría; debe ser la base para importar el servidor.
- [ ] Siguiente bloque: importar dashboard/backend y app policial del paquete unificado, comparando cada colisión con la rama actual; preservar `database.js`, `database_path.js`, `police_workflow.js`, tests y lockfile reconciliados. Excluir bases de datos, secretos, reportes Playwright y resultados generados.
- [!] Bloqueo de transferencia: el entorno de esta sesión permite actualizar archivos de texto por GitHub, pero no ofrece un canal de carga directa de los ZIP montados ni acceso Git autenticado desde el contenedor. No afirmar importación remota ni subir datos binarios inventando una ruta. Preparar el paquete de importación verificable y continuar por la vía de transferencia habilitada.
- Fecha objetivo de piloto: 15-01-2027. Se mantiene como objetivo, no garantía; priorizar el núcleo integrado y seguro.


## Paquete y automatización de importación preparados — 2026-12-26
- [x] Preparado `SOSPY_IMPORT_PACKAGE_2026-12-26.zip`: 204 archivos de dashboard/backend y scaffold policial endurecido; 7.220.691 bytes; SHA-256 `3ee16f9f770ca376eb4bf2b997dea4e1e263e82ded62dc809b480c2b338caf0c`.
- [x] El paquete conserva los archivos actuales de SQLite, manifests, lockfile, test de rutas y app ciudadana; excluye base de datos, secretos, reportes generados, plantillas Render antiguas y script de publicación obsoleto.
- [x] Incluye el servidor endurecido del paquete unificado y módulos de Firebase token verification, RBAC, CORS allowlist, rate limiting, evidencia y asignación policial.
- [x] Creado workflow `.github/workflows/import-sospy-source.yml` y script `scripts/import-sospy-source.py` en `integration/sospy-unified-import`. El importador valida SHA-256, restringe rutas, no sobrescribe ningún archivo existente, genera un informe de colisiones y elimina el ZIP tras procesarlo.
- [x] Smoke test local del importador: 204 archivos importados en árbol temporal; server, app policial y manifiesto presentes; archivo protegido preexistente conservado; ZIP eliminado.
- [ ] Pendiente acción del propietario: cargar el ZIP exacto en `imports/SOSPY_IMPORT_PACKAGE_2026-12-26.zip` dentro de la rama `integration/sospy-unified-import`. El push dispara automáticamente el workflow de importación y validación.
- [ ] Después del workflow: resolver colisiones reportadas, corregir fallos de build/tests y verificar el árbol remoto antes de crear/actualizar PR. No tocar `main`.


- [x] Ajustado el disparador para que el workflow se ejecute únicamente cuando se suba el ZIP exacto; dos ejecuciones iniciales (`51893739931`, `51893783788`) fallaron antes de la carga porque el archivo aún no existía. No hubo importación ni cambios de código de producto. El filtro ya está corregido y no se disparará por cambios documentales.
- [x] Workflow de importación reforzado: Node 24.12.0, validación de sintaxis backend, npm ci, suite backend/SQLite, verificación scaffold y pruebas Flutter policiales.


## Compatibilidad TypeScript del dashboard — 2026-12-26
- [x] Identificado el origen: `date-fns@4.4.0` se resolvía con TypeScript `4.9.5`, causando que el compilador no reconociera `format`, `subDays`, `eachDayOfInterval` y el locale `es`.
- [x] Preparado parche acotado del importador para fijar `date-fns` en `2.30.0` (compatible con TypeScript 4.9) y adaptar el label del gráfico Recharts al índice tipado del conjunto de datos.
- [x] Workflow actualizado para regenerar el lockfile desde el manifiesto, instalar con `npm ci`, ejecutar pruebas del backend y compilar el dashboard con `npm run build` antes de validar Flutter.
- [ ] Pendiente ejecutar CI remoto sobre los cambios; no declarar TypeScript/build corregidos hasta obtener PASS.
- [ ] Después de PASS del backend y build, validar `flutter pub get` y `flutter test --no-pub` en `mobile/police_response_app`, y recién entonces permitir el commit de importación integral en esta rama.
- `main` permanece fuera de esta iteración.


## Cierre de importación unificada — 2026-12-26
- [x] Corregida la compatibilidad TypeScript del dashboard: `date-fns` fijado a `2.30.0` y label de Recharts basado en índice tipado.
- [x] Reconciliado el lockfile durante CI y ejecutado `npm ci` correctamente.
- [x] Backend: sintaxis, suite Node y pruebas SQLite PASS en CI.
- [x] Dashboard: TypeScript PASS (`verify-sospy.sh`) y build de producción PASS. El build usa `CI=false` para no convertir advertencias ESLint heredadas en error fatal; las advertencias permanecen visibles.
- [x] App policial: `flutter pub get` y `flutter test --no-pub` PASS.
- [x] Importación remota completada: 201 archivos nuevos en `integration/sospy-unified-import`; 1 colisión preservada sin sobrescritura; 0 entradas rechazadas. Ver `IMPORTACION_INTEGRAL_RESULTADO.md`.
- [x] Workflow de validación policial creado vía API; `backend-dependencies.yml` ya estaba presente.
- [ ] Comparar y reconciliar la colisión `dashboard/emergency-dashboard-master/server/ENVIRONMENT.example` sin reemplazar valores locales.
- `main` permanece intacta. CI principal: run `51897187303` SUCCESS.


## Reconciliación de plantilla de entorno — 2026-12-26 (estado vigente)
- [x] Comparada `dashboard/emergency-dashboard-master/server/ENVIRONMENT.example` de esta rama contra la misma ruta dentro de `SOSPY_PRODUCTO_UNICO_2026-12-24(2).zip`.
- [x] Las 11 variables y sus valores coinciden; `SOSPY_DATABASE_PATH` aparece al inicio en la rama y al final en el ZIP. La rama conserva además un comentario operativo sobre volumen persistente. No hay claves fuente ausentes ni discrepancias de valores.
- [x] La colisión queda reconciliada sin sobrescritura: se conserva la versión de la rama; no se imprimieron ni modificaron secretos.
- [x] Estado remoto de importación más reciente: branch `integration/sospy-unified-import`; CI principal `51897187303` SUCCESS. Dashboard build SUCCESS con warnings ESLint; Flutter policial `pub get` y 4 tests PASS.
- [ ] Siguen pendientes: remediación audit (50 vulnerabilidades reportadas en la auditoría anterior), warnings ESLint, validación APK/dispositivo, configuración Firebase y host institucional policial, integración funcional extremo a extremo y despliegue/prueba controlada.
- [ ] `main` permanece sin cambios en SHA `a909ee94ab455fcb1c875d2be401595cfb347868` según última verificación disponible.

Esta sección prevalece sobre estados históricos anteriores que indiquen que la app policial no está importada o que el dashboard/backend no han sido validados. La importación sí está en la rama de integración; no equivale a producto completo ni a aptitud para emergencias reales.


## S.O.S-PY — plan vigente de desarrollo policial (2026-12-26)
La importación del scaffold policial está completada, pero el producto policial NO está completo. Esta sección prevalece sobre las notas históricas que describen el estado anterior a la importación.

### Hechos verificados en el código remoto
- `mobile/police_response_app/lib/main.dart` contiene login Firebase, pantalla de unidad/asignaciones, consultas REST periódicas, Socket.IO, FCM, acciones operativas, GPS, seguimiento Android, navegación y cola de reintentos.
- `police_server_config.dart` bloquea el acceso si no se provisiona origen HTTPS y allowlist exacta.
- `police_outbox.dart` implementa almacenamiento cifrado, FIFO y reintento; falta probar aislamiento de identidad/servidor y concurrencia.
- `police_background_tracking.dart` implementa seguimiento Android; la rutina iOS de background solo inicializa el isolate y no implementa seguimiento equivalente.
- `police_server_config_test.dart` cubre validación de host. CI previo informó 4 tests Flutter aprobados; no equivale a validar todas las funciones.
- `README.md` confirma que faltan directorios nativos Android/iOS completos y `pubspec.lock` propio; no hay APK/IPA instalable validado.
- `pubspec.yaml` declara Firebase, FCM, Socket.IO, GPS, background service, notificaciones y secure storage.

### Orden de desarrollo (sin auditorías repetitivas)
1. Completar base Flutter reproducible y pruebas, sin inventar IDs institucionales, Firebase ni host.
2. Extraer lógica de `main.dart` en servicios tipados y testeables, comenzando por cliente HTTP/autenticación y manejo uniforme de errores.
3. Definir y comprobar contratos REST/Socket.IO/FCM contra backend real; no crear rutas por suposición.
4. Completar ciclo de asignaciones: recibir, aceptar, en camino, en lugar y resolver/rechazar según reglas autorizadas; estados idempotentes y auditables.
5. Endurecer cola offline: ámbito por UID y servidor, idempotencia, expiración/errores permanentes y pruebas FIFO/reintento.
6. Completar disponibilidad policial: estado, turno, unidad y permisos según contrato backend; GPS con consentimiento y visibilidad.
7. Completar notificaciones y reconexión en primer/segundo plano, con pruebas Android y evaluación iOS separada.
8. Integración end-to-end con dashboard/backend usando datos ficticios y entorno autorizado.
9. Build e instalación en dispositivos de prueba; después revisión de seguridad y piloto controlado.

### Regla de ejecución
Cada iteración implementa una mejora funcional concreta con test asociado, corrige cualquier fallo y actualiza PLAN/TODO/BLOQUEOS. No se abre otra auditoría general salvo que un fallo o cambio de contrato lo exija. No se declara listo para producción ni emergencias reales sin pruebas integrales y autorización institucional.


## Cola offline policial — aislamiento de identidad (2026-12-26)
- [x] Introducido `PoliceOutboxScope`: la clave de almacenamiento queda ligada al UID Firebase y al origen HTTPS normalizado del servidor.
- [x] Cada elemento guarda UID y servidor; lectura y envío vuelven a comprobar ambos valores.
- [x] `PoliceHome` usa el mismo ámbito para encolar acciones/ubicaciones, consultar pendientes, sincronizar y limpiar al cerrar sesión.
- [x] La cola antigua `sospy_police_outbox_v1` no se consulta ni se reenvía: no tiene identidad verificable.
- [x] Añadidas pruebas con almacenamiento en memoria para separación por agente, separación por servidor, cola antigua, FIFO/reintento y rechazo de ámbito inválido.
- [ ] Pendiente ejecutar el workflow Flutter y corregir cualquier error antes de marcar la tarea verificada.

- [x] El primer CI detectó que `verify-police-scaffold.sh` fijaba el inventario en 12 archivos y no contemplaba la nueva prueba de cola; se actualizó a 13 e incluyó `test/police_outbox_test.dart`.
- [ ] Reejecutar y obtener PASS del job completo: el run `51903323073` falló en el paso de inventario antes de instalar Flutter, por lo que aún no valida Dart ni los tests de cola.


## S.O.S-PY — desarrollo del cliente REST policial
- [x] Separado el transporte HTTP autenticado de `main.dart` en `mobile/police_response_app/lib/police_api_client.dart`.
- [x] Centralizada la obtención del Firebase ID token, encabezados JSON, timeout, serialización de solicitudes y manejo uniforme de errores HTTP.
- [x] Restringidas las solicitudes a rutas internas del origen HTTPS institucional; el cliente rechaza métodos HTTP no admitidos y rutas que intenten cambiar de servidor.
- [x] Integrado el cliente en la carga de perfil/asignaciones, registro FCM y envío de acciones pendientes.
- [ ] Continuar con la extracción del canal Socket.IO autenticado y su ciclo de reconexión, manteniendo el mismo origen institucional.


## Método vigente de ejecución — 2026-12-26
- Prioridad: desarrollo funcional continuo e integración de componentes de S.O.S-PY. No interrumpir cada bloque con auditorías o ejecuciones parciales repetitivas.
- Los defectos encontrados durante la implementación se corrigen en el mismo flujo de desarrollo; la auditoría y validación integral del producto se reservan para cuando estén desarrollados e integrados todos los componentes.
- Los bloqueos externos reales (credenciales institucionales, identificadores, hostname, autorizaciones) se documentan sin fabricar datos ni detener el desarrollo de lógica independiente.
- Protección: todos los cambios de esta etapa permanecen en `integration/sospy-unified-import`; `main` no se modifica.

## Desarrollo app policial — ciclo de sincronización y recursos — 2026-12-26
- [x] Corregido `_flushOutbox`: una llamada sin agente autenticado ya no deja el bloqueo `_flushing` activado permanentemente; el indicador se libera desde `finally` tras cualquier resultado o excepción.
- [x] Cerrado el cliente HTTP de la app al destruir la pantalla operativa (`api.close()`), evitando mantener abierto el `http.Client` después de salir de la sesión.
- [x] Se mantiene el cliente REST autenticado separado en `police_api_client.dart`; la pantalla consume ese servicio y no duplica construcción de URLs ni encabezados Firebase.
- Commit de implementación: `648bf54b9d16302113136d39a401e5ba1d6632d3`.
- Siguiente desarrollo: centralizar el ciclo de sesión policial (login, expiración/cambio de UID, cierre de sesión y limpieza de recursos) sin depender de valores institucionales ficticios.


## Desarrollo continuo — sesión e identidad policial — 2026-12-26
- [x] Creado `mobile/police_response_app/lib/police_session.dart` como frontera única para identidad Firebase, inicio/cierre de sesión y obtención de ID token.
- [x] Conectado el login y la pantalla operativa al servicio de sesión; UID y token se obtienen desde la misma identidad autenticada.
- [x] Añadida la acción explícita «Cerrar sesión y cambiar de agente» cuando existe una sesión conservada.
- [x] Conservada la validación del origen HTTPS institucional antes de permitir el login.
- Cambios publicados en `integration/sospy-unified-import`: `cbfb8e22`, `4252e3cd`, `9f9f2557`.


## Desarrollo continuo — cliente REST ligado a sesión policial (2026-12-26)
- [x] `PoliceApiClient` recibe la instancia `PoliceSession` desde `PoliceHome`.
- [x] Eliminada la dependencia directa de `FirebaseAuth` dentro del cliente REST; la obtención del token pasa por `PoliceSession.requireIdToken`.
- [x] Login, Socket.IO y REST comparten ahora la misma abstracción de sesión y el mismo usuario Firebase.
- Esta modificación no configura ni habilita un servidor institucional; la validación del host HTTPS/allowlist continúa obligatoria.


## Desarrollo continuo — invalidación coordinada de identidad (2026-12-26)
- `PoliceHome` ahora observa `PoliceSession.changes` y compara el UID activo.
- El cambio/cierre de identidad invalida Socket.IO, temporizadores de sincronización/reconexión, operaciones de cola y datos visibles; detiene GPS y limpia exclusivamente el ámbito offline del agente anterior.
- El cierre redirige al acceso. Un cambio directo de UID reconstruye la sincronización con la identidad nueva.
- El isolate Android del seguimiento recibe el UID esperado, comprueba identidad antes de consultar ubicación y antes de transmitir, y se detiene al detectar cambio/cierre de sesión.
- Pendiente validación en runner y dispositivo; no se declara validado el comportamiento de background hasta completar esas comprobaciones.

- El cliente REST ahora vincula cada solicitud/respuesta al UID que la inició: rechaza el envío si el UID cambia antes de despachar y descarta el resultado si la identidad cambia durante la petición.

## Continuidad del ciclo de identidad policial — 2026-12-26
- [x] La pantalla operativa inicializa y escucha explícitamente `PoliceSession.changes`; conserva UID de referencia y suscripción cancelable al destruir la pantalla.
- [x] Las invalidaciones de identidad se procesan en una cola secuencial para no descartar cambios rápidos de agente mientras una limpieza anterior sigue esperando operaciones asíncronas.
- [x] Antes de reactivar timers, Socket.IO y sincronización, se comprueba que la identidad autenticada todavía coincide con el destino de esa transición; una transición obsoleta no reactiva recursos.
- [x] El servicio Android cancela su suscripción Firebase al detenerse por cambio de identidad, cierre explícito o rechazo 401/403.
- [!] Cambios publicados en la rama de integración; no se ejecutaron pruebas ni CI en esta iteración. La validación completa queda para el cierre integral del proyecto.

## Operaciones asíncronas vinculadas al agente — 2026-12-26
- [x] Registro FCM conserva el UID y token objetivo; una respuesta tardía no puede marcar como registrado el token bajo otra identidad.
- [x] Errores y finalización de carga de datos descartan resultados de una solicitud perteneciente a una sesión anterior.
- [x] Captura GPS conserva el ámbito UID/servidor desde el inicio y descarta la posición si la identidad cambia antes de encolarla o sincronizarla.
- [x] Inicio de seguimiento Android comprueba UID después de permisos, ajustes y arranque del servicio; si la identidad cambió, detiene el servicio y no publica estado de seguimiento para el nuevo agente.
- [!] Implementación publicada; validación integral aún pendiente y no ejecutada en esta iteración.

## Eventos en tiempo real y estado de seguimiento por agente — 2026-12-26
- [x] Los callbacks Socket.IO comprueban que el socket siga siendo el activo y que su UID coincida con la sesión vigente antes de modificar la pantalla, recargar asignaciones o mostrar avisos.
- [x] La sincronización del estado del servicio de seguimiento descarta resultados asíncronos si la identidad cambió durante la consulta.
- [!] Publicado en la rama de integración; pendiente de validación integral, sin ejecución de pruebas en esta iteración.

## Recuperación ante logout/login rápido — 2026-12-26
- [x] La activación de recursos operativos se centralizó en un único método con guardas de sesión.
- [x] Si un nuevo agente inicia sesión mientras aún se invalidan recursos del agente anterior, la activación queda encolada y se ejecuta después de completar la limpieza; no se pierde por el bloqueo temporal de invalidación.
- [!] Implementación publicada, todavía sin compilación ni pruebas en esta iteración.

## Conservación de acciones pendientes por agente — 2026-12-26
- [x] Se eliminó el borrado automático de la cola del agente anterior durante logout/cambio de identidad.
- [x] Las colas continúan aisladas por UID + origen HTTPS; un agente nuevo no puede leer ni despachar las acciones pendientes de otro.
- [x] Las acciones del mismo agente permanecen disponibles para reintento cuando ese agente vuelva a autenticarse en el mismo servidor.
- [!] Esta decisión evita pérdida silenciosa de acciones operativas pendientes. No se ha ejecutado validación de persistencia en dispositivo en esta iteración.

## Recepción de notificaciones durante cambio de agente — 2026-12-26
- [x] Los callbacks FCM en primer plano, al abrir una notificación y al recuperar una notificación inicial comprueban que exista una sesión activa y que no esté en curso su invalidación antes de actualizar la pantalla.
- [x] Se evita mostrar avisos operativos tardíos en la interfaz de una identidad distinta.
- [!] Cambio publicado; no se ejecutaron pruebas/CI en esta iteración.

## Integridad de cola offline y prevención de pérdida — 2026-12-26
- [x] La lectura de la cola falla de forma cerrada ante JSON dañado, estructura inválida, registros incompletos o ámbito UID/servidor discordante; ya no convierte esos casos en una cola vacía.
- [x] El error de integridad se comunica en la pantalla operativa sin borrar ni sobrescribir los registros existentes.
- [x] Una acción operativa no se envía si no pudo persistirse primero en el almacenamiento local.
- [x] La cola pendiente se conserva al cerrar sesión y permanece aislada por agente/servidor.
- [!] Implementación publicada; validación de almacenamiento seguro y recuperación ante corrupción queda pendiente para el cierre integral.

## Renovación centralizada de token de agente — 2026-12-26
- [x] `PoliceSession.requireIdToken` captura el UID antes de solicitar/renovar el token Firebase y vuelve a comprobarlo al completar la operación; rechaza devolver un token si la sesión cambió durante la espera.
- [!] Cambio publicado; no se ejecutó validación de Firebase ni CI en esta iteración.

## Confirmación veraz de acciones policiales — 2026-12-26
- [x] El vaciado de la cola devuelve su resultado de envío/rechazo a la acción que lo inició.
- [x] La interfaz ya no muestra «Acción confirmada» solo porque la cola quedó vacía: distingue rechazo del servidor, pendientes, sincronización no confirmada y envío aceptado.
- [!] Cambio publicado; sin pruebas ni CI en esta iteración.

## Logout operativo y cola offline — 2026-12-26
- [x] El botón de cierre de sesión delega el cambio de identidad a `PoliceSession.changes`; evita duplicar manualmente la limpieza de sockets, timers, servicio y navegación.
- [x] Se eliminó el borrado explícito de la cola offline que todavía existía en el botón de logout; las acciones pendientes permanecen aisladas bajo su UID/servidor.
- [x] El contador de pendientes no exige UID cuando la sesión ya se cerró, evitando una excepción durante la reconstrucción de la pantalla.
- [!] Publicado sin pruebas/CI en esta iteración.

## Identidad visible S.O.S-PY en app policial — 2026-12-26
- [x] Se actualizó el nombre visible de la aplicación policial y su identificación institucional a S.O.S-PY · 911 Policía Nacional del Paraguay.
- [x] Se actualizaron los títulos de notificación persistente del servicio Android de patrullaje.
- [x] README policial actualizado con la identidad institucional.
- [!] Cambio de marca en código/documentación publicado; no implica aprobación formal de identidad gráfica ni validación de binarios.


## S.O.S-PY — desarrollo de búsquedas de identidad autorizadas (2026-12-26)
- [x] Revisado el árbol remoto de la rama `integration/sospy-unified-import`: app ciudadana, app policial y dashboard/backend están presentes; existen políticas iniciales de IA, audio, contexto y frescura de fuentes.
- [x] Añadido `dashboard/emergency-dashboard-master/ai_authorized_identity_search.js`: validación estructurada por operador autenticado, expediente/caso, sujeto registrado, finalidad, referencia de autorización, permisos explícitos, fuentes permitidas y vencimiento.
- [x] La política exige permisos `identity.search` y `identity.search.audit`, limita la vigencia de la autorización a 24 horas como máximo, deduplica fuentes y falla cerrada ante datos incompletos.
- [x] La política devuelve revisión humana y auditoría obligatorias y prohíbe activar sensores desde esta autorización.
- [x] Añadido `tests/ai_authorized_identity_search.test.js` con casos válidos, campos faltantes, permisos ausentes, fuentes desconocidas y autorizaciones vencidas/excesivas.
- [ ] La prueba nueva aún no se ejecutó en Node/GitHub Actions. No marcarla como PASS.
- [ ] La política aún no está conectada a una ruta/API del Dashboard; tampoco implementa reconocimiento biométrico ni conectores reales. Es la primera capa de autorización, no una función de búsqueda ya operativa.
- Decisión: mantener la detección actual de consultas sensibles como protección general y encaminar las búsquedas de identidad únicamente por una ruta estructurada que valide esta política. No desbloquear consultas libres por lenguaje natural.


## S.O.S-PY — avance app ciudadana (2026-12-26)
- [x] Revisado el estado remoto de la rama `integration/sospy-unified-import`: app ciudadana en `mobile/panic_button_flutter-master/`, con fuentes Flutter, Android/iOS y configuración Firebase Android presente.
- [x] Detectado PIN local inseguro por defecto `1234` y límite de cuatro dígitos.
- [x] Implementada migración de PIN de seis dígitos: sin fallback 1234, PIN heredado de cuatro dígitos rechazado, validación de seis dígitos en almacenamiento/configuración/modal y prueba unitaria añadida (pendiente de ejecución).
- [ ] Continuar el cierre funcional Android de la app ciudadana; iOS requiere configuración Firebase/identificador de plataforma y validación propia.
- [ ] No declarar app terminada hasta completar flujos de emergencia, permisos, conectividad, compilación instalable y validación en dispositivos.

- [x] Corrección adicional del PIN: se eliminaron fragmentos duplicados/corruptos que habían quedado al final de `storage_service.dart` y `security_code_screen.dart`; la pantalla vuelve a terminar en el cierre de clase y el almacenamiento en un único `StorageService`. Se corrigió también el mensaje de validación y el consejo visual de seis dígitos. Pruebas aún pendientes de ejecución.


## App ciudadana — confirmación de entrega SOS (2026-12-26)

- [x] Verificado el contrato real del backend en `dashboard/emergency-dashboard-master/server.js`: `emergency_received_ack` incluye `messageId` y `emergencyId`; para una nueva emergencia se emite después de persistir el registro SQLite. Los reintentos duplicados reciben ACK sin duplicar el incidente.
- [x] Añadido `EmergencyAcknowledgementRegistry` para correlacionar el ACK con ambos identificadores exactos; un ACK de otra emergencia no confirma la solicitud.
- [x] Añadido timeout de 15 segundos. Timeout o rechazo devuelve estado no confirmado y conserva el SOS en la outbox; un ACK válido retira el mensaje únicamente con coincidencia de identificadores.
- [x] El flujo principal y el flujo de segundo plano solo producen vibración breve después del ACK. Se eliminó la vibración previa a la transmisión en el flujo de activación manual/sacudida.
- [x] La pantalla diferencia “SOS guardado localmente, pendiente de confirmación” de la recepción confirmada. También contempla un ACK tardío en el proceso principal.
- [x] Se añadieron pruebas unitarias para coincidencia de identificadores, rechazo y timeout en `test/services/emergency_acknowledgement_registry_test.dart`.
- [x] El vaciado de la outbox espera a un vaciado concurrente para no dejar el nuevo SOS esperando al temporizador periódico.
- [ ] Validar en GitHub Actions `flutter analyze` y la suite Flutter completa para el estado actual de la rama. Runs disparados: `51917706049`, `51917748943`, `51917760382`, `51917782277`, `51917787133`; los primeros quedaron asociados a commits intermedios, no usarlos como prueba del último estado.
- [ ] Validar entrega real en entorno de integración y en dispositivos físicos; CI unitario no demuestra recepción real por un servidor desplegado.
- [ ] Completar el inventario funcional de la app ciudadana (activación física/lockscreen, permisos, ubicación, sesión, offline, evidencia, contactos, historial, Android/iOS) y cerrar cada pendiente antes de declarar el componente completo.

**Estado de aceptación de este bloque:** implementación publicada en `integration/sospy-unified-import`; validación Flutter pendiente. La app ciudadana completa NO se declara terminada.


## Actualización de validación — app ciudadana (2026-12-26, continuación)

- [x] El flujo ACK SOS y sus pruebas unitarias pasaron `flutter analyze` y `flutter test` en CI anterior.
- [x] La corrección del canal de accesibilidad Android, el puente nativo de gatillo físico, el polling de outbox nativa con TTL, la persistencia de confirmación y las pruebas nuevas también pasaron `flutter analyze` y `flutter test` en run `51918588441`.
- [x] Se verificó que `google-services.json` declara `sos-py-final-2027` y el paquete `py.sospy.ciudadana`.
- [x] El build Android no pudo ejecutarse en ese run porque el runner usó Temurin JDK 25.0.5.1 y Kotlin/Gradle falló al parsear esa versión Java. No es un error de código Dart/Kotlin de la app.
- [x] Workflow actualizado para fijar Temurin JDK 17 antes de Gradle.
- [ ] Run `51918744616`: pendiente; debe repetir analyze, tests y compilar APK debug con JDK 17.
- [ ] Prueba física de la secuencia Vol+ / Vol− con pantalla bloqueada y proceso cerrado: requiere dispositivo Android real; no se considera demostrada por CI.
- [ ] La app ciudadana sigue abierta: faltan contrato de refuerzo, cierre/resolución, validación de ubicación/permisos y verificación integral de Android/iOS.


## Corrección de compatibilidad Android — 2026-12-26

- [x] CI `51922547392` confirmó `flutter analyze` PASS y `flutter test` PASS; el APK falló por tres errores de compilación DSL introducidos por AGP 9.1.1 (`android {}`, `kotlinOptions {}` y `jvmTarget` deprecados).
- [x] Se cambió el toolchain Android a AGP 8.13.2 + Gradle 8.14.3 + Kotlin 2.2.21 para conservar la DSL que usa el proyecto y sus plugins Flutter; Google Services se mantiene en 4.6.0.
- [ ] Run `51923174201` valida analyze, tests y APK con el toolchain corregido. No declarar build aprobado hasta que el workflow termine en SUCCESS.
- [ ] Prueba física del atajo con pantalla bloqueada/proceso terminado y confirmación de permisos sigue requiriendo dispositivo Android real.
- [ ] iOS sigue bloqueado por Bundle Identifier y configuración Firebase iOS oficiales no proporcionados.


## Toolchain Flutter ciudadano — 2026-12-26
- [x] Run `51923174201`: Dart analyze y Flutter tests PASS; build Android FAIL por Flutter 3.50.4 exigiendo Gradle 9.3.1 mientras AGP 9 no era compatible con la DSL/plugins Android heredados del proyecto.
- [x] Fijado CI en Flutter 3.41.4 (Dart 3.11.1), compatible con la línea AGP 8; se conserva AGP 8.13.2, Gradle 8.14.3, Kotlin 2.2.21 y JDK 17.
- [ ] Run `51923551438` debe validar analyze, tests y APK antes de declarar resuelto el toolchain.


## App ciudadana — ciclo de vida de pantalla de emergencia (2026-12-26)
- [x] Se conserva la suscripción `statusStream` en un `StreamSubscription` propio de `EmergencyActiveScreen`.
- [x] `dispose()` cancela la suscripción junto con la del GPS, evitando callbacks y referencias a la pantalla después de cerrarla.
- [ ] Validar con `flutter analyze`, suite Flutter y compilación APK en CI tras este cambio.


## Estado actual — 2026-12-26 (S.O.S-PY)
- [x] Corregido el conflicto de manifiestos Android del servicio `flutter_background_service`: el manifiesto principal declara `tools:replace="android:exported"` y mantiene `android:exported="false"` para que el servicio no quede exportado a otras aplicaciones.
- [x] Commit publicado: `374883c0aae3f18cd7239911fd4ef0bb21d489ec` en `integration/orionpy-unified-import`.
- [x] En el run `51925496599`, `flutter analyze` y `flutter test` terminaron SUCCESS.
- [ ] El paso `Build Android debug APK` del run `51925496599` seguía EN EJECUCIÓN al actualizar este registro; no se declara APK compilado hasta resultado terminal.
- [!] La rama `integration/sospy-unified-import` está 11 commits detrás de la rama activa; PR #3 está abierto hacia ella, no hacia `main`. No fusionar ni borrar ramas hasta confirmar la consolidación del historial.
- [ ] Pendientes de cierre ciudadano: validación final APK, prueba física Android (teclas Vol+/Vol−, bloqueo y proceso en segundo plano), prueba real de entrega con backend desplegado y host HTTPS autorizado, configuración/validación iOS oficial y revisión funcional final de pantallas y flujos.
- [!] El proyecto completo aún requiere terminar app policial, dashboard/backend, contratos e integración E2E, seguridad/dependencias, despliegue institucional autorizado y piloto controlado. No equivale a terminar la app ciudadana.


## Android citizen build — SDK de plugins (2026-12-26)
- [x] Run `51925496599`: `flutter analyze` PASS y `flutter test` PASS; APK FAIL por dependencias AndroidX que requieren compileSdk 34 mientras el módulo `geocoding_android` se compila con API 33.
- [x] En `android/build.gradle.kts`, se fija compileSdk 34 para subproyectos Android compatibles con `BaseExtension`; el cambio no modifica `minSdk` ni `targetSdk` de la app.
- [ ] Validar el cambio con un nuevo run CI: analyze, tests y APK debug. No entregar APK ni declarar instalación posible hasta obtener el artefacto y comprobarlo.


## Android citizen build — API 36 (2026-12-26)
- [x] Run `51927541873`: `flutter analyze` PASS y `flutter test` PASS; Android build bloqueado por metadatos AAR: `androidx.browser:browser:1.9.0`, `androidx.activity:1.12.4` y `androidx.core:core:1.17.0` exigen compileSdk 36; la app seguía en API 34.
- [x] Actualizar `android/app/build.gradle.kts` a `compileSdk = 36` y alinear subproyectos en `android/build.gradle.kts` con API 36. `minSdk` y `targetSdk` permanecen sin cambios.
- [ ] CI posterior debe confirmar análisis, tests y APK; el workflow aún no publica el APK como artefacto descargable, por lo que esa mejora queda pendiente después de lograr la compilación.


## Revalidación Android CI — 2026-12-26
- [x] Confirmado el HEAD de `integration/orionpy-unified-import`: `8b34df70679d101ffd5097f164c3b9e09fb8b174` (commit `docs: record Android API 36 build fix`).
- [x] Consultados los runs asociados a ese SHA con evento `push`: no había ejecución; el commit documental no coincidió con los filtros de rutas del workflow.
- [ ] Forzar una ejecución sobre el HEAD vigente mediante un cambio mínimo en el propio workflow (ruta incluida en el filtro push); verificar `flutter analyze`, `flutter test` y `flutter build apk --debug` antes de aceptar la compilación.
- [ ] Si alguna etapa falla, corregir únicamente la causa demostrada por sus logs y repetir CI.

- [x] Run `51958105001`, intento 1: `flutter analyze` SUCCESS y `flutter test` SUCCESS.
- [ ] El paso `Build Android debug APK` falló al descargar `org.jetbrains.kotlin:kotlin-stdlib:2.0.21` desde Maven Central: HTTP 429 Too Many Requests. No es un error de compilación Dart/Kotlin demostrado; es un rechazo temporal del repositorio de dependencias.
- [x] Reintentados únicamente los jobs fallidos; intento 2 quedó en cola. Esperar y verificar el build APK antes de cerrar esta tarea.


## Cierre de CI Android debug — app ciudadana (2026-12-26)

- [x] Run GitHub Actions `51958494801` (ejecución 129), sobre commit `69d57427564a43ea0d5e0a3ad3ae339231f8f99b`, terminó con conclusión global `success`.
- [x] `Set up Flutter` y resolución de dependencias: SUCCESS.
- [x] `flutter analyze`: SUCCESS.
- [x] `flutter test`: SUCCESS.
- [x] `flutter build apk --debug`: SUCCESS.
- [x] Paso `Enforce validation results`: SUCCESS.
- [x] El HTTP 429 de Maven Central observado en el intento anterior no se reprodujo; no fue necesario modificar código para ese fallo transitorio.
- [!] Este resultado demuestra análisis, pruebas automatizadas y compilación APK debug para el commit indicado. No demuestra todavía instalación/prueba física, entrega SOS contra backend desplegado, ni validación iOS. Tampoco se confirma aquí la publicación del APK como artefacto descargable.
- [ ] Próxima tarea dentro de la app ciudadana: comprobar si el workflow publicó un artefacto APK descargable y, después, planificar instalación/prueba física Android controlada. Mantener pendientes de iOS y validación E2E; no declarar la app ciudadana completa ni iniciar otro componente.


## Publicación del APK debug — app ciudadana (2026-12-26)

- [x] El workflow ciudadano incorpora `actions/upload-artifact@v4` después de compilar Android debug.
- [x] Se contemplan las rutas de salida Flutter y Gradle; el paso falla si no encuentra ningún APK.
- [x] La validación final exige tanto compilación como publicación del artefacto exitosas.
- [ ] Run CI `51961224281`, commit `8fe69b86d176d6e56b7c470806d8050769dbb4c3`: pendiente de completar análisis, tests, APK y publicación.
- [ ] Confirmar artefacto descargable desde GitHub Actions y comprobar que el ZIP contiene `app-debug.apk`.
- [ ] Preparar instalación física Android: descarga del artefacto, transferencia/instalación autorizada y lista de pruebas controladas (permisos, secuencia física, pantalla bloqueada y recepción SOS). No declarar prueba física realizada hasta recibir evidencia del dispositivo.
- [!] El build exitoso anterior (run `51958494801`) no publicó artefactos; este cambio de workflow aún no está validado.


## Corrección de ruta del artefacto APK — app ciudadana (2026-12-26)

- [x] Logs del run `51961224281`: `flutter analyze`, `flutter test` y `flutter build apk --debug` terminaron SUCCESS.
- [x] Causa del fallo de publicación confirmada: `actions/upload-artifact@v4` resolvía rutas relativas desde la raíz del repositorio, pero el APK se generó bajo `mobile/panic_button_flutter-master/build/app/outputs/flutter-apk/app-debug.apk`.
- [x] Workflow corregido para publicar las rutas completas relativas a la raíz del repositorio, incluyendo la ruta Flutter y la salida Gradle fallback.
- [ ] Nuevo CI disparado por el cambio del workflow: verificar análisis, tests, APK y publicación del artefacto. No descargar ni preparar instalación hasta que termine SUCCESS.
- [ ] Descargar el ZIP del artefacto y comprobar que contiene `app-debug.apk`.
- [ ] Instalación y prueba física Android, incluyendo permisos y activación física con pantalla bloqueada, en entorno controlado.
- [!] El run `51961224281` no publicó artefacto. El cambio de ruta aún no está validado por un nuevo run.

### Medición provisional del componente ciudadano

- Build Android debug reproducible en CI: verificado (analyze, tests y APK SUCCESS en run `51961224281`).
- Publicación/descarga del APK: pendiente por el fallo de ruta; corrección publicada, aún sin CI.
- Instalación y prueba física Android: pendiente.
- Entrega SOS extremo a extremo contra backend desplegado y host HTTPS autorizado: pendiente.
- Cierre de plataforma iOS y configuración oficial correspondiente: pendiente.
- Inventario y aceptación integral de todos los flujos ciudadanos: pendiente.
- **Estimación provisional global: 70 %**. Es una estimación de avance del componente completo, no un porcentaje certificado por tests; el 100 % exige cerrar y evidenciar todos los puntos anteriores.


## Artefacto Android debug publicado y verificado — app ciudadana (2026-12-26)

- [x] GitHub Actions run `51975835813`, commit `8e9bfabaf670e279cfc686c2a227be4a3bc12327`, terminó `success`.
- [x] `flutter analyze`, `flutter test`, `Build Android debug APK`, `Publish Android debug APK artifact` y `Enforce validation results`: SUCCESS.
- [x] Artefacto GitHub: `sos-py-ciudadana-debug-8e9bfabaf670e279cfc686c2a227be4a3bc12327`, ID `17923575730`, ZIP de 187.148.876 bytes, no expirado al verificar; retención hasta 2027-01-09 16:40 UTC.
- [x] ZIP descargado e inspeccionado: contiene `flutter-apk/app-debug.apk` y `apk/debug/app-debug.apk`; ambos APK tienen SHA-256 idéntico `5f58567a336367778b945d53808d3a323885713bfb873eb4e157c40105d1ad25`.
- [x] Integridad ZIP comprobada con `unzip -t`: sin errores. APK debug: 171.875.221 bytes.
- [ ] Instalar en un dispositivo Android físico y registrar resultado/evidencia.
- [ ] Ejecutar pruebas físicas controladas: permisos, activación con Vol+/Vol− en primer plano y pantalla bloqueada, proceso en segundo plano, prevención de activaciones accidentales, vibración solo tras ACK y recepción en backend de pruebas.
- [ ] No existe aún hostname HTTPS de backend autorizado/configurado para la prueba E2E; no enviar alertas reales al 911.
- [ ] iOS, inventario integral de flujos ciudadanos y aceptación E2E permanecen pendientes.
- [!] La publicación descargable y la integridad del ZIP están verificadas; la instalación y las pruebas físicas NO están realizadas.

**Medición provisional conservada:** 70 % para la app ciudadana. La publicación descargable ahora está verificada; no se reduce ni se aumenta el porcentaje automáticamente por un único hito. Recalcular solo con una matriz completa de aceptación y evidencias funcionales.



## App policial — identidad visible S.O.S-PY restaurada (2026-12-26)
- [x] Inspeccionados el scaffold policial, la pantalla principal, README, servicios de sesión/API/outbox y pruebas existentes en `integration/orionpy-unified-import`.
- [x] Detectada inconsistencia: `main.dart` y el encabezado del README todavía identificaban el producto como “ORIÓN PY”, contrario al nombre oficial vigente S.O.S-PY.
- [x] Restaurado el texto visible “S.O.S-PY · 911 Policía Nacional del Paraguay” en las pantallas de acceso y operación; README alineado a S.O.S-PY.
- [x] Añadida una guarda en `scripts/verify-police-scaffold.sh` que exige el título S.O.S-PY y rechaza “ORIÓN PY” en la app y su README.
- [ ] Validar la guarda de scaffold y las pruebas Flutter en GitHub Actions tras el commit `5618fd0763296191ecc55fd28fba5a4212405b9e`. Hasta obtener resultado terminal, el cambio está publicado pero NO validado por CI.
- [!] No se modificó la lógica operativa, credenciales, Firebase, identificadores de paquete ni endpoints institucionales. La app policial sigue sin scaffold nativo instalable ni host HTTPS/Firebase institucionales provisionados.


## App policial — inventario del scaffold alineado (2026-12-26)
- [x] Diagnóstico del CI `51996317204`: fallaba antes de Flutter porque el verificador exigía 13 archivos, aunque el árbol versionado contiene 16.
- [x] Confirmado que los tres archivos omitidos por el inventario son `lib/police_api_client.dart`, `lib/police_session.dart` y `pubspec.lock`; son parte del estado real del scaffold y no deben eliminarse.
- [x] Actualizado `scripts/verify-police-scaffold.sh` para exigir los 16 archivos y mantener la comprobación de inventario exacto.
- [x] CI 51997078128 (Police scaffold validation, commit c3b8551f0dfa93f225a51403bdfefd3daddc54b0) terminó success; job inventory-and-shell y sus pasos finalizaron correctamente.
- [!] No se eliminó ni sobrescribió código funcional; no se modificaron credenciales, endpoints ni configuración institucional.


## Contrato REST/Socket.IO de la app policial — contraste con backend (2026-12-26)
- [x] Contrastados los métodos y rutas usados por mobile/police_response_app/lib/main.dart con dashboard/emergency-dashboard-master/server.js, mobile_auth.js, database.js y location_quality.js.
- [x] REST confirmado: GET /api/police/mobile/me devuelve unit{id, unitCode, department, status}; la app lee esos campos.
- [x] REST confirmado: GET /api/police/mobile/assignments devuelve assignments[] con id, emergency_id, status, activated_at, emergency_status, latitude, longitude, accuracy, address, location_quality y location_captured_at; coincide con los campos que consume la pantalla.
- [x] REST confirmado: POST /api/police/mobile/device-token acepta {fcmToken, platform}, con plataforma android|ios.
- [x] REST confirmado: POST /api/police/mobile/assignments/:id/ack confirma recepción; el outbox añade clientEventId y el backend valida su formato.
- [x] REST confirmado: PATCH /api/police/mobile/assignments/:id/status acepta status=en_route|on_scene; el backend aplica transición de estado y rechaza transición inválida con HTTP 409.
- [x] REST confirmado: POST /api/police/mobile/location acepta {location:{latitude, longitude, accuracy, source, capturedAt}}; la ubicación en primer plano y el servicio Android usan esa ruta.
- [x] Tiempo real confirmado: namespace /police, autenticación Socket.IO mediante auth.firebaseIdToken; servidor verifica Firebase ID token y móvil activo. Eventos consumidos: police_connected, police_assignment_created, police_assignment_updated, police_unit_status_updated.
- [!] Brecha funcional comprobada: el contrato móvil actual solo permite confirmar recepción, en_route y on_scene; no existe en este contrato una acción policial de resuelta/completada. La pantalla tampoco ofrece ese botón. No se simulará ni se mapeará on_scene como resolución.
- [!] La app no consulta ni modifica turno/disponibilidad individual; el backend móvil exige agente Firebase vinculado a un móvil activo y expone el estado del móvil, pero no un endpoint móvil específico de turno/guardia.
- [ ] Próxima tarea atómica: revisar el flujo de cierre/resolución ya existente en backend/dashboard y sus reglas de autorización; decidir el contrato correcto antes de añadir una acción de resolución en la app. No inventar endpoint ni transición.


## App policial — cierre condicionado por decisiones institucionales (2026-12-26)
- [x] Revisado el cierre existente: emergency.resolve está autorizado para roles del dashboard; el agente móvil no tiene permiso ni endpoint REST de resolución.
- [x] Confirmado que completar la asignación no equivale a resolver el expediente.
- [x] Bloqueos y decisión requerida registrados en BLOQUEOS.md.
- [!] No implementar cierre policial ni conceder permisos por suposición.
- [!] APK/IPA bloqueados por identificadores y Firebase institucionales ausentes; E2E bloqueado por hostname HTTPS autorizado ausente.
- [ ] Continuar únicamente tareas autónomas hasta recibir los datos/decisión institucionales.


## Cliente REST policial — cobertura de contrato (2026-12-26)

- [x] Añadida suite `test/police_api_client_test.dart` para GET autenticado, POST/PATCH JSON, métodos y rutas no permitidos, errores HTTP, JSON inválido, cambio de UID durante la solicitud y validación del origen HTTPS.
- [ ] CI `Police scaffold validation` del commit de esta iteración debe ejecutar el verificador actualizado y todas las pruebas Flutter; no declarar la suite verificada hasta resultado SUCCESS.
- [ ] La prueba usa Firebase Auth simulado y HTTP simulado; la integración real con Firebase/backend continúa pendiente de configuración institucional y host HTTPS aprobado.


## Identidad de marca en notificaciones policiales — 2026-12-26

- [x] Sustituir las etiquetas heredadas `ORIÓN PY` por `S.O.S-PY` en todas las notificaciones del servicio de patrullaje Android (inicio, seguimiento activo, detenido y reintento).
- [x] Ampliar el verificador para buscar regresiones de marca en todo `mobile/police_response_app`, no solo en `main.dart` y `README.md`.
- [ ] Validar CI Flutter completo del commit; el cambio se considera verificado únicamente con inventario, dependencias y pruebas exitosas.


## Cola offline policial — allowlist de contrato (2026-12-26)
- [x] Implementar allowlist de acciones `POST .../assignments/:id/ack` y `PATCH .../assignments/:id/status`, con estados `en_route` y `on_scene` únicamente.
- [x] Revalidar registros persistidos y bloquear operaciones fuera del contrato sin borrar la cola.
- [!] CI `52003091983` y `52003749184` FAILURE por inserción defectuosa del validador en `police_outbox.dart`; se identificó que el patrón de inserción truncaba el literal y duplicaba estructura.
- [x] Reconstruir el archivo desde la versión limpia y reimplementar la validación de ruta por segmentos y caracteres permitidos, sin regex interpolada; commit `72823e9e2ac0427bcea3391f0dd290c518de4939`.
- [ ] CI `52007412357` debe pasar (verificador + `flutter pub get` + suite completa) antes de marcar la tarea verificada.


## Sesión policial — validación de identidad (2026-12-26)
- [x] CI `52008479077` SUCCESS sobre commit `ddcb6b84635644807fd57af1c743c079d6ae3840`; validada la regla de timestamp GPS futuro junto con la suite anterior.
- [x] Añadida suite `test/police_session_test.dart` para UID ausente/presente, credenciales vacías, token sin sesión y cierre de sesión.
- [x] Inventario del scaffold actualizado de 17 a 18 archivos; no se añaden plataformas, credenciales ni endpoints.
- [ ] CI del nuevo commit debe validar el inventario, dependencias y suite completa antes de cerrar esta tarea.


## CI ciudadana — normalización de cédula (2026-12-27)
- [x] CI policial `52011060184` SUCCESS sobre commit `7929daf837413977421d0b652fc1d215388081da`; verificador, instalación Flutter, dependencias y tests del scaffold completados.
- [x] Añadida normalización compartida de CI para búsqueda en login, detección de duplicados al registrar, almacenamiento de perfil y recuperación de contraseña.
- [x] Añadidas pruebas unitarias para separadores de miles, espacios y entradas ya normalizadas.
- [ ] CI ciudadano pendiente para validar el cambio y la suite completa.
- [ ] Investigar ANR al arranque: se confirmó que `main()` espera Firebase, notificaciones y configuración de servicio de fondo antes de `runApp()`; no cambiar el orden de arranque sin una estrategia que preserve la disponibilidad de Firebase en las pantallas.

- [ ] El run ciudadano `52048240562` fue cancelado y solo apuntaba al commit previo a la corrección de escapes del normalizador; requiere nuevo CI sobre HEAD `0d4b72314f01208777738c2e9f3a8f31c8fbc4d5`.


## App policial — protección de token ante cambio de agente (2026-12-27)

- [x] Añadida prueba determinista: si la identidad cambia mientras Firebase renueva el ID token, `PoliceSession.requireIdToken` debe rechazar el token de la sesión anterior.
- [ ] CI policial run `52050287876`, commit `1908ffc26106f80352f7489fc403ef7cf0568edc`: pendiente de resultado terminal.
- Criterio: ningún token de un agente anterior puede salir de la frontera de sesión tras un cambio de UID durante una operación asíncrona.

## App ciudadana — arranque no bloqueante (2026-12-27)

- [x] Revisado `main.dart`: antes de `runApp()` se esperaban Firebase, SharedPreferences, notificaciones y configuración del servicio foreground; también se iniciaba el controlador de sensores.
- [x] Reordenado el arranque para mostrar la interfaz después de Firebase y almacenamiento, y ejecutar notificaciones, conectividad, servicio foreground, HomeController y FCM después de `runApp()`.
- [x] Aislados los fallos de inicialización de servicios secundarios para que uno no impida intentar los demás.
- [ ] CI ciudadano pendiente para análisis, pruebas y APK debug del commit `658f1e0a4431315659cdaa82d10bc212e0b61e69`.
- [ ] Confirmar ANR real en Tecno Spark Go 1 mediante prueba física/registro Android; este cambio reduce trabajo previo al primer frame, pero no demuestra por sí solo la causa del ANR.
- [ ] Revisar compatibilidad Android anterior/actual/futuro con minSdk efectivo, targetSdk y permisos/servicios por versión; no elevar minSdk sin justificación.
- [ ] Verificar integración con backend/Dashboard desplegado cuando exista host HTTPS aprobado; no confundir conexión ausente con ANR.


## App ciudadana — registro independiente de FCM (2026-12-27)
- [x] Confirmado en el flujo que Firebase Auth y Firestore/local se completan antes de inicializar FCM durante el registro.
- [x] Aislada la inicialización FCM con captura de error: un fallo de permisos/token/notificaciones ya no invalida un registro cuyo perfil quedó guardado.
- [ ] Ejecutar CI ciudadano completo (analyze, tests y APK debug) para commit a014ed97cee57566f8d9ea3fad398dd0e81aade7.
- [ ] Verificar la cuenta existente en Firebase Auth/Firestore antes de cualquier decisión de eliminación o recreación; no borrar datos ni usuario a ciegas.
- [!] Esta corrección no confirma que la cuenta anterior exista ni repara un perfil parcial; requiere comprobación de Firebase y prueba de acceso con el usuario.


## Recuperación de contraseña ciudadana — normalización de correo (2026-12-27)
- [x] Detectado que la recuperación consultaba Firestore con igualdad literal simultánea de CI y correo.
- [x] La búsqueda ahora localiza el perfil por CI normalizada y compara el correo con espacios externos eliminados y minúsculas; no se elimina la validación CI-correo.
- [x] Añadidas pruebas unitarias para normalización del correo.
- [ ] CI ciudadano completo pendiente para la corrección de recuperación y el aislamiento FCM.
- [!] No se ha consultado la base Firebase real del usuario; si no existe perfil o CI/correo no están asociados, requiere reparación/verificación administrativa, no crear otra cuenta a ciegas.



## Integración app policial ↔ backend — identificador de asignación (2026-12-27)
- [x] Comparado el validador de la cola offline con el contrato real de `server.js`: el backend exige `asg_[A-Za-z0-9-]{20,50}` para ACK y cambios de estado.
- [x] Ajustado el cliente offline para aceptar únicamente el mismo formato; las operaciones históricas incompatibles quedan bloqueadas y conservadas, no despachadas ni borradas.
- [x] Actualizadas las pruebas para usar identificadores válidos en los casos positivos y mantener casos inválidos explícitos.
- [ ] CI `Police scaffold validation` del commit de esta tarea debe completar inventario, dependencias y suite Flutter antes de marcarla verificada.


## App policial — reparación del validador de cola offline (2026-12-27)

- [x] Corregir el bloque de validación de ID de asignación que estaba truncado y contenía un fragmento duplicado fuera de la clase, lo que impedía compilar el archivo.
- [x] Mantener el contrato exacto del backend: `asg_` + 20 a 50 caracteres alfanuméricos o guiones, seguido de `/ack` o `/status`.
- [ ] Ejecutar CI Flutter de la app policial sobre el commit `053ef46ffac24819b9d72f9a991e24375a702d66`; no marcar como verificado hasta que análisis y pruebas terminen en SUCCESS.
- [ ] Si CI pasa, continuar con la siguiente incompatibilidad funcional comprobada entre app policial y backend; no entregar APK parcial.


## Validación de asignaciones policiales — 2026-12-27

- [x] Reparación del validador offline: commit `053ef46ffac24819b9d72f9a991e24375a702d66`; CI policial run `52068034394` terminó SUCCESS.
- [x] Detectadas rutas de asignación con ID numérico ficticio en pruebas del cliente REST; reemplazadas por un ID con formato aceptado por el backend.
- [ ] CI policial run `52068338292` para commit `008a06c6bc7349cb0437b890768e46bc711f8fc6` está QUEUED; no declarar la suite validada hasta resultado terminal.
- [ ] Siguiente bloque, tras CI: generar plataformas Android/iOS nativas desde Flutter SDK en un entorno reproducible, revisar manifiestos/entitlements y ejecutar build Android; no incluir Firebase ni host institucional ficticios.


## App policial — bootstrap nativo reproducible en CI (2026-12-27)
- [x] CI anterior 52068338292 SUCCESS para commit 008a06c6bc7349cb0437b890768e46bc711f8fc6.
- [x] El workflow verifica primero el scaffold fuente sin plataformas y luego genera Android/iOS únicamente en el workspace efímero del runner; no modifica ni sobrescribe el árbol versionado.
- [x] Añadir análisis Dart, suite Flutter y build APK debug como validaciones del bootstrap generado.
- [ ] Confirmar el CI de este cambio; si falla, corregir la causa antes de avanzar.
- [ ] Tras validar el bootstrap: revisar manifiesto Android/Info.plist y compatibilidad de plugin/servicio; separar bloqueos institucionales (Firebase, applicationId/bundleId, host HTTPS y firma).
- [!] El APK de CI es artefacto de validación técnica, no entrega operativa ni producto terminado.


## App policial — corrección de análisis tras bootstrap nativo (2026-12-27)
- [x] CI `52068588976`: bootstrap Android/iOS temporal y `flutter pub get` SUCCESS; `flutter analyze` FAIL por campo `_lastRealtimeSignal` sin uso. Tests y build se omitieron por el fallo temprano.
- [x] Eliminar el estado `_lastRealtimeSignal` y las escrituras sin consumidor; los eventos Socket.IO conservan sus acciones funcionales de refresco.
- [ ] CI `52068933847` sobre commit `441fe2bdd55a59bbbc13881d43d632e74fb18fef`: esperar analyze, tests y build APK.
- [ ] Retener artefactos de plataformas generadas para inspeccionar manifiestos, Gradle, Info.plist y configuración de plugins antes de decidir su incorporación.


## App policial — reproducibilidad del toolchain Flutter (2026-12-27)
- [x] Cerrar run `52068933847`: bootstrap Android/iOS temporal y `flutter pub get` SUCCESS; `flutter analyze` FAIL por `deprecated_member_use` en `package:flutter/material.dart` con Flutter stable `3.50.4`.
- [x] Confirmar que tests y build APK no se ejecutaron por el fallo del analyzer.
- [x] Fijar el workflow policial a Flutter `3.41.4` (misma línea reproducible usada por el CI ciudadano) y registrar versiones Flutter/Dart en logs; no cambiar código de UI para ocultar el aviso de una versión móvil del SDK.
- [ ] Validar CI nuevo completo. Solo tras SUCCESS añadir retención de artefactos y revisar los archivos nativos generados.


## App policial — compatibilidad Java/Gradle (2026-12-27)
- [x] Run `52069552090`: bootstrap, `flutter analyze` y 27 tests SUCCESS; build APK FAILURE.
- [x] Diagnóstico del build: Gradle recibió el runtime Java predeterminado del runner (versión reportada por el error como `25.0.5.1`), no se había fijado JDK compatible.
- [x] Añadir `actions/setup-java@v4` con Temurin 17 antes del bootstrap/build, alineado con el CI Android ciudadano.
- [ ] Validar nuevo build. No añadir retención de artefactos hasta obtener analyze + tests + APK SUCCESS.


## App policial — corrección Gradle desugaring (2026-12-27)
- [x] Cerrar run 52070075728 como FAILURE: Java 17, bootstrap, analyze y 27/27 tests SUCCESS; build APK falla en `:app:checkDebugAarMetadata` porque `flutter_local_notifications` requiere core library desugaring.
- [x] Corregir el bootstrap para habilitar core library desugaring y añadir `com.android.tools:desugar_jdk_libs:2.1.4` en el Gradle Android generado (Kotlin DSL o Groovy); abortar si la plantilla no contiene los bloques esperados.
- [ ] Ejecutar CI completo sobre este cambio; solo tras SUCCESS añadir retención temporal y descargar Android/iOS para inspección. No incorporar plataformas aún.


## App policial — plantilla Kotlin DSL sin bloque dependencies (2026-12-27)
- [x] Cerrar CI `52075469905`: bootstrap generó Android/iOS, pero falló antes de dependencias porque la plantilla Android de Flutter 3.41.4 no contiene un bloque `dependencies` en `android/app/build.gradle.kts`.
- [x] Ajustar el bootstrap: insertar la dependencia de desugaring en un bloque existente o crear el bloque Kotlin DSL al final del archivo si la plantilla lo omite; conservar la activación de core library desugaring.
- [ ] Confirmar CI completo (analyze, 27+ tests y APK debug). Solo tras SUCCESS añadir retención temporal y descargar para inspección; no incorporar plataformas todavía.


## App policial — conflicto de manifiesto Android (2026-12-27)
- [x] Cerrar CI `52164450612`: bootstrap, `flutter analyze` y 27/27 tests SUCCESS; build APK FAILURE por conflicto `android:exported` del servicio `flutter_background_service`.
- [x] Ajustar el servicio declarado por S.O.S-PY con `tools:replace="android:exported"`, manteniendo `exported=false` y `stopWithTask=false`; declarar el namespace `tools` en el manifiesto raíz generado.
- [ ] Validar nuevo CI completo y confirmar APK debug. Solo tras SUCCESS retener y descargar Android/iOS para inspección; no incorporar plataformas hasta revisión.

## App policial — retención e inspección de plataformas nativas (2026-12-28)

- [x] CI `52170340336` cerrado como SUCCESS: bootstrap Android/iOS, `flutter analyze`, suite Flutter y build APK debug aprobados.
- [x] Añadida retención de siete días para Android, iOS y APK únicamente si todos los pasos anteriores terminan correctamente.
- [ ] Nuevo CI del commit `23a3bae35cd1d261b9c327598c7e8611a6a16932`: confirmar ejecución y descarga del artefacto `police-native-platforms-review`.
- [ ] Inspeccionar AndroidManifest, Gradle, permisos, servicio background, Info.plist, proyecto Xcode, entitlements y configuración de plugins antes de incorporar plataformas al árbol fuente.
- [!] APK generado es validación técnica; no es build institucional listo para producción.
\n\n## App policial — inspección del artefacto nativo y porcentaje (2026-12-28)\n\n- [x] CI `52388879958` cerrado como SUCCESS: bootstrap Android/iOS, `flutter analyze`, 27 pruebas Flutter y build APK debug completados; paso de retención de artefacto también SUCCESS.\n- [x] Descargado artefacto `police-native-platforms-review` (ID `18089248440`, 80.665.007 bytes; SHA-256 reportado por GitHub `ec236bdff27650fd965d6295eef464914df91bed799c6228ac15366068a3ad39`). Incluye Android, iOS y `build/app/outputs/flutter-apk/app-debug.apk` (158.096.823 bytes).\n- [x] Inspeccionados AndroidManifest, Gradle, MainActivity, Info.plist, proyecto Xcode y AppDelegate. Android declara permisos de ubicación, servicio foreground `exported=false`, notificaciones, wake lock y `allowBackup=false`; desugaring habilitado. APK debug se generó.\n- [x] Verificado que iOS es scaffold generado: Bundle ID `py.sospy.sospyPoliceResponse` no aprobado, sin entitlements ni Podfile dentro del artefacto; Info.plist declara modos location/remote-notification, pero no demuestra seguimiento iOS, APNs ni build IPA.\n- [x] El bootstrap fija `py.sospy.sospy_police_response` para Android, por lo que los identificadores Android/iOS no están unificados y siguen siendo provisionales; no incorporar estos scaffolds al árbol fuente hasta decisión institucional.\n- [x] Porcentaje actualizado de desarrollo de software de la app policial: **70 % estimado**. Incluye código funcional presente, contratos REST/Socket, sesión/configuración segura, outbox, GPS Android, plataformas y validación automatizada. No equivale a 70 % de preparación operativa.\n- [ ] Próximo: completar la siguiente integración autónoma con contrato backend real y pruebas, sin inventar endpoint para completar/resolver emergencia.\n- [!] Preparación operativa institucional: NO habilitada. Faltan Firebase policial y archivos oficiales, host HTTPS autorizado, IDs de paquete/bundle aprobados, APNs, firma/release, decisión de permisos/roles y pruebas controladas en dispositivos.\n

## App policial — arranque controlado sin configuración Firebase (2026-12-29)
- [x] Detectado que `main()` ejecutaba `Firebase.initializeApp()` antes de `runApp()` sin captura; el artefacto CI no contiene configuración Firebase policial oficial.
- [x] Implementada pantalla fail-closed de configuración institucional pendiente: la app puede abrir para inspección visual sin inventar credenciales y sin habilitar login/operación.
- [x] El fallo de inicialización del servicio background ya no bloquea el renderizado inicial; se registra para diagnóstico y no se declara GPS disponible.
- [x] Añadida prueba widget que verifica mensaje de bloqueo y ausencia de campos de login cuando Firebase no está configurado.
- [ ] CI policial posterior a los cambios debe aprobar analyzer, pruebas y APK debug antes de considerar validada esta corrección.
- [!] La APK de este CI permitiría solo prueba de apertura/pantalla de bloqueo; para login y pruebas funcionales siguen faltando Firebase policial oficial y host HTTPS autorizado.


## Corrección CI app policial — 2026-12-29
- [x] Run `52538420151` identificó un único error de análisis: `TextField` no estaba importado en `test/police_server_config_test.dart`.
- [x] Añadido `package:flutter/material.dart` al test para resolver el símbolo del widget.
- [ ] Ejecutar CI posterior al commit `1330b71812b015e6a3475ea02b835db52d9de641`; analyze, tests y APK aún no están verificados.


## Auditoría técnica del registro ciudadano y preparación E2E demo — 2026-12-29

**Estado:** auditoría estática completada; no se modificó código ni se probó contra Firebase desplegado.

### Hallazgos confirmados en el código
- El registro consulta primero `users` en Firestore por `dni`. Si esa lectura falla por reglas, red o configuración, la ejecución se detiene antes de crear Firebase Auth.
- Después crea la cuenta en Firebase Auth y escribe el perfil en `users/{uid}`. Si la escritura Firestore falla, la cuenta Auth ya existe pero el formulario muestra error: queda una cuenta huérfana y el reintento puede responder `email-already-in-use`.
- El registro local no activa el modo demo. `StorageService.isSimulationMode` existe, pero el flujo de registro/autenticación no lo consulta. `firebaseEnabled=false` tampoco evita las llamadas a Firebase Auth/Firestore.
- La pantalla de login pide CI; el servicio resuelve el correo mediante una consulta Firestore. Si esa consulta falla, intenta el correo legacy `<CI>@panicbutton.com`, que no corresponde necesariamente al correo introducido al registrarse.
- La validación de email de la pantalla limita el TLD a 2–4 caracteres; direcciones válidas con TLD más largo pueden ser rechazadas.
- La recuperación depende de consulta Firestore CI+email y de la Callable `sendCustomPasswordReset`. La Cloud Function contiene fallback `re_placeholder` y remitente de prueba `onboarding@resend.dev`; no hay evidencia de secreto/remitente de producción configurado.
- La inicialización Firebase en `main.dart` captura errores, pero servicios posteriores siguen accediendo a Firebase; no existe un arranque demo autónomo probado.

### Evidencia faltante / límites
- No se encontró archivo de reglas Firestore versionado en el árbol de esta rama; las reglas realmente desplegadas deben inspeccionarse en Firebase Console.
- No se ejecutó alta real, ni se dispone de logs de Firebase para identificar cuál de las causas explica el fallo observado en el dispositivo.
- La integración E2E ciudadano → backend → app policial → dashboard aún requiere entorno de pruebas aislado, identidad Firebase de prueba, backend HTTPS de pruebas y configuración de la app policial. No se conectará a 911 real.
- El backend ya contiene namespace móvil autenticado por Firebase, persistencia del evento `emergency_activated`, ACK correlacionado y notificación al dashboard. La app policial usa contratos autenticados distintos para recibir asignaciones; la ruta completa de asignación debe validarse en una prueba integrada, no inferirse de los tests unitarios.

### Decisión
No aplicar todavía una corrección funcional. La primera corrección debe aislar el alta de cuenta y garantizar un resultado coherente cuando falla la persistencia del perfil. Antes de ello, confirmar reglas Firebase desplegadas y definir entorno demo aislado. Mantener una corrección y una validación por iteración.


### Flujo E2E verificado estáticamente — precisión del despacho
- La app ciudadana transmite `emergency_activated` por Socket.IO `/mobile`; el backend verifica UID del Firebase ID token, persiste SQLite y devuelve ACK correlacionado.
- El backend publica `emergency_activated` al namespace `/dashboard`; el dashboard escucha ese evento. La visualización no equivale a asignación policial.
- La app policial consulta `GET /api/police/mobile/assignments` y requiere agente Firebase autenticado vinculado a una unidad.
- La asignación de una emergencia a una unidad se realiza mediante `POST /api/emergencies/:id/assign-unit`, autorizado para un usuario del dashboard. Por tanto, el flujo actual es ciudadano → backend → dashboard → despacho de unidad → app policial; no se encontró asignación automática al activar el SOS.
- La app policial solo puede recibir asignaciones reales de prueba cuando existen Firebase de pruebas, agente/unidad sembrados en la base de datos y backend HTTPS permitido por su allowlist.


## Primera iteración — autenticación ciudadana local de demostración (2026-12-29)

**Estado: implementada en rama; CI en ejecución, aún no verificada.**

- Se añadió `DemoCitizenAuthService`: alta local con CI/correo únicos, login por CI o correo, cierre de sesión y restauración persistente.
- Las cuentas se guardan en SharedPreferences; la contraseña no se guarda en texto plano: se deriva con salt aleatorio y HMAC-SHA256 iterado.
- `AuthService` enruta registro/login/logout al servicio local cuando `StorageService.isSimulationMode` está activado. En esa ruta no se consulta Firebase Auth ni Firestore y no se inicializan FCM ni conectividad.
- El arranque runtime ciudadano se detiene antes de servicios de red, sensores y fondo en modo demo.
- Se añadieron pruebas automatizadas de persistencia, login por CI/correo, duplicados, contraseña incorrecta y ausencia de contraseña en claro.
- Limitación de esta iteración: falta un control visible para activar el modo demo en la interfaz y completar el aislamiento de acciones SOS dentro de las pantallas operativas. No se declara APK demo lista.
- CI run `52543779049` está en ejecución; el cierre depende de analyze, tests y build APK.


## Segunda iteración — entrada visible al modo demo ciudadano (2026-12-29)

**Estado: implementada en rama; pendiente CI.**

- La pantalla de acceso ahora permite activar/desactivar explícitamente el modo demostración.
- Al activar, muestra una advertencia visible de uso exclusivo de datos ficticios.
- El registro indica que la cédula es ficticia y no se consulta contra bases oficiales.
- En modo demo, recuperación por correo queda desactivada y el login no inicia el servicio de fondo SOS.
- La salida del modo demo cierra la sesión demo y limpia el perfil local antes de volver al modo institucional.
- Requisito de aceptación global antes de entregar APKs/dashboard: registro de cédula, captura de documento, selfie con mapeo facial y prueba de vida, huella de voz asociada al mismo expediente; y simulación E2E aislada ciudadano → dashboard → app policial con confirmación y cambios de estado. Ningún flujo de demo puede contactar al 911 ni transmitir a infraestructura institucional.
- Estos requisitos son criterios de entrega, no se declaran implementados por esta iteración.


## Corte de verificación — demo ciudadana y auditoría de acceso policial (2026-12-29)

- Rama comprobada: integration/orionpy-unified-import, HEAD 32d8510deaf92ab4604724b71c08ed4bcf5e27e4; main no se modificó.
- App ciudadana: existe acceso visible a MODO DEMOSTRACIÓN, registro local ficticio, login por CI/correo, logout y pruebas unitarias del servicio demo.
- CI ciudadano run 52544617470 (commit 503b28ed7cd6da8767f7a3d39626f5bbc1032ee3) terminó SUCCESS: analyze, tests, build APK debug y publicación de artifact. El artifact no se considera entregado ni inspeccionado todavía. Run anterior 52543779049 terminó CANCELLED; no se usa como evidencia de éxito.
- Auditoría app policial: main.dart bloquea el acceso si Firebase no inicializa; PoliceLogin exige host HTTPS autorizado y Firebase Auth. No hay ruta demo local, alta ficticia ni operaciones simuladas. La APK de validación previa no satisface el requisito de demo autónoma.
- Siguiente tarea atómica: diseñar e implementar el punto de entrada de demo policial, aislado de Firebase, FCM, Socket.IO, GPS y endpoints reales, con pruebas de autenticación local ficticia. No habilitar cuentas demo para despacho real.
- Pendiente después: demo SOS ciudadano, backend/dashboard de simulación, asignación y estados policiales, E2E aislado, expediente ficticio con cédula/documento/selfie/prueba de vida/voz, inspección de APKs y entrega.


## Acceso policial demo local — 2026-12-29

- [x] Separar el arranque: abrir S.O.S-PY no inicializa Firebase, FCM, GPS ni Socket.IO.
- [x] Agregar selector entre MODO DEMOSTRACIÓN y ACCESO INSTITUCIONAL; Firebase y seguimiento se inicializan únicamente al elegir el acceso institucional.
- [x] Crear servicio de cuenta demo local con almacenamiento seguro del dispositivo, código DEMO-, correo @demo.invalid, validación de contraseña, login por código/correo y logout.
- [x] Crear pantallas de registro, ingreso y panel local demo. La pantalla declara que todavía no hay asignaciones ni despacho; no simula que recibió una emergencia.
- [x] Agregar pruebas unitarias del servicio y pruebas widget de entrada/aislamiento.
- [x] Ajustar el validador del scaffold: conserva los 18 archivos originales requeridos y permite archivos nuevos únicamente en lib/ y test/.
- [ ] CI run 52552581322 (commit de validación 874adb9784b1679e4c8b02fe62bb3a2f808734af): scaffold PASS, dependencias PASS, flutter analyze PASS y flutter test PASS. Build Android debug sigue en ejecución al último chequeo; el artefacto no está disponible y no se declara APK compilada en este corte., commit 874adb9784b1679e4c8b02fe62bb3a2f808734af. Run anterior 52552322282 tuvo analyze SUCCESS y 35 tests SUCCESS, pero 1 test preexistente falló por una expectativa textual desactualizada; se actualizó esa aserción y se lanzó nueva ejecución.
- [ ] Inspeccionar resultado de analyze/tests/build Android del run final antes de cerrar la tarea.
- Límite deliberado: la contraseña se almacena como digest con sal en el almacenamiento seguro y solo para identidades ficticias demo. No reutilizar este mecanismo para autenticación de producción; producción seguirá usando Firebase institucional.


## Operaciones policiales demo locales — 2026-12-29

- [x] La validación CI del acceso policial demo quedó SUCCESS en run 52553138150, commit 4d6e9da965e8d2eab11622d54d80cf7e7e935ba3: scaffold, dependencias, analyze, tests, build APK debug y carga del artefacto.
- [x] Se añadió una máquina de estados local con asignación ficticia y transiciones estrictas: asignada → aceptada → en camino → en escena.
- [x] La pantalla policial demo muestra la asignación ficticia y habilita únicamente la siguiente transición permitida.
- [x] La simulación no usa ni invoca backend, Dashboard, Firebase, FCM, GPS o Socket.IO; no representa recepción real de despacho.
- [ ] Ejecutar CI sobre la nueva implementación y corregir cualquier fallo antes de avanzar.
- [ ] Después, diseñar el contrato y entorno aislado compartido ciudadano/backend/Dashboard/policía; no reutilizar el escenario local como si fuese integración de red.


## App policial demo — CI de operaciones locales aprobado (2026-12-29)
- Workflow run 52555218102 terminó SUCCESS para el commit 1ff13e9a5f1cff6f26c2e9ffebf85d34d1b4dfc0.
- Scaffold original, bootstrap Android/iOS en workspace CI, resolución de dependencias, flutter analyze, suite flutter test y build Android debug APK: SUCCESS.
- Artifact publicado: police-native-platforms-review (ID 18159007603), 80.686.803 bytes, SHA-256 3291c21fc966bda49e87efa7f1026c549bfd83508736aaf128ed4ded97025c2e; expiración 2027-01-05.
- Esto valida compilación Android debug y operaciones demo locales cubiertas por tests; no valida Firebase policial, servidor institucional, despacho real, GPS/FCM, iOS compilado ni flujo E2E ciudadano→Dashboard→policía.
- El artefacto es de validación debug, no release firmada ni entregable para operación.


## Prueba de persistencia del despacho ciudadano→policía — 2026-12-29
- Se añadió `dashboard/emergency-dashboard-master/tests/dispatch_persistence.integration.test.js` con base SQLite temporal y datos ficticios: persistencia de SOS, lectura tipo Dashboard, alta/vinculación de unidad, asignación, bandeja policial, ACK auditado, transiciones `en_route` y `on_scene`, rechazo de regresión y lectura final del Dashboard.
- Se añadió el comando `npm run test:dispatch-integration` y se incorporó al workflow `.github/workflows/backend-dependencies.yml`, incluyendo path trigger y `node --check`.
- Primer CI con la nueva prueba: run 52557114476 FAILURE en una aserción de test, no en la base ni en las transiciones. La prueba leyó `event.type`, pero el contrato real de `getEmergencyEvents` devuelve `event.event_type`. Se corrigió la aserción en commit 88ca255f007abb32e7c238e9c79d89c3e3259b7f.
- Segundo CI para la corrección: run 52557316806 en curso al registrar esta nota. No marcar la prueba como verificada hasta que este run confirme SUCCESS.
- Alcance exacto: integración de persistencia SQLite entre operaciones de emergencia, asignación policial y estados. Aún NO prueba HTTP/Socket.IO real, autenticación Firebase real, FCM, ni las pantallas móviles; la E2E de extremo a extremo sigue pendiente.
- Sin despliegue, sin contacto con 911 real, sin cambios en `main`.

- [x] CI final run 52557316806 SUCCESS (commit de la prueba 88ca255f007abb32e7c238e9c79d89c3e3259b7f): `npm ci`, verificación SockJS, Firebase Admin 13.10.0, sintaxis JS, persistencia SQLite cierre/reapertura, nueva prueba de despacho persistente y contrato de mensajes móviles: SUCCESS.
- [x] La aserción corregida usa `event.event_type`, campo real del contrato SQLite. La primera ejecución fallida se conserva como evidencia del defecto de test detectado y corregido.
- [ ] Próximo alcance: prueba de integración HTTP/Socket.IO del servidor real con identidad Firebase de prueba/emulador y aislamiento total; no confundir la prueba SQLite ya aprobada con E2E de red.


## Validación HTTP real del Dashboard — 2026-12-29
- [x] Añadida `tests/dashboard_http_dispatch.integration.test.js`: crea SQLite temporal, inicia `server.js` real en loopback, verifica rechazo HTTP 401 sin sesión, autentica administrador de prueba, asigna una unidad por `POST /api/emergencies/:id/assign-unit` y comprueba la asignación mediante `GET /api/emergencies/:id/units`.
- [x] Añadido comando `npm run test:dashboard-http` y paso dedicado al workflow `.github/workflows/backend-dependencies.yml`.
- [x] GitHub Actions run `52558703064`, commit `d199966b188ef42452880bac1ef411db12dd0c39`: SUCCESS. Instalación reproducible, sintaxis, persistencia SQLite, prueba de despacho persistente, nueva prueba HTTP autenticada, contrato móvil y pasos de auditoría de dependencias: SUCCESS.
- [x] La prueba HTTP usa solo loopback y datos/credenciales ficticios; no contacta Firebase, FCM, dispositivos ni servidor institucional.
- [ ] Sigue pendiente la integración real de red del canal ciudadano Socket.IO `/mobile`, autenticación Firebase de prueba/emulador y canal policial `/police`; no declarar E2E completa. El backend aún no tiene un seam de inyección para el verificador Firebase, por lo que el próximo paso es diseñar una inyección exclusiva de pruebas, fail-closed y sin alterar la verificación productiva.
- [ ] Aún no se ha probado el flujo desde las APK ni la recepción en pantallas móviles.
- Sin cambios en `main`, sin despliegue y sin tráfico al 911 real.

## Autenticación Socket.IO móvil/policial — 2026-12-29
- [x] Extraído `socket_auth.js` con middlewares reutilizables `createMobileSocketAuthMiddleware` y `createPoliceSocketAuthMiddleware`. Las dependencias de verificación Firebase y resolución de unidad se inyectan explícitamente; no se lee ninguna variable de entorno para aceptar tokens de prueba.
- [x] `server.js` usa esos mismos middlewares con `createFirebaseTokenVerifier()` productivo y la consulta SQLite real `db.getPoliceUnitForAgent(uid)`. No hay bypass ni modo test de autenticación en el servidor productivo.
- [x] Añadida `tests/socket_auth.integration.test.js`: levanta un Socket.IO efímero en loopback y prueba aceptación de identidad móvil, rechazo de token móvil ausente/inválido, aceptación de agente con unidad activa y rechazo de unidad `out_of_service`. El verificador ficticio solo vive en el proceso del test.
- [x] Comando `npm run test:socket-auth` y workflow CI actualizado con paths, `node --check` y ejecución del test.
- [x] CI run `52559436580`, commit `4d362964a33269aaeee0c7f1b09d83b773f30b83`: SUCCESS. Instalación, sintaxis, SQLite, despacho persistente, HTTP Dashboard, Socket.IO auth mobile/police, contrato móvil y ambos pasos de auditoría: SUCCESS.
- [ ] Alcance aún limitado a los middlewares reales reutilizados por el servidor; el test usa un Socket.IO aislado, no arranca `server.js` con Firebase Auth Emulator ni simula el envío completo `emergency_activated` por el namespace `/mobile` y recepción de asignación por `/police`.
- [ ] Próximo paso: harness de integración que arranque el servidor real y conecte clientes Socket.IO con identidad de prueba respaldada por Firebase Auth Emulator o un seam de verificación estrictamente inyectado al proceso de pruebas, fail-closed y sin configuración accesible en producción.
- No se conectó Firebase real, FCM, dispositivos ni servidor institucional; no hubo despliegue ni cambios en `main`.

## E2E real del servidor: ciudadano → Dashboard → unidad policial — 2026-12-30
- [x] Añadido `tests/server_socket_e2e.integration.test.js`: inicia el `server.js` real como proceso hijo, en loopback y con SQLite temporal; no sustituye el servidor por mocks.
- [x] La autenticación Firebase de prueba se inyecta únicamente mediante `--require tests/server_firebase_verifier_preload.js` en ese proceso hijo. El preload intercepta la importación del verificador solo desde `server.js`; no hay env flag, endpoint ni bypass activable en producción. Tokens ficticios expiran a una hora para evitar overflow del temporizador de expiración Socket.IO.
- [x] Prueba completa: cliente ciudadano se autentica en `/mobile` y envía `emergency_activated`; el servidor persiste SOS en SQLite y emite `emergency_activated` al Dashboard autenticado; Dashboard asigna unidad por el endpoint HTTP real; agente autenticado en `/police` recibe `police_assignment_created`; agente confirma ACK y actualiza `en_route` y `on_scene` mediante endpoints móviles reales; Dashboard consulta y ve `on_scene`; al detener el servidor se reabre SQLite y se verifican emergencia, asignación y cronología persistidas.
- [x] Corregido bug real en `server.js`: la respuesta de `assignPoliceUnit` contiene `id` de la unidad y `assignmentId` de la asignación. El endpoint priorizaba `assignment.id`, enviando el ID de unidad al sanitizador Socket.IO; ahora prioriza `assignment.assignmentId` y el evento policial pasa la allowlist.
- [x] Añadida aserción del test contra `sanitizePoliceRealtimeEvent` para el payload de asignación y ejecución CI.
- [x] CI run `52691153641`, commit `508fd73b0e7db26a369400faccc641e0c81cb687`: SUCCESS. `npm ci`, versiones, sintaxis, SQLite, despacho persistente, HTTP Dashboard, autenticación Socket.IO, E2E real, contrato móvil y ambas auditorías completaron correctamente.
- [ ] El E2E valida servidor, API, Socket.IO y persistencia con datos/identidades ficticias; no prueba APK en dispositivos, Firebase Auth real, FCM, GPS real, UI del Dashboard en navegador ni despliegue institucional.
- No se usó Firebase productivo, FCM ni 911 real; no se desplegó; `main` no fue modificada.

- Actualización de validación: tras ajustar los callbacks del test para que respeten `Future<void>`/`void`, el commit final de código es `eca2a244f5a6309a15fe3d8ab75dfca1d669aead`. CI `52691979594` está **pending** para ese commit; los runs previos de commits intermedios fueron cancelados por los nuevos pushes y no cuentan como validación.


## Recuperación local de cuenta demo — 2026-12-30
- [x] Añadido restablecimiento local de contraseña para cuentas ficticias, validando coincidencia CI+correo, nueva contraseña mínima de seis caracteres, salt aleatorio y hash derivado; invalida la sesión actual.
- [x] Añadidas pruebas de recuperación correcta y rechazo de CI/correo no coincidentes.
- [ ] Pendiente CI Flutter y conexión de esta operación con la pantalla de login; no está disponible aún desde la interfaz.
- Límite: CI+correo es una comprobación de demo, no verificación de identidad adecuada para cuentas reales.


## Corrección recuperación demo — 2026-12-30
- [x] Run `52696359021` finalizó FAILURE; los logs identificaron una inserción corrupta de `resetPassword()` dentro de la clase `DemoCitizenAuthService`, con código de `currentProfile()`/ `signOut()` intercalado en la expresión de validación.
- [x] Se reconstruyó la estructura del método de recuperación y se mantuvieron sus validaciones CI/correo, cambio de salt/hash y cierre de sesión anterior.
- [ ] Pendiente CI posterior al arreglo: `flutter analyze`, `flutter test`, compilación Android y publicación/inspección del artefacto APK. No conectar todavía la recuperación a la pantalla de login.


## Validación de recuperación demo — 2026-12-30 (iteración siguiente)
- [x] Run `52697206769`: análisis SUCCESS, compilación Android SUCCESS y publicación del artefacto SUCCESS; tests FAILURE (40 pasaron, 1 falló).
- [x] Se identificó que el test esperaba incorrectamente que la contraseña original dejara de funcionar tras rechazar una recuperación con CI/correo no coincidentes. La expectativa correcta es conservar la contraseña original y rechazar la nueva.
- [x] Corregida únicamente la prueba para verificar ambos comportamientos.
- [ ] Pendiente nuevo CI: análisis, 41 pruebas, compilación APK, publicación y validación final. No conectar recuperación a la UI hasta que todo esté SUCCESS.


## Dashboard web CI — diagnóstico y corrección (2026-12-30)
- [x] Run `52784933845`: Node `24.12.0`, reconciliación temporal del lockfile y `npm ci` SUCCESS.
- [x] El test no llegó a ejecutar aserciones: Jest intentó interpretar `react-leaflet` ESM (`export`) al importar el Dashboard completo desde el test de login.
- [x] `App.test.tsx` ahora aísla `EmergencyDashboard` mediante mock; el test se limita a verificar la pantalla de login y no altera el mapa productivo.
- [ ] Repetir CI; solo si tests pasan se ejecutará build de producción.
- [ ] Lockfile reconciliado disponible como artifact `18256045817`, pendiente de incorporar de forma revisada al repositorio.


## Dashboard CI — compatibilidad de jsdom (2026-12-30)
- [x] Run `52785560588`: lockfile reconciliation y `npm ci` SUCCESS; el test carga la aplicación tras aislar el mapa.
- [x] Error real restante: `window.matchMedia is not a function` al inicializar `ThemeContext` en jsdom.
- [x] `src/setupTests.ts` ahora aporta un mock mínimo de `matchMedia`; no cambia el código de producción.
- [ ] Reejecutar CI y confirmar test + build.


## Dashboard — corrección de compatibilidad matchMedia (2026-12-30)
- [x] Run `52786046100` confirmó que `ThemeContext` accedía a `.matches` sobre un `window.matchMedia()` inexistente en el entorno Jest, pese al setup de prueba.
- [x] Corrección defensiva en `src/contexts/ThemeContext.tsx`: si `matchMedia` no existe, se usa tema claro como fallback; los navegadores compatibles mantienen su preferencia del sistema.
- [ ] Pendiente CI nuevo para confirmar tests y build. No marcar Dashboard web como verificado hasta resultado terminal SUCCESS.


## Dashboard web — corrección defensiva de matchMedia (2026-12-30)
- [x] CI `52787096280` confirmó `npm ci` SUCCESS y publicación del lockfile temporal como artifact `18255557360`; el test de login falló todavía al leer `.matches` de un resultado `matchMedia` indefinido. El build no se ejecutó.
- [x] Commit `abebe5a2d58bc45df112240215a789b9107f058c`: `ThemeContext` ahora valida también el objeto devuelto por `matchMedia` mediante optional chaining y usa tema claro si el resultado no existe.
- [ ] Ejecutar CI de nuevo y exigir tests + build SUCCESS antes de marcar Dashboard web verificado.
- [ ] Si pasa, revisar el artifact lockfile e incorporarlo al repositorio en una tarea separada.

## Iteración Dashboard CI — 2026-12-30
- [x] Corregido el primer aviso de dependencias de `useEffect` en `AnalyticsDashboard.tsx`: el efecto ahora declara `timeRange` y `emergencies` como entradas; se documenta la excepción ESLint porque `loadAnalyticsData` no está memoizada y cambia de identidad en cada render.
- [ ] Validar el cambio con el workflow de Dashboard. No avanzar a la siguiente advertencia hasta obtener resultado del CI.

## Iteración Dashboard CI — continuación 2026-12-30
- [x] Corregido un aviso adicional de `react-hooks/exhaustive-deps` en `AuditLogs.tsx`: `applyFilters` ahora es estable con `useCallback` y el efecto depende de esa función.
- [ ] Esperar CI del commit `dea161f21c481ce9a883847f26d7c279ca965874` antes de abordar otro aviso.


## Iteración Dashboard CI — BackupManager (2026-12-30)
- [x] Run `52794776823`: `npm ci` y tests Jest SUCCESS; build FAILURE por advertencias ESLint.
- [x] Primera advertencia restante corregida en `BackupManager.tsx`: `load` ahora usa `useCallback([])` y el efecto declara `[load]`; las llamadas manuales a `load` reutilizan la misma función estable.
- [ ] Esperar CI del commit `ae619a944efdf3162dce50cb76357e611f047f69`; no corregir otra advertencia hasta validar este cambio.


## Iteración Dashboard CI — EmergencyDashboard (2026-12-30)
- [x] Run `52795186740`: instalación `npm ci` y tests Jest SUCCESS; build FAILURE por advertencias ESLint.
- [x] Primera advertencia del siguiente componente corregida en `EmergencyDashboard.tsx`: eliminados el import `EmergencyMap`, el estado `selectedEmergency` y el callback `handleEmergencySelect`, todos sin uso en el JSX actual.
- [ ] Esperar CI del commit `af1e8dedab53efd26351634b4f8f0f5b13f91359`; no abordar avisos de otros componentes hasta validar esta iteración.


## Iteración Dashboard CI — EmergencyDetailsModal (2026-12-30)
- [x] Run `52795512664`: `npm ci` y tests Jest SUCCESS; build FAILURE por advertencias ESLint.
- [x] Corregido el primer archivo señalado (`EmergencyDetailsModal.tsx`): permisos derivados de `currentUserRole`, efectos dependientes de `canManageDispatch`/rol y eliminación de `getStatusColor` sin uso.
- [ ] Validar el commit `76f445f0f043dd42ce4c220b88ce9152f0620a92` con CI completo antes de abordar otro componente.


## Iteración Dashboard CI — EmergencyHistory (2026-12-30)
- [x] Run `52795987202` terminó FAILURE: `npm ci` y Jest SUCCESS; el build falló por avisos ESLint.
- [x] Primer archivo señalado en el siguiente bloque del log: `EmergencyHistory.tsx`. Se retiraron `getThemeColors` y `getStatusIcon` sin uso; `applyFilters` se estabilizó con `useCallback([allEmergencies, filters])` y el efecto depende de `[applyFilters]`.
- [x] El efecto se ubicó después de la declaración del callback para evitar una referencia temporal antes de inicializarlo.
- [ ] Validar el commit de esta corrección con Dashboard CI; no abordar `EmergencyMap.tsx` ni otros componentes hasta resultado terminal.


## Iteración Dashboard CI — EmergencyMap (2026-12-30)
- [x] Run `52797988157`: `npm ci` y Jest SUCCESS; build FAILURE por avisos ESLint.
- [x] Primer componente del bloque siguiente: `EmergencyMap.tsx`. Se añadió `setLockedClusterId` a dependencias de `MapController`; se eliminó estado local de emergencia que no se consumía, manteniendo `onEmergencySelect`; centro/zoom iniciales pasaron a constantes; se retiraron helpers/imports sin uso; se eliminó dependencia innecesaria de `isDarkMode` del memo de iconos de cluster y se añadió `mapRef` a las dependencias de sincronización.
- [ ] Verificar CI del commit `5c31c15967ea8dbcf7ddc2399be5fa80032d91dd`. La consulta inicial de runs por commit no devolvió una ejecución; comprobar si el workflow se disparó antes de declarar validación.
- [ ] No corregir `LiveEmergencyDisplay.tsx`, `Login.tsx`, `NotificationBell.tsx` ni `Toast.tsx` hasta validar esta iteración.


## Control de ejecución Dashboard CI (2026-12-30)
Se añadió `concurrency` por workflow/rama con `cancel-in-progress: true` y `timeout-minutes: 15` al job `dashboard-web`. El nuevo commit debe disparar CI y cancelar la ejecución anterior de la misma rama cuando el nuevo run entre en ejecución. La compilación no se considera validada hasta obtener un resultado terminal SUCCESS.


## Iteración Dashboard CI — LiveEmergencyDisplay (2026-12-30)
Iteración Dashboard CI — LiveEmergencyDisplay (2026-12-30): se retiraron referencias sin uso (`useRef`, `lastReminderTimeRef` y `onViewHistory` del destructuring), conservando la prop pública. Commit de código: `6ce07dc312ee3993c2088fbf0d8b081b9540873a`. Pendiente CI.


## Corrección conjunta de bloqueadores ESLint del Dashboard (2026-12-30)
- [x] Revisado el run `52822928908`: `npm ci` y Jest SUCCESS; build FAILURE exclusivamente por ESLint en `LiveEmergencyDisplay.tsx`, `Login.tsx`, `NotificationBell.tsx` y `Toast.tsx`.
- [x] `LiveEmergencyDisplay.tsx`: retirados import/helpers sin uso; el efecto de suscripción ahora declara las dependencias capturadas para evitar cierres obsoletos.
- [x] `Login.tsx`: retirado import `getThemeClasses` sin uso.
- [x] `NotificationBell.tsx`: retirados estado, handler, mapa de etiquetas y helper de estado que no tenían consumidores en la UI.
- [x] `Toast.tsx`: retirado import `SetStateAction` sin uso.
- [ ] Validar instalación, Jest y build de esta corrección en CI. No marcar Dashboard web aprobado hasta SUCCESS.
- [ ] Los avisos de consola de AudioContext y Socket.IO observados durante Jest no hicieron fallar la suite; quedan fuera de este bloqueo de compilación y requieren diagnóstico separado si afectan la prueba funcional.

## Dashboard web CI — validación aprobada (2026-12-30)
- [x] Run `52823401568`, commit `085991d4e5c78c2514324977af2ccdd93f42db9c`: SUCCESS.
- [x] Pasos confirmados: reconciliación de lockfile, instalación `npm ci`, tests Jest, build de producción y conservación del lockfile: SUCCESS.
- [x] Bloqueadores ESLint identificados en `LiveEmergencyDisplay.tsx`, `Login.tsx`, `NotificationBell.tsx` y `Toast.tsx` corregidos; validación del workflow completa.
- [ ] Pendiente: inspección visual/funcional del Dashboard en navegador y validación de integración con las APK; este CI solo certifica instalación, tests y compilación web.
- No se modificó `main` ni se desplegó el Dashboard.

## Dashboard — primera validación en navegador (2026-12-30)
- [x] Auditoría: el test Jest existente sustituye `EmergencyDashboard` por un mock; por sí solo no valida la ejecución real de la interfaz.
- [x] Se configuró Playwright para levantar el servidor HTTP real con SQLite temporal y credenciales exclusivas de prueba, más el frontend React en loopback.
- [x] Añadida prueba de navegador de inicio y cierre de sesión; se limita explícitamente a credenciales ficticias y entorno aislado.
- [x] Añadido el paso de instalación Chromium y ejecución Playwright al workflow Dashboard.
- [ ] CI `52828557479` pendiente; no afirmar que la prueba de navegador pasó hasta revisar su resultado y logs.
- [ ] Recepción de emergencia, mapa y cambios de estado aún no validados en navegador en esta iteración.
- No se modificó `main`, no se desplegó y no se usaron credenciales ni servicios institucionales.

## Dashboard — corrección de ciclo de solicitudes WebSocket (2026-12-30)
- [x] Prueba Playwright confirmó login real: servidor HTTP/SQLite y cuenta de prueba iniciaron correctamente; el Dashboard llegó a Command Center.
- [x] Se corrigió el selector de logout para usar el atributo `title` real del botón.
- [x] Diagnóstico del run `52829221239`: `LiveEmergencyDisplay` registraba repetidamente listeners y volvía a pedir `request_initial_data` porque el efecto dependía de `emergencies` y `selectedEmergency`. El servidor recibió solicitudes repetidas en bucle.
- [x] Corrección en `LiveEmergencyDisplay.tsx`: referencias actualizadas para leer el estado vigente sin re-registrar listeners en cada cambio de emergencia/selección.
- [ ] Validación CI/browser de esta corrección pendiente. No marcar el login/logout Playwright como aprobado hasta que la prueba completa termine SUCCESS.
- [ ] Recepción de emergencia, mapa y cambios de estado siguen pendientes de prueba visual integrada.
- El primer intento de Playwright falló por binding HOST de CRA; se corrigió quitando el HOST explícito y usando localhost. No se usaron servicios institucionales ni se modificó `main`.

## Dashboard — ajuste de dependencias del listener WebSocket (2026-12-30)
- [x] CI `52830262677` detectó que dos ramas del handler aún capturaban directamente `emergencies` y `selectedEmergency`, por lo que ESLint rechazó el efecto al retirar esas dependencias.
- [x] Corregidas las referencias restantes: los handlers leen `emergenciesRef.current` y `selectedEmergencyRef.current`; la dependencia del efecto queda limitada a callbacks estables.
- [ ] Revalidar build y prueba Playwright login/logout en el siguiente CI. La prueba de navegador anterior sí demostró login y llegada a Command Center, pero no completó el cierre de sesión.

## Dashboard — estado de la prueba de navegador (2026-12-30)
- [x] Run `52830630595`: npm ci, tests frontend, build React e instalación Chromium SUCCESS.
- [x] El test de navegador falló por un selector incorrecto: el botón de cierre tiene `title="Cerrar sesión"` y no tiene nombre accesible "Cerrar sesión" porque solo contiene un icono.
- [x] Corregido el click de logout para usar `getByTitle('Cerrar sesión')` (commit `0599c55308ca13fe0cd5cc5faec781d59f31c5b9`).
- [ ] Pendiente CI posterior a la corrección. La autenticación sí alcanzó Command Center, pero el flujo completo login/logout aún no está aprobado.
- [ ] Socket.IO browser smoke mostró `TransportError: websocket error`; la causa no está determinada y debe investigarse tras desbloquear la prueba de auth.
- [ ] Recepción de emergencia, mapa y cambios de estado en navegador; después recorrido integrado con APK ciudadana y APK policial.


## Dashboard — validación de ejecución (2026-12-30)
- [x] CI `52831341433` SUCCESS: instalación, tests frontend, build React, Chromium y Playwright login/logout.
- [ ] Prueba Playwright de recepción SOS en vivo, marcador del mapa y actualización de estado pendiente.
- [ ] Prueba integrada de las tres interfaces móvil ciudadana → Dashboard → app policial pendiente; el E2E anterior valida backend/socket/SQLite, no las interfaces móviles.


## Dashboard — prueba de navegador en vivo (2026-12-30)
- [x] CI `52831341433` SUCCESS: Playwright confirmó login/logout real contra backend de prueba.
- [x] Se amplió el test Playwright para emitir un SOS con identidad ciudadana sintética, comprobar ACK, recepción en el Dashboard, marcador Leaflet y transición a `attending`.
- [x] El backend del entorno Playwright carga el verificador Firebase exclusivamente de pruebas mediante `server_firebase_verifier_preload.js`; no se incorpora al arranque de producción.
- [ ] Ejecutar y revisar CI de la nueva prueba antes de declarar recepción/mapa/estado verificados.

## Toolchain Android — corrección de Kotlin integrado (2027-01-01)
- [x] Run `53187212280`: `pub get`, `flutter analyze` y `flutter test` SUCCESS; APK build FAILURE en `GeneratedPluginRegistrant.java` por clase FlutterFire Functions no encontrada.
- [x] Causa: retirar los flags legacy no activa por sí solo Kotlin integrado; Flutter 3.50 reintroduce `android.builtInKotlin=false` cuando falta la propiedad. El módulo app aún aplicaba `kotlin-android`.
- [x] Migrado `android/app/build.gradle.kts`: retirado `kotlin-android`, conservado `kotlin.compilerOptions`.
- [x] Configurado `android.builtInKotlin=true` y `android.newDsl=false` para mantener compatibilidad del build raíz con `BaseExtension`.
- [ ] Ejecutar CI nuevo y confirmar compilación APK y artefacto; no marcar como resuelto antes del resultado terminal.

## Android ciudadano — migración de plugin CameraX (2027-01-01)
- [x] Run `53188197141`: `pub get`, analyze y tests SUCCESS; build FAILURE al evaluar `camera_android_camerax 0.6.30`, que aplica `kotlin-android` incompatible con AGP 9 built-in Kotlin.
- [x] Verificado que `camera_android_camerax 0.7.2+1` migra a Kotlin integrado; el paquete `camera 0.12.2` declara dependencia en `camera_android_camerax ^0.7.6` y requiere Flutter >=3.44/Dart ^3.12, compatible con el toolchain CI 3.50.4.
- [x] Actualizado `camera` a `^0.12.2`; CI ahora ejecuta `flutter pub get` y publica `pubspec.lock` como artefacto para revisión.
- [ ] Validar resolución lockfile, analyze, tests, APK y artefacto en CI nuevo.

## Android ciudadano — migración device_info_plus (2027-01-01)
- [x] Run `53189369701`: pub get, analyze y tests SUCCESS; APK build falló al evaluar `device_info_plus 11.5.0`, que aplica `kotlin-android` incompatible con AGP 9 built-in Kotlin.
- [x] Confirmado en changelog oficial que `device_info_plus 13.2.0` migró a Kotlin integrado y `13.3.0` conserva soporte con built-in Kotlin activo.
- [x] Fijada dependencia directa `device_info_plus: ^13.3.0` para evitar resolver la versión transitive 11.5.0.
- [ ] Ejecutar CI nuevo y continuar resolviendo plugins incompatibles que aparezcan hasta obtener APK.

## Android ciudadano — resolución de conflicto vibration/device_info (2027-01-01)
- [x] Run `53190080690`: la resolución falló porque `vibration 2.0.1` dependía de `vibration_platform_interface 0.0.2`, que restringía `device_info_plus <12`; la actualización directa a 13.3.0 era incompatible.
- [x] Changelog oficial de `vibration 3.3.0`: elimina la dependencia transitoria de `device_info_plus` al consultar capacidades nativamente.
- [x] Actualizado `vibration` a `^3.3.0` y retirado el pin directo innecesario de `device_info_plus`.
- [ ] CI nuevo: resolver dependencias, analyze, tests y build APK.

## Ciudadano — retiro completo del modo demostración (2027-01-01)
- [x] Eliminado el selector demo/institucional del login.
- [x] Eliminado el servicio de autenticación local demo y sus pruebas.
- [x] Eliminadas las ramas demo de login, registro, sesión, biometría y logout en `AuthService`.
- [x] Arranque ciudadano inicializa Firebase y servicios institucionales directamente; eliminado el selector de política de arranque demo.
- [x] Eliminada la API de modo simulación de `StorageService`; se purga la preferencia legacy al iniciar.
- [x] Registro ciudadano sin banner demo; recuperación de contraseña usa el flujo institucional.
- [ ] CI Flutter sobre PR #17: analyze, tests, APK y artifact pendientes de resultado terminal.

## Onboarding ciudadano — eliminación de última simulación (2027-01-01)
- [x] Eliminado el slide de simulación del onboarding; el recorrido queda en bienvenida, permisos y resumen.
- [x] Eliminados los cambios de estado demo al navegar/cerrar onboarding.
- [x] Retiradas las ramas de simulación de los disparadores físicos y de sacudida en el servicio de fondo; los triggers siguen el flujo SOS institucional.
- [ ] CI analyze/tests/build APK pendiente tras estos cambios.

## Flutter — adaptación API vibration 3.3.0 (2027-01-01)
- [x] Run `53190263657`: pub get, analyze y tests pasaron, pero el build quedó omitido porque `flutter analyze --fatal-warnings` detectó tres expresiones null-aware obsoletas tras actualizar vibration.
- [x] Actualizados los tres checks `Vibration.hasVibrator()` en background service y home controller para la API no-nullable de vibration 3.3.0.
- [ ] Ejecutar CI nuevo y confirmar APK.

## Android ciudadano — migración flutter_contacts (2027-01-01)
- [x] Run `53190437839`: pub get, analyze y tests pasaron; build falló en `flutter_contacts 2.0.0` por aplicación de `kotlin-android` incompatible con AGP 9.
- [x] Confirmado que `flutter_contacts 2.2.0` migra a Kotlin integrado; se actualizó a `^2.6.4` (Flutter >=3.44/Dart ^3.12).
- [ ] Ejecutar CI nuevo y continuar hasta compilar APK.

## Contactos — adaptación API flutter_contacts 2.6.4 (2027-01-01)
- [x] Run `53190874766`: pub get, analyze y tests pasaron; analyze detectó que `native.showPicker()` devuelve `Contact?` en 2.6.4, no un ID string.
- [x] Actualizados registro y lista de contactos para solicitar `ContactProperties.allProperties` al picker y consumir directamente el `Contact` retornado.
- [ ] CI nuevo para confirmar analyze/tests/APK con la API actualizada.

## Contactos — corrección de control de flujo (2027-01-01)
- [x] Adaptación inicial del picker dejó cierres duplicados al eliminar el antiguo segundo `if` del ID.
- [x] Corregidos los bloques de registro y lista de contactos: un único `Contact?` del picker y una sola rama de nulidad.
- [ ] CI nuevo pendiente para confirmar análisis, tests y APK.

## Android ciudadano — migración home_widget (2027-01-01)
- [x] Run `53191267763`: pub get, analyze y tests pasaron; build falló en `home_widget 0.7.0+1` por aplicación de `kotlin-android` incompatible con AGP 9.
- [x] Changelog oficial indica soporte AGP 9.x desde `home_widget 0.9.2`; actualizado a `^0.9.4` para conservar APIs previas y obtener esa compatibilidad.
- [ ] Ejecutar CI nuevo y confirmar APK.

## Android ciudadano — migración package_info_plus (2027-01-01)
- [x] Run `53191876737`: pub get, analyze y tests pasaron; build falló en `package_info_plus 9.0.0` por aplicación de `kotlin-android` incompatible con AGP 9.
- [x] Changelog oficial confirma soporte built-in Kotlin desde 10.2.0 y ajuste de KGP en 10.2.2; añadida dependencia directa `package_info_plus: ^10.2.2` para evitar resolver 9.0.0.
- [ ] CI nuevo y APK.

## Android ciudadano — migración record (2027-01-01)
- [x] Run `53192373026`: pub get, analyze y tests pasaron; build falló en `record_android 1.5.2` por aplicación de KGP incompatible con AGP 9.
- [x] El mantenedor confirma que `record_android 2.1.2+` migró a Kotlin integrado; actualizado `record` a `^7.2.0`.
- [x] Verificado en código: la app detiene evidencia al pasar a segundo plano (`app_backgrounded`), por lo que la eliminación del servicio de grabación en background en record 7 no cambia el comportamiento previsto.
- [ ] Validar API, pruebas y APK en CI.

## Android ciudadano — migración sensors_plus (2027-01-01)
- [x] Run `53193114494`: pub get, analyze y tests pasaron; build falló en `sensors_plus 7.0.0` por aplicar `kotlin-android` bajo AGP 9.
- [x] Changelog oficial: `sensors_plus 7.1.0` incorpora soporte built-in Kotlin; actualizado a `^7.1.1`.
- [ ] CI nuevo y APK.

## Android ciudadano — shared_preferences_android AGP 9 (2027-01-01)
- [x] Run `53193714379`: pub get, analyze y tests pasaron; build falló en `shared_preferences_android 2.4.21` por KGP.
- [x] Changelog oficial: `shared_preferences_android 2.4.24` migra a Kotlin integrado y Flutter 3.44/Dart 3.12; fijado override mínimo `^2.4.24`.
- [ ] CI nuevo y APK.

## Ciudadano — build Android y lockfile reproducible (2027-01-01)
- [x] Run `53195883885` SUCCESS: `flutter pub get`, analyze, tests, APK debug build y publicación de artifact.
- [x] Generado APK debug válido; ZIP artifact `sos-py-ciudadana-debug-4bdbb0044f16fe842cd2a785523735775bdedfad`.
- [x] Lockfile resuelto por CI y comprometido en `94b2c2e70caca4620f01e827896b76bdf6b1fd5f`; versiones confirmadas: camera 0.12.2, CameraX 0.7.6+5, contacts 2.6.4, record 7.2.0, sensors 7.1.1, shared_preferences_android 2.5.5, vibration 3.3.0, home_widget 0.9.4, package_info_plus 10.2.2.
- [x] Retirado el job temporal de escritura; workflow vuelve a permisos read-only y ejecuta `flutter pub get --enforce-lockfile`.
- [ ] Validar una última ejecución CI con el lockfile ya comprometido.
- [ ] Probar instalación/flujo SOS en dispositivo Android físico con Firebase y backend institucional autorizados.
