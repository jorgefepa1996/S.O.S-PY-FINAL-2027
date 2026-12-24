# PLAN — S.O.S-PY-FINAL-2027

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


## Estado maestro de unificación — verificación GitHub y fuentes — 2026-12-24

Esta sección prevalece sobre notas anteriores que describan el contenido del repositorio sin contrastarlo con los árboles remotos actuales.

### Fuente única de producto
- Producto único: S.O.S-PY-FINAL-2027. La estructura objetivo conserva mobile/panic_button_flutter-master/, mobile/police_response_app/, dashboard/emergency-dashboard-master/, backend/SQLite, IA, documentación y automatizaciones bajo un solo repositorio.
- ZIP fuente original DOC-20261220-WA0021.zip: integridad ZIP PASS; 574 entradas / 481 archivos; SHA-256 e494314b13767517561d65090e03a114146a8fc09c69e2b0c1243f1cbbb86dfc.
- Paquete unificado SOSPY_PRODUCTO_UNICO_2026-12-24.zip: integridad ZIP PASS; 493 archivos; SHA-256 3c3ac962b036869a6bc995a7008f15eba939dfe03a12e97ab3ffcd0d526f0169. Contiene 208 archivos ciudadanos, 200 dashboard/backend, 10 policiales y documentación/scripts restantes. Está preservado en Library; no equivale a importación completa en GitHub.

### Estado real del repositorio remoto
- main contiene la app ciudadana en mobile/panic_button_flutter-master/ (árbol recursivo: 275 entradas).
- main contiene dashboard/emergency-dashboard-master/, pero su árbol recursivo tiene solo 4 entradas: package.json, package-lock.json, server/ y server/ENVIRONMENT.example. No está importado el frontend ni el backend completo del ZIP fuente.
- main no contiene mobile/police_response_app/; el scaffold policial está disponible en el paquete unificado y en un ZIP separado.
- PR #1 (integration/sqlite-persistence → main) sigue open, draft, merged=false. Aporta cambios de persistencia SQLite y controles backend, pero no importa por sí solo todo el producto fuente.
- Rama maintenance/reproducible-dashboard-lockfile-20261224 valida la cadena SQLite y el diagnóstico CRA, pero no debe confundirse con la rama de unificación del producto.

### Orden de ejecución obligatorio
1. [ ] Importar físicamente el paquete unificado en esta rama, preservando rutas y excluyendo secretos/configuración privada; resolver diferencias contra los archivos existentes antes de sobrescribir.
2. [ ] Incorporar los cambios de persistencia SQLite del PR #1 al árbol unificado después de revisar conflictos y ejecutar pruebas.
3. [ ] Ejecutar inventario por componente, builds, tests y contratos de integración; registrar evidencia por commit/workflow.
4. [ ] Corregir vulnerabilidades restantes y bloqueos de configuración Firebase/Node antes de considerar merge.
5. [ ] Solo después de revisión completa, solicitar autorización específica para fusionar a main; no desplegar sin autorización separada.

### Evidencia de dependencias
- CI run 51684066837: jobs principal y candidatos SQLite Node 20.17.0 / 22.16.0 terminaron SUCCESS.
- npm ci, diagnóstico npm explain/npm ls, sintaxis y pruebas SQLite terminaron correctamente. npm audit continúa reportando 45 vulnerabilidades: 0 críticas, 19 altas, 17 moderadas, 9 bajas. CI SUCCESS no significa auditoría limpia.
- @firebase/util@1.15.4 declara Node >=24.12.0, mientras el job principal usa Node 22.16.0; requiere trazar uso/runtime antes de elegir el runtime de despliegue.

### Estado de esta iteración
- Se creó la rama integration/product-unification-2026-12-24 desde main para consolidar la importación sin modificar main.
- Esta iteración actualiza documentación e inventario; todavía no afirma que los 493 archivos estén importados en GitHub.


## Iteración: importación física dashboard + app policial — 2026-12-24

### Inventario y comparación previa
- Paquete unificado SOSPY_PRODUCTO_UNICO_2026-12-24.zip: unzip.testzip() = PASS; 493 entradas; SHA-256 3c3ac962b036869a6bc995a7008f15eba939dfe03a12e97ab3ffcd0d526f0169.
- Contiene 200 archivos del dashboard/backend (9,810,853 bytes) y 10 archivos del scaffold policial (38,997 bytes).
- En la rama de unificación, el dashboard remoto contiene solo cuatro entradas: package.json, package-lock.json, server/ y server/ENVIRONMENT.example; no existe aún src/, public/, tests ni la mayoría del backend.
- Los archivos package.json, package-lock.json y server/ENVIRONMENT.example del ZIP tienen Git blob SHA distintos de los archivos ya presentes en la rama. Por tanto, no se deben sobrescribir en bloque. Hay que reconciliar primero el candidato SQLite6/Node>=20.17 y los cambios de lockfile.
- No existe todavía mobile/police_response_app/ en la rama. El scaffold de 10 archivos se verificó sin archivos de credenciales Firebase, keystores ni .env.

### Resultado de esta iteración
- Inventario y comparación previa completados.
- Importación física no ejecutada: la integración GitHub disponible permite escribir archivos/blobs individualmente, pero no transferir desde el contenedor un ZIP local completo ni hacer un git push autenticado desde este entorno. No se declara publicada ninguna app ni archivo del paquete que no esté visible en el árbol remoto.
- Se mantiene la rama integration/product-unification-2026-12-24; main no fue tocada.
- Bloqueo operativo documentado en BLOQUEOS.md. Próximo paso al disponer de canal de transferencia: importar primero el dashboard evitando sobrescribir manifests/lockfiles hasta reconciliación; importar después el scaffold policial y ejecutar CI.


## Transferencia GitHub — comprobación del canal (2026-12-24)
- [x] Reinspeccionadas las acciones GitHub disponibles: `create_blob`, `create_tree` y `create_commit` permiten construir commits por Git Data API; `create_blob` exige el contenido completo del archivo como texto/Base64.
- [x] Confirmado que el ZIP unificado existe en el entorno de trabajo: 8.944.558 bytes, SHA-256 `3c3ac962b036869a6bc995a7008f15eba939dfe03a12e97ab3ffcd0d526f0169`.
- [x] Comprobado que el contenedor de archivos no dispone de credenciales Git/GitHub exportadas y que el entorno de orquestación GitHub no puede leer rutas del filesystem local.
- [ ] La transferencia no está desbloqueada: no hay puente de bytes entre el ZIP montado y `create_blob`, ni acción GitHub de carga de archivo/directorio.
- [ ] No se modificó código de aplicación ni se inició CI de importación. No se modificó `main`, no se fusionó PR y no se desplegó.
- **Siguiente tarea:** habilitar una sesión de repositorio con acceso al ZIP local o un mecanismo de carga binaria que entregue los bytes/rutas al repositorio; luego importar primero el dashboard preservando el candidato SQLite validado y, en un bloque separado, el scaffold policial.
