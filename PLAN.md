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


## Evaluación externa JCode — 2026-12-24
- [x] Identificar el repositorio oficial `1jehuang/jcode` y revisar documentación de instalación, telemetría y código relevante.
- [x] Revisar el hallazgo de seguridad upstream #568: puerta de permisos en ejecución interactiva, resolución de rutas fuera del directorio, contenido MCP no confiable, lanzamiento de subprocesos MCP y privilegios de subagentes. El issue figura abierto y etiquetado como prioridad alta / decisión de mantenedor al momento de la revisión.
- [x] Confirmar que el entorno de ejecución disponible no tiene `cargo` ni `rustc`; el intento de clonado aislado falló por resolución DNS de `github.com`.
- [x] Crear rama documental aislada `audit/jcode-isolated-evaluation`; no se modificó `main`, no se instalaron binarios y no se concedió acceso al repositorio de producción.
- [ ] Ejecutar la evaluación funcional y de seguridad en un runner Linux descartable con Rust instalado y acceso de red controlado.
- [ ] Verificar checksum de release, modo de permisos, confinamiento de rutas, telemetría/transcripciones desactivadas, ausencia de MCP y comportamiento de subagentes.
- [ ] Ejecutar pruebas negativas de path traversal, ejecución de comandos destructivos y prompt injection desde contenido externo.
- [ ] Decidir incorporación solo después de evidencia reproducible y revisión de los resultados.

### Criterio provisional
JCode queda **no aprobado para uso sobre S.O.S-PY**. Solo se autoriza evaluación aislada, sin secretos, sin credenciales institucionales, sin MCP y sin acceso al repositorio productivo. No se considera agente incorporado.


## Runner aislado JCode — 2026-12-24
- [x] Se confirmó que el repositorio JCode upstream usa la rama `master` y que el commit fijado para evaluación es `236aa648b79f69a70f4a73b18bb413849eec268e` (versión declarada en su `Cargo.toml`: 1.11.8).
- [x] Se creó `.github/workflows/jcode-isolated-evaluation.yml` en la rama aislada `audit/jcode-isolated-evaluation` (commit de workflow `cdb41ea9596e4fe02db771297eb1612bf55be1db`).
- [x] El workflow usa `ubuntu-latest` hospedado y efímero, descarga solo el tarball público fijado por commit, no hace checkout de S.O.S-PY y declara `permissions: {}`; no recibe secretos, tokens de repositorio, credenciales ni MCP.
- [ ] Esperar y revisar el resultado del primer run; validar que Rust/Cargo se instalen y que `cargo build --locked --bin jcode` termine correctamente.
- [ ] La compilación no equivale a ejecutar JCode ni a aprobar su seguridad. Mantener pendiente la batería aislada de permisos, confinamiento, telemetría y prompt injection.
- Restricción: no modificar `main`, no conceder acceso de JCode al repositorio S.O.S-PY y no desplegar.

## Evaluación aislada de JCode — resultado de compilación y siguiente control (2026-12-24)
- [x] GitHub Actions run `51517575186` terminó con conclusión `success`; job `159213439889` y todos sus pasos completados correctamente.
- [x] `cargo build --locked --bin jcode` compiló el código fijado en commit upstream `236aa648b79f69a70f4a73b18bb413849eec268e`.
- [x] Se confirmó que el runner no hace checkout de S.O.S-PY y no recibe secretos, credenciales ni MCP.
- La compilación demuestra que el código fuente compila; **no demuestra que el agente sea seguro ni autoriza su uso**.
- Siguiente control atómico: smoke test de CLI limitado a `--version` y `--help`, sin iniciar una sesión de agente, sin credenciales de proveedor y con HOME/XDG temporales. Esta comprobación verifica el arranque básico, no sustituye pruebas de aislamiento o seguridad.
- No se inicia todavía una sesión autónoma de JCode: primero se debe revisar el comportamiento del CLI y definir controles verificables para la ejecución de herramientas en un sandbox descartable.
- Mantener prohibido el acceso a `main`, Firebase, secretos, servicios institucionales, MCP y datos reales. No desplegar ni incorporar JCode a S.O.S-PY.


## Revisión de aislamiento real de JCode — 2026-12-24
- [x] Run 51518383424 completado con conclusión success; job 159216071132 y todos sus pasos en success.
- [x] Logs confirman cargo build --locked --bin jcode finalizado correctamente y jcode v1.11.8-dev (unknown).
- [x] Smoke test aprobado: jcode --version y jcode --help, ejecutados con env -i, HOME/XDG temporales y timeout de 10 s. No inició agente, proveedor ni MCP.
- [x] Revisada documentación upstream fijada al commit 236aa648b79f69a70f4a73b18bb413849eec268e: docs/HARNESS_TOOL_POLICY.md, docs/ONBOARDING_SANDBOX.md y docs/elastic-linux-sandbox.md; inspeccionados además los puntos de ejecución de herramientas Bash y apply_patch.
- Hallazgo decisivo: read_only/tool_allowlist es un techo de invocación de herramientas, no un sandbox de filesystem. La propia documentación indica que las lecturas alcanzan los archivos visibles al daemon; permitir bash o delegación concede sus capacidades completas. No usar esto como barrera de seguridad del repositorio.
- JCODE_HOME y JCODE_RUNTIME_DIR aíslan estado/configuración/sockets propios de JCode, no confinan el acceso del proceso al filesystem del host.
- Existe un backend opcional elastic-linux basado en Docker: documentación describe contenedor no-root, root filesystem de solo lectura, límites CPU/RAM/PIDs, sin red ni tokens de proveedor ni checkout del host y volumen persistente /workspace. Sin embargo, la propia guía lo califica como canary de operador/host de confianza única, no frontera multi-tenant de producción; requiere infraestructura separada y aceptación específica. No está habilitado ni probado en este runner.
- El runner de compilación fue efímero y sin secretos/permisos de token, pero tuvo conectividad para descargar código e instalar Rust. El smoke test no demuestra aislamiento de red, filesystem ni procesos.
- [ ] Próxima tarea: inspeccionar el help completo del CLI y configuración por defecto para identificar las opciones reales de ejecución y los mecanismos aplicables; no iniciar agente ni inventar flags.
- [ ] Después, diseñar una prueba negativa en un entorno descartable con canarios fuera del workspace y controles de proceso/red verificables antes de permitir cualquier agente.
- Mantener JCode no aprobado para S.O.S-PY. No conectar repo, main, Firebase, secretos, servicios institucionales, MCP ni datos reales. No desplegar.


## Inspección de CLI y configuración efectiva — 2026-12-24
- [x] Inspeccionado el código de argumentos CLI en el commit upstream fijado `236aa648b79f69a70f4a73b18bb413849eec268e` (`src/cli/args.rs` y `src/cli/dispatch.rs`).
- [x] Identificados controles reales expuestos: `--tool-profile` (full/minimal/lite/none), `--tools`, `--disabled-tools`, `--disable-base-tools`, `--mcp-tools` (auto/eager/deferred/on-demand), `--mcp-tools-token-threshold`, `--no-update`, `--no-selfdev`, `--no-serverless`, `--socket`, `--cwd`, `--provider-profile`.
- [x] Inspeccionada plantilla de configuración `crates/jcode-base/src/config/default_file.rs` y carga `config_file.rs`: ruta por defecto `~/.jcode/config.toml` o `$JCODE_HOME/config.toml`; variables de entorno sobrescriben archivo.
- [x] Defaults relevantes en la plantilla: `[tools].profile = "full"`, `disable_base_tools = false`, `mcp_tools = "auto"`, `codemode = true`; por tanto el perfil predeterminado expone herramientas amplias y MCP usa modo auto, no están deshabilitados por defecto.
- [x] Confirmado en `HARNESS_TOOL_POLICY.md` que `read_only`/`tool_allowlist` limitan invocaciones, pero no son sandbox del sistema de archivos.
- [x] Actualizado el workflow para imprimir en los logs la ayuda completa de `jcode`, `jcode run`, `jcode serve` y `jcode mcp` bajo entorno limpio; ejecución pendiente del nuevo run.
- [ ] Revisar logs del nuevo run y completar inventario de flags/subcomandos expuestos.
- [ ] Validar configuración restrictiva efectiva sin iniciar agente y sin proveedores/MCP.
- [ ] Solo después preparar pruebas negativas con canarios externos dentro de sandbox Docker descartable, sujeto a disponibilidad de host Docker dedicado.
- No iniciar `jcode run`, `serve`, login, provider setup, MCP server ni swarm. No acceso a S.O.S-PY, `main`, Firebase, secretos o datos reales.

## Evaluación JCode — captura de CLI completada (2026-12-24)
- [x] Run 51583482486 terminó completed/success; job 159431042006 y los seis pasos completados correctamente.
- [x] Los logs preservan jcode --help, jcode run --help, jcode serve --help y jcode mcp --help, además de --version. Solo se ejecutaron rutas de ayuda/versión; no se inició agente, provider, MCP ni checkout de S.O.S-PY.
- [x] Confirmadas opciones de exposición: --tool-profile, --tools, --disabled-tools, --disable-base-tools y --mcp-tools. Son controles de configuración, no confinamiento del sistema operativo.
- [ ] Próxima tarea atómica: validar resolución de configuración restrictiva en HOME/XDG temporales, sin provider, login, MCP ni agente. Si no se puede observar el conjunto efectivo de herramientas sin iniciar agente, registrar bloqueo y detenerse.
- [ ] Pruebas de canario/escape siguen bloqueadas hasta demostrar sandbox OS real. JCode sigue NO APROBADO para S.O.S-PY.
