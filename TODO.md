# Integración de Claude y seguridad CI — 2026-12-31
- [x] PR #11 fusionado en `main`; commit `9dcf322f7071393ceaf665af9d2e1188cf376f71`.
- [x] GitHub Actions run `53036345579`: validación Flutter, analyze y tests SUCCESS.
- [x] Mantener permisos read-only en los workflows de integración.
- [ ] Resolver conflictos del PR #12 y validar CI.
- [ ] Añadir al repositorio los 19 commits posteriores del bundle Claude (131 archivos; +10,244/-2,924) sin perder los cambios actuales de `main`.

## Dashboard — siguiente corrección ESLint (2026-12-30)
- [x] Run `52788436477`: `npm ci` SUCCESS y tests SUCCESS; build bloqueado por ESLint (`CI=true`).
- [x] Eliminar import no utilizado `ConnectionStatus` de `src/App.tsx`; commit `ec070491013ef11db9d493e93cad4f35cc4240b3`.
- [ ] Repetir CI; corregir advertencias de forma incremental, sin desactivar ESLint ni ocultar reglas.

- [x] Diagnosticar fallo `52784747870`: `npm ci` se detuvo antes de tests/build porque faltaba `yaml@2.9.1` en lockfile; además una dependencia exige Node `>=24.12.0`.
- [x] Ajustar workflow a Node `24.12.0`, regenerar lockfile desde `package.json`, ejecutar `npm ci` y publicar lockfile reconciliado como artifact temporal.
- [ ] Confirmar run `52784933845`; revisar y aplicar el lockfile reconciliado a la rama si tests y build pasan.

## Dashboard — validación web y revisión visual (2026-12-30)
- [x] Inspeccionar el Dashboard existente y confirmar las vistas/componentes: emergencias en vivo, mapa, historial, analítica, usuarios, auditoría, backups y asistente S.O.S.PY AI.
- [x] Reemplazar el test CRA obsoleto por una comprobación de la pantalla real de login del operador.
- [x] Crear workflow `.github/workflows/dashboard-web-validation.yml` con instalación reproducible, tests y build.
- [ ] Revisar resultado del run `52784747870` y corregir fallos antes de avanzar.
- [ ] Capturar y revisar visualmente la interfaz web real con datos ficticios.
- [ ] Auditar la conexión real del asistente IA: endpoints `/api/ai/assist` y `/api/ai/transcribe`, políticas, permisos, fuentes y validación humana.

---

## App policial — build y artefacto debug verificados (2026-12-30)
- [x] Run `52775020699` SUCCESS: `flutter analyze`, 41 tests, build APK debug y artifact publicados.
- [x] Artifact `18252205636` descargado; ZIP íntegro; SHA-256 ZIP `9be8dce4d10ec62293d6c7566fb49d024288f5fe5f71342a5e8b1338b3b8a179`.
- [x] APK extraída e íntegra: 151 MB; SHA-256 `b1511ad06a11e1d16d8bd3010411f1845513ae46c98527872ff2260b09fe4160`.
- [ ] Instalar y recorrer la app en un Android físico; verificar pantallas, navegación y límites del modo demo.
- [ ] Revisar y validar visualmente el Dashboard existente.
- [ ] En paralelo, diseñar la primera integración de IA asistiva sobre contratos existentes; sin dependencias/API inventadas ni consultas biométricas/cámaras reales en demo.

---

## App policial — CI widget demo (2026-12-30)
- [x] Diagnosticar run 52773692460: 40 tests passed, 1 widget flow test failed en la comprobación del nombre del agente tras registro; analyze pasó y build quedó skipped.
- [x] Añadir unfocus del teclado antes del scroll/tap de registro; commit `212face48babfbf5b3fafdce7eb3bb36ff85ec25`.
- [ ] Esperar run 52774139746; confirmar el test del flujo completo, build Android debug y artifact publicado.
- [ ] Descargar e inspeccionar APK (integridad ZIP, manifiesto, tamaño y SHA-256) antes de considerarla compilación verificable.

## APK ciudadana — compilación y artefacto verificados (2026-12-30)
- [x] CI run 52698569337 SUCCESS para commit 530a52d2f15b4008fd3898a8187e4254a4aaf292: análisis, 41 pruebas, build Android debug, publicación y enforcement.
- [x] Artefacto GitHub 18219306585 descargado; ZIP íntegro (testzip=None).
- [x] APK extraído e inspeccionado: flutter-apk/app-debug.apk; 171886673 bytes; SHA-256 add1c5f03c66834b97c79b5b4c14607a80b33aacebd3f2de202e0c2088a029e1; archivo ZIP íntegro, AndroidManifest.xml presente, 24 DEX y 13 bibliotecas .so.
- [ ] Pendiente: prueba de instalación/ejecución en dispositivo Android real. Es APK debug, no release firmada; no equivale a validación integral del producto.
- Próxima tarea atómica: conectar la recuperación local de contraseña demo a la interfaz de login, manteniendo aislamiento de Firebase/servicios reales y añadiendo validación automatizada.

---

## App ciudadana — aislamiento de inicio Firebase (2026-12-30)

- [x] Leer `is_simulation_mode` antes de inicializar Firebase.
- [x] Omitir `Firebase.initializeApp` y `FirebaseMessaging.onBackgroundMessage` en modo demo.
- [x] Mantener inicialización Firebase y registro del handler en modo institucional.
- [x] Añadir pruebas unitarias de la política de arranque: demo, institucional y fallo de inicialización.
- [ ] Confirmar CI Flutter de esta revisión: analyze, tests y APK debug.
- [ ] Auditar y resolver la recuperación local de contraseña en modo demo; actualmente la UI informa que está desactivada.

---

## GPS policial — límite de timestamp (2026-12-26)

- [x] Rechazar ubicaciones con captura a más de cinco minutos en el futuro, conforme a `location_quality.js` del backend.
- [x] Cubrir con prueba timestamps a +6 y +4 minutos.
- [ ] Ejecutar/verificar CI sobre el commit final que incluye código y prueba: `ddcb6b84635644807fd57af1c743c079d6ae3840`.

## App policial — cola offline y ubicación GPS (2026-12-26)

- [x] Validar operaciones encoladas: solo POST ACK y PATCH de estado `en_route|on_scene`.
- [x] Validar de nuevo los registros persistidos antes de despacharlos; conservar sin borrar los que estén fuera del contrato.
- [x] CI `52007412357` SUCCESS para commit `72823e9e2ac0427bcea3391f0dd290c518de4939`.
- [x] Añadir validación de forma, rangos y tipos del payload `{location: ...}` para ubicación GPS, tanto al encolar como al leer registros persistidos.
- [x] Añadir pruebas de ubicación válida, coordenadas fuera de rango, precisión inválida, fuente desconocida, fecha inválida, campos extra y registro persistido inválido.
- [x] CI `52007715302` para commit `cc34b88de16d2f4c3b4170dcef16d249fca4c792`: SUCCESS.

## GPS y atajo físico — 2026-12-26

- [x] Iniciar geolocalización background solo con `activeEmergencyId` presente; cancelar al finalizar.
- [x] Añadir permiso Android de ubicación permanente con guía de Ajustes.
- [x] Aclarar en UI que el indicador/sonido de volumen puede aparecer porque se preserva el uso normal de las teclas.
- [ ] Validar con dispositivo Android real, pantalla bloqueada y app en segundo plano; CI `51922392956` pendiente.


## Ubicación y privacidad — 2026-12-26

- [x] Retirar envío directo de coordenadas a Nominatim.
- [ ] Documentar en política de privacidad que la geocodificación de dirección usa el servicio nativo de la plataforma (Android/iOS) y validar sus condiciones.
- [ ] CI Flutter `51922392956` pendiente.


## Protección de identidad y sesión — 2026-12-26

- [x] Outbox particionada por UID Firebase; no se mezcla una cola de un ciudadano con la sesión de otro.
- [x] Migrar mensajes antiguos solo si el UID del payload prueba la propiedad; no enviar huérfanos.
- [x] Impedir logout con emergencia activa o mensajes críticos pendientes.
- [x] Revocar FCM y detener servicio de fondo/socket antes de signOut.
- [x] Reconectar socket después de login, registro y reanudación biométrica.
- [x] Evitar listeners FCM duplicados y sincronizar token renovado.
- [x] Retirar consulta CI a proveedor privado no oficial y limpiar logs con datos personales.
- [ ] Confirmar CI Flutter `51921718105`; corregir cualquier error de análisis, tests o APK.


## Seguridad de endpoint y cierre de evidencia — 2026-12-26

- [x] Eliminar Render antiguo como endpoint predeterminado y fallback localhost en producción.
- [x] Crear `DashboardEndpointPolicy` y allowlist exacta basada en `SOSPY_API_BASE_URL` / `SOSPY_FALLBACK_API_BASE_URL` de build.
- [x] Bloquear `connect` y `testConnection` antes de enviar Firebase ID token a una URL no autorizada.
- [x] Eliminar campo de API key manual sin uso de la pantalla de configuración.
- [x] Añadir tests de URL HTTPS aprobada, rechazo de host arbitrario, path/query/userinfo y fallback debug.
- [x] Corregir feedback de refuerzo para mostrar ACK real o pendiente.
- [x] Mover parada de evidencia después del ACK de cierre y conservar captura si se cancela el diálogo.
- [ ] Esperar CI Flutter `51920830880` y corregir cualquier error.
- [ ] Configurar host HTTPS oficial mediante build autorizado; mientras no exista, la app conserva SOS en outbox y no transmite tokens.
- [ ] Resolver validación física del atajo; actualmente no se garantiza ocultar el overlay/sonido de volumen sin consumir las teclas normales.
- [ ] iOS: esperar Bundle Identifier aprobado y configuración Firebase oficial antes de build/validación.


## Actualización de ejecución — 2026-12-26

- [x] Extender `emitReliableAndWaitForAck` a `emergency_resolved`, `emergency_cancelled` y `mobile_reinforcements_request`.
- [x] Hacer que la pantalla principal y el servicio en segundo plano esperen ACK para solicitudes de refuerzo.
- [x] Reemplazar `emergency_finalization_confirmed` por `emergency_resolved` / `emergency_cancelled` según la acción elegida.
- [x] Mantener emergencia activa en el teléfono si el servidor rechaza o no confirma el cierre.
- [x] Backend valida propiedad y estado activo antes de aceptar refuerzos; registra el evento con el UID autenticado y `messageId` idempotente.
- [x] Backend persiste una notificación de refuerzo y la publica por `new_notification`, compatible con el listener existente del Dashboard.
- [x] Backend envía ACK de resolución/cancelación después de persistencia y responde idempotentemente a reintentos.
- [x] Añadida prueba de contrato seguro de refuerzo y ampliada prueba SQLite para idempotencia del evento.
- [x] CI backend ampliado para analizar `server.js` y ejecutar pruebas de contrato; sincroniza `package-lock.json` antes de `npm ci`.
- [x] CI backend `51920268183`: PASS completo (npm ci, Firebase Admin 13.x, sintaxis server/contrato, SQLite y test de contrato ciudadano).
- [ ] CI Flutter `51920233739`: esperar análisis, pruebas y APK debug con JDK 17; corregir cualquier fallo.
- [ ] Validar APK debug con JDK 17 y ejecutar prueba física de atajo Android.
- [ ] Continuar inventario funcional ciudadano; no pasar al siguiente componente hasta cerrar sus pendientes reales.


# TODO — S.O.S-PY-FINAL-2027

## Estado operativo vigente — 2026-12-26
### Diagnóstico y corrección del build Android

- [x] JDK 25 del runner reemplazado por JDK 17.
- [x] Gradle Wrapper actualizado a 9.3.1; AGP 9.1.1; Kotlin Gradle Plugin 2.4.20; Google Services 4.6.0.
- [x] Flags `android.builtInKotlin=false` y `android.newDsl=false` para la migración AGP 9.
- [ ] Verificar build APK en run `51919093262`.


**Componente único en desarrollo: aplicación ciudadana S.O.S-PY.**

- [x] Confirmación de recepción SOS por ACK correlacionado; timeout/rechazo mantiene la alerta en outbox.
- [x] Vibración breve y mensaje de éxito solo después de ACK; UI distingue SOS pendiente y confirmación tardía.
- [x] Confirmación de recepción persistida para recuperar estado al reabrir la app.
- [x] Canal nativo de accesibilidad Android corregido; iOS informa que no ofrece el atajo de volumen.
- [x] Gatillo físico Android puenteado con persistencia nativa y polling del isolate de fondo (TTL 30 s).
- [x] Pruebas Dart: 19 pasaron en run `51918588441`; análisis también pasó.
- [x] Causa de fallo APK identificada: runner JDK 25 incompatible con Kotlin; workflow fijado a JDK 17.
- [ ] Run `51918744616`: validar APK debug con JDK 17.
- [ ] Probar volumen +/− con pantalla bloqueada y proceso cerrado en Android físico.
- [x] Implementar contrato de refuerzo, resolución/cancelación y rechazo de finalización remota con ACK correlacionado.
- [ ] Completar el resto de flujos y validación Android/iOS antes de cerrar el componente.

> No comenzar otro componente hasta cerrar la aplicación ciudadana. El historial SQLite que aparece debajo es anterior y no es el foco actual.


## Foco único vigente: completar la aplicación ciudadana S.O.S-PY (2026-12-26)

- [x] Inspeccionar el contrato de ACK entre app ciudadana y backend.
- [x] Implementar correlación exacta `messageId + emergencyId`, rechazo y timeout.
- [x] Mantener SOS en outbox si no hay ACK; retirar solo con ACK coincidente.
- [x] Mover la vibración de éxito al momento posterior al ACK en activación principal y segundo plano.
- [x] Diferenciar en UI SOS pendiente de recepción confirmada y contemplar confirmación tardía.
- [x] Añadir pruebas del registro de ACK.
- [ ] Obtener resultado terminal de CI Flutter `51920233739` sobre el último commit ciudadano y corregir cualquier error antes de continuar.
- [ ] Completar el inventario de flujos funcionales ciudadanos y resolver todos los pendientes de este componente.
- [ ] Validar build Android/iOS y pruebas controladas en dispositivos antes de cerrar el componente.

> El apartado de SQLite que sigue es historial de una tarea anterior; no es el foco activo. No comenzar la app policial ni otro componente hasta cerrar la app ciudadana.

## Historial anterior: persistencia configurable SQLite
- [x] Recuperar y verificar el ZIP original (7 archivos; SHA-256 `fa019be619838a49fbcbf7662beb82c137634d7778c1a3fa3db894eea642adc3`).
- [x] Validar sintaxis con `node --check` en los cuatro archivos JavaScript.
- [x] Validar aisladamente el helper de rutas y permisos de directorio (PASS).
- [ ] Transferir los siete archivos originales íntegros a `main`.
- [ ] Actualizar el workflow existente conservando generación de lockfile, `npm ci` y verificación Firebase Admin 13.x.
- [ ] Ejecutar `npm ci` y `node tests/database_path.test.js` en GitHub Actions.
- [ ] Corregir cualquier fallo y verificar cierre/reapertura real de SQLite.
- [ ] Cerrar la tarea solo con workflow exitoso y evidencia de persistencia.

## Bloqueo
La integración está detenida porque las herramientas GitHub disponibles no aceptan el ZIP ni una ruta local del contenedor como entrada de carga; el contenido de `database.js` debe transferirse completo, sin reconstrucción parcial. La prueba integrada local tampoco puede ejecutarse aquí porque falta `sqlite3`; el workflow debe instalarlo con `npm ci`.

## Restricciones
- No desplegar.
- No reemplazar el workflow vigente por la variante simplificada del parche.
- No marcar SQLite como integrado o probado hasta completar la prueba real en Actions.

## Actualización de transferencia SQLite — 2026-12-24
- [x] Recuperado desde Library el ZIP original `SOSPY_SQLITE_PERSISTENCE_PATCH.zip` (21.595 bytes).
- [x] Integridad ZIP PASS; SHA-256 confirmado: `fa019be619838a49fbcbf7662beb82c137634d7778c1a3fa3db894eea642adc3`.
- [x] Inventario confirmado: 7 archivos (README, workflow, database.js de 70.462 bytes, database_path.js, police_workflow.js, tests/database_path.test.js y server/ENVIRONMENT.example).
- [x] Confirmado que el paquete incluye la prueba Node que cierra y reabre `EmergencyDatabase` y verifica que el registro persiste.
- [ ] Transferir los 7 archivos completos a una rama de integración. No se publicó ningún archivo en esta iteración.
- [ ] Fusionar en el workflow existente los paths y pasos de sintaxis/prueba; conservar la generación de lockfile, `npm ci` y verificación Firebase Admin 13.x. El workflow incluido en el ZIP omite la generación/publicación del lockfile y no debe reemplazar directamente el vigente.
- [ ] Ejecutar `npm ci`, `node --check` y `node tests/database_path.test.js` después de integrar.
- [ ] No desplegar ni declarar persistencia validada hasta que la prueba de cierre/reapertura pase con el driver `sqlite3` real.

**Bloqueo actualizado:** el ZIP sí está recuperado y verificado. El límite actual es el puente de transferencia: las acciones GitHub disponibles aceptan contenido textual/Base64 como argumento, pero no pueden leer directamente el archivo del contenedor; no se dispone de una acción de carga de archivo local. El archivo `database.js` debe publicarse íntegro, sin truncarlo ni reconstruirlo.


## SQLite — actualización 2026-12-24
- [x] Crear `dashboard/emergency-dashboard-master/server/ENVIRONMENT.example` en `integration/sqlite-persistence` desde el ZIP original; commit `d7f94ee8d829179c4f688cbd0176c5ffcca80436`.
- [x] Leer de vuelta el archivo desde GitHub y confirmar su contenido y SHA `ad3cb5bb0bc80bd0c25aba6c9618d585872dad3c`.
- [ ] Fusionar validaciones en workflow existente sin reemplazar sus pasos de lockfile.
- [ ] Ejecutar `npm ci`, comprobación de sintaxis y prueba real SQLite de cierre/reapertura.


## CI SQLite — 2026-12-24
- [x] Fusionados los filtros de paths y pasos de sintaxis/SQLite en el workflow existente, sin perder generación/publicación del lockfile, `npm ci` ni comprobación Firebase Admin 13.x. Commit `1bfa6f17bbe0c549480a90cef77845e726c4faba`.
- [ ] No se ha lanzado GitHub Actions; evitar gasto hasta cerrar auditoría de archivos.
- [ ] Revisar identidad SHA del `database.js`, `database_path.js`, `police_workflow.js`, test, README, plantilla y el archivo duplicado `02_database.js`.
- [ ] Después ejecutar el workflow y corregir fallos antes de continuar.


## Auditoría de archivos SQLite — 2026-12-24
- [x] Comparados los seis archivos no-workflow del ZIP contra SHA de GitHub: coincidencia exacta en README (`01_README_SQLITE_PERSISTENCE.md`), `database.js`, `database_path.js`, `police_workflow.js`, `server/ENVIRONMENT.example` y `tests/database_path.test.js`.
- [x] Confirmado que `02_database.js` era byte-a-byte idéntico a `database.js` por SHA de blob compartido; eliminado el duplicado en `integration/sqlite-persistence`, conservando `database.js`.
- [x] Verificada la presencia de `package.json` y `package-lock.json` con `sqlite3` ya declarado.
- [ ] Ejecutar validación automatizada (workflow) y corregir cualquier fallo antes de avanzar.


## Cierre de validación SQLite — 2026-12-24
- [x] Corregir el fallo inicial de creación/orden de tablas `auth_users` y `auth_audit_logs` serializando las operaciones y propagando errores.
- [x] Ejecutar instalación reproducible: `npm ci` PASS (1667 paquetes).
- [x] Verificar Firebase Admin 13.x: instalado `13.10.0`, PASS.
- [x] Ejecutar `node --check` en los cuatro archivos JavaScript: PASS.
- [x] Ejecutar prueba real `node tests/database_path.test.js`: PASS, cierre/reapertura y lectura del dato persistido.
- [x] GitHub Actions run #5, ID `51650054016`, commit `7504da5ea563553a425c54c85f00eb6560c1b106`: SUCCESS.
- [x] Confirmar que no hubo cambios de lockfile pendientes.
- [ ] Revisar el diff final de `integration/sqlite-persistence` y preparar integración a `main` solo después de revisión explícita del alcance.


## Revisión final para integración — 2026-12-24
- [x] Comparar ramas: 24 commits ahead / 2 behind; merge-base identificado.
- [x] Comparar árboles completos: main-only `ENVIRONMENT.example` raíz preservado; archivos SQLite nuevos en rama; sin colisiones de blobs en rutas compartidas esperadas.
- [x] Confirmar package.json/package-lock.json idénticos a main y sqlite3 ya declarado.
- [x] Revisar el test: instancia `EmergencyDatabase`, inserta dato, cierra, reabre y verifica persistencia.
- [x] Corregir README para reflejar validación GitHub Actions aprobada.
- [ ] Abrir PR de borrador hacia main, verificar estado mergeable y mantener sin merge.


## PR SQLite #1 — 2026-12-24
- [x] Abrir PR #1 en borrador hacia `main`.
- [x] Revisar archivos del diff y documentar que el archivo raíz `ENVIRONMENT.example` de main debe conservarse.
- [ ] Resolver estado GitHub `mergeable=false / dirty` sin modificar main.
- [ ] Revalidar PR y mantenerlo en borrador hasta que el resultado sea limpio y revisado.


## Auditoría final PR SQLite #1 — 2026-12-24
- [x] Revisión de alcance y estado mergeable del PR.
- [x] Restaurar íntegramente PLAN.md, TODO.md y BLOQUEOS.md desde el commit previo a la auditoría; el diff ahora conserva el historial (sin eliminaciones).
- [x] Completar revisión estática del módulo SQLite, helper de rutas, prueba y workflow.
- [ ] Resolver transacciones que comparten conexión SQLite mediante una cola común y endurecer validación de rutas contra enlaces simbólicos en componentes ancestrales.
- [ ] Añadir pruebas de concurrencia, rutas con symlink ancestral, errores de backup/migración y cierre público.
- [ ] No fusionar ni desplegar.


## Hallazgos de auditoría y condición de aprobación — 2026-12-24
- [x] Restaurado el historial completo de los documentos del proyecto.
- [x] Revisada la prueba CI existente; solo cubre instalación, sintaxis y persistencia simple.
- [ ] Cola transaccional única para todas las operaciones BEGIN/COMMIT/ROLLBACK que usan la misma conexión.
- [ ] Validación segura de todos los segmentos de ruta y pruebas de symlink ancestral.
- [ ] Pruebas para el método público close(), concurrencia, backup/migraciones fallidas e integridad referencial.
- [ ] Evaluar npm audit y permisos contents:write del workflow.
- No pedir aprobación ni fusionar hasta resolver estos puntos.


## SQLite — serialización compartida y concurrencia — 2026-12-24
- [x] Añadido `_runSerializedTransaction` con una cola FIFO compartida por toda la conexión.
- [x] Enrutadas por la cola las transacciones de asignación policial, transición de asignación y alta de evidencia con límites.
- [x] Añadido test concurrente que comprueba orden, ausencia de solapamiento de `BEGIN IMMEDIATE` y continuidad de la cola después de rollback/error.
- [ ] Prueba aún no ejecutada; no marcar PASS hasta ejecutarla con `sqlite3` real.
- [ ] Siguiente: revisar/validar esta corrección; luego endurecer `database_path.js` contra symlinks en componentes ancestrales.
- CI completo queda para después de la corrección de rutas, como se acordó. No fusionar ni desplegar.


## Rutas SQLite — validación de componentes ancestrales — 2026-12-24
- [x] `prepareDatabaseDirectory` ahora recorre desde la raíz cada segmento hasta el directorio de datos.
- [x] Usa `lstat` por segmento y rechaza enlaces simbólicos/junctions detectables y elementos no directorio.
- [x] Crea segmentos ausentes individualmente, valida la creación y mantiene permisos 0700 en el directorio final.
- [x] Rechaza symlink en el archivo SQLite final y agrega pruebas para symlink ancestral y archivo final.
- [ ] Ejecutar prueba integrada y workflow CI; el cambio aún no tiene resultado PASS.
- Limitación TOCTOU: el chequeo `lstat` y la apertura SQLite no son atómicos; la implementación no elimina carreras de sustitución concurrente. No se afirma protección absoluta.
- [ ] Tras CI, continuar con `EmergencyDatabase.close()`, política de claves foráneas, permisos del workflow y `npm audit`.


## Resultado de CI — rutas ancestrales y concurrencia — 2026-12-24
- [x] Run #9 SUCCESS: https://github.com/jorgefepa1996/S.O.S-PY-FINAL-2027/actions/runs/51657376426.
- [x] `npm ci`, verificación Firebase Admin 13.x, sintaxis de los cuatro archivos y prueba integrada SQLite: PASS.
- [x] La prueba integrada ejecutó tanto la cola transaccional concurrente con recuperación tras rollback como los casos de symlink ancestral y symlink del archivo de base.
- [ ] Pendiente: prueba/corrección de `EmergencyDatabase.close()`, política de integridad FK, revisión de permisos del workflow y auditoría `npm audit`.
- Limitación TOCTOU permanece documentada; no se afirma eliminación de carrera de sustitución concurrente.
- No modificar `main`, no fusionar ni desplegar.


## Cierre público SQLite — 2026-12-24
- [x] Corregido EmergencyDatabase.close(): promesa, espera de inicialización/cola, idempotencia y propagación de errores.
- [x] Añadida cobertura para cierre concurrente/pendiente, rechazo de nuevas transacciones, fallo simulado y reintento.
- [ ] CI pendiente; no marcar validación como aprobada hasta consultar el run.
- [ ] Próximo bloque: política de integridad FK; después permisos del workflow y npm audit.


## Resultado cierre público — CI run #11 — 2026-12-24
- [x] GitHub Actions run #11 SUCCESS: https://github.com/jorgefepa1996/S.O.S-PY-FINAL-2027/actions/runs/51657785490.
- [x] Instalación npm ci, verificación Firebase Admin 13.x, sintaxis y prueba SQLite integrada: PASS.
- [x] Prueba del método público close() confirma espera de la cola, rechazo de nuevas transacciones durante cierre, propagación de error simulado, reintento y persistencia tras reapertura.
- [ ] Próxima tarea: integridad FK; luego permisos del workflow y auditoría npm audit.


## Validación definitiva de close() — CI run #14 — 2026-12-24
- [x] Run #14 SUCCESS: https://github.com/jorgefepa1996/S.O.S-PY-FINAL-2027/actions/runs/51658112929.
- [x] Se corrigió la aserción asíncrona que hizo fallar run #13; el test ahora espera la promesa rechazada correctamente.
- [x] Prueba integrada pública PASS: espera de transacción en curso, dos llamadas close() comparten promesa, no se aceptan nuevas transacciones, cierre idempotente, error del driver propagado y reintento correcto.
- [ ] Siguiente: política FK; luego revisión permissions del workflow y npm audit.


## Integridad FK — CI run #18 SUCCESS — 2026-12-24
- [x] verifyIntegrity() ahora bloquea schemaReady ante cualquier violación FK; quick_check corrupto también bloquea.
- [x] No hay auto-reparación: conserva registros y reporta cantidad + muestra diagnóstica.
- [x] Tests: DB íntegra acepta arranque; DB preexistente con referencia huérfana rechaza schemaReady y mantiene integrityCheckOk=false.
- [x] Run #18 SUCCESS: https://github.com/jorgefepa1996/S.O.S-PY-FINAL-2027/actions/runs/51662049094.
- [ ] Próximo: permisos mínimos del workflow; después npm audit.


## Validación final FK/readiness — CI run #20 — 2026-12-24
- [x] authReady y schemaReady quedan detrás de las migraciones y las verificaciones de integridad.
- [x] Base limpia: ambas readiness resuelven; base con FK huérfana: ambas rechazan con SQLITE_FOREIGN_KEY_CHECK_FAILED.
- [x] CI run #20 SUCCESS: https://github.com/jorgefepa1996/S.O.S-PY-FINAL-2027/actions/runs/51662226856.
- [ ] Próxima tarea: permisos mínimos del workflow; luego npm audit.


## Endurecimiento de permisos CI — 2026-12-24
- [x] Workflow backend limitado a contents: read.
- [x] Retirados los pasos que regeneraban y publicaban package-lock.json mediante git push; npm ci ahora comprueba la reproducibilidad sin mutar el repositorio.
- [ ] Run #21 pendiente de completar y revisar.
- [ ] Después: npm audit.


## Resultado npm audit — CI run #23 — 2026-12-24
- [x] CI funcional PASS: npm ci, Firebase Admin 13.x, sintaxis y test SQLite.
- [!] Auditoría completa: 51 vulnerabilidades — 2 critical, 24 high, 16 moderate, 9 low.
- [!] `npm audit --omit=dev` informa los mismos 51 porque `react-scripts`, React Testing Library, tipos y herramientas de build/test están declarados en `dependencies` en vez de `devDependencies`.
- [!] Directas señaladas por audit: `firebase-admin` moderate, `react-scripts` high, `sqlite3` high. Transitivas críticas: `tar` y `websocket-driver`.
- [ ] Remediación pendiente. No ejecutar `npm audit fix --force`: las rutas de corrección propuestas incluyen saltos major (`firebase-admin` 14.x, `sqlite3` 6.x y cambios de la cadena `react-scripts`). Primero mapear rutas, revisar compatibilidad y separar dependencias runtime/dev con validación.


## Remediación de dependencias — iteración 1 — 2026-12-24
- [x] Eliminada la resolución vulnerable anidada `sockjs/node_modules/websocket-driver@0.7.5`; SockJS queda fijado mediante override a `websocket-driver@0.8.3`.
- [x] Lockfile regenerado y comprometido; CI #28 SUCCESS con `npm ci` estricto y prueba de resolución de versión.
- [x] Auditoría nueva: 50 vulnerabilidades (1 critical, 23 high, 17 moderate, 9 low). Antes: 51 (2 critical, 24 high, 16 moderate, 9 low).
- [ ] Pendiente crítico: `tar` (arrastrado por `sqlite3@5.1.7` y `node-gyp@8.4.1`).
- [ ] Pendiente alto: `sqlite3@5.1.7`, `react-scripts@5.0.1` y transitivas. No forzar upgrades major sin validar compatibilidad.
- [ ] Siguiente iteración: seleccionar y probar una solución segura para la cadena `sqlite3`/`tar`; luego planificar la salida de Create React App.


## Remediación `sqlite3` / `node-gyp` / `tar` — 2026-12-24
- [x] Trazadas ambas rutas a `tar@6.2.1`: dependencia directa de `sqlite3@5.1.7` y dependencia transitiva de `node-gyp@8.4.1` vía `make-fetch-happen`/`cacache`.
- [x] Revisada la propuesta automática: `sqlite3@6.0.1` es major, está marcado deprecated/unmaintained y documenta prebuilds para Node 20.17.0+; el proyecto mantiene `engines.node >=18.17`.
- [ ] No forzar `tar@7` fuera de los rangos `^6` sin prueba de API y de compatibilidad de instalación.
- [ ] Bloqueo: decidir si se eleva la versión mínima de Node o se adopta/migra a un driver mantenido compatible; después ejecutar pruebas completas de persistencia SQLite y `npm audit`.
- [ ] La vulnerabilidad crítica `tar` sigue pendiente; auditoría no limpia.


## Validación aislada tar 7.x / SQLite — 2026-12-24
- [x] Workflow aislado creado en `test/tar7-sqlite-node18-node22` con matriz Node 18/22.
- [x] El override `tar@7.5.24` se aplica solo al workspace temporal; el lockfile del PR no se toca.
- [ ] Esperar resultado de Actions run `51665508998`: build desde fuente de sqlite3, smoke test SQL y suite de persistencia en ambos Node.
- [ ] No promover tar 7.x al PR: una prueba de compatibilidad no despeja todos los advisories de 7.x. Mantener la vulnerabilidad crítica `tar` abierta hasta que la auditoría de la solución candidata reporte cero hallazgos aplicables.


## Resultado final prueba aislada tar 7.x — 2026-12-24
- [x] Run `51665508998` SUCCESS en Node 18.20.8 y Node 22.24.0.
- [x] `sqlite3@5.1.7` compilado desde fuente; `node-gyp@8.4.1` y ambas rutas SQLite/node-gyp resolvieron `tar@7.5.24`; SQL smoke test y suite `database_path.test.js` PASS en las dos matrices.
- [x] Resultado retenido únicamente como prueba aislada en `test/tar7-sqlite-node18-node22` (commit `497956ff103102203bd33794408305b57cac9e27`). PR/lockfile de integración sin cambios de dependencias.
- [x] Descartado tar 7.x como solución de seguridad; permanecen advisories aplicables a 7.x.
- [!] Logs de npm ci muestran EBADENGINE en paquetes Firebase/Playwright: varios requieren Node >=20 y uno requiere >=24.12. La matriz de prueba ejecutó pruebas SQLite, no certifica compatibilidad total de la aplicación con Node 18/22.
- [ ] Próxima tarea: investigar driver SQLite mantenido o separación/reemplazo de build toolchain que quite la cadena `sqlite3 → node-gyp → tar`, mantenga Node 18 y 22 y permita audit sin hallazgos; resolver primero la discrepancia real de engines. No usar `npm audit fix --force`.


## Selección preliminar de driver SQLite — 2026-12-24
- [x] Seleccionado para prueba aislada `libsql@0.5.29` con archivo local: fork compatible con SQLite, API better-sqlite3 compatible y Promise API; engines declarados Node >=10 y binding N-API (napi-rs). Dependencias directas: `@neon-rs/load`, `detect-libc`.
- [x] Descartados `node:sqlite` (no disponible en Node 18), `better-sqlite3` moderno (Node 18 fuera de soporte desde v12) y WASM `sql.js`/SQLite official para producción (limitaciones de persistencia en Node).
- [!] No es drop-in del driver actual: hay que adaptar callback API y preservar `lastID/changes`, transacciones serializadas, backups, cierre y readiness.
- [!] Node 18 está EOL desde 2025-04-30; compatibilidad técnica no equivale a runtime seguro. Mantenerlo solo como prueba transitoria y usar Node 22 LTS o superior en producción.
- [ ] Siguiente: workflow aislado Node 18.20.8/22 con `libsql@0.5.29`, archivo real, pruebas de transacción/rollback/backup/reapertura y auditoría completa + producción. No modificar driver ni lockfile del PR antes de validar.


## Auditoría de cierre público SQLite — 2026-12-25
- [x] Verificado en `integration/sqlite-persistence` que `EmergencyDatabase.close()` existe como API pública, es idempotente mediante `closePromise`, espera `schemaReady` y la cola FIFO, espera el callback de `sqlite3.Database.close()` y propaga el error original.
- [x] Verificado que `tests/database_path.test.js` cubre propagación de error de cierre simulado, reintento y liberación del handle después del cierre.
- [ ] Falta evidencia de GitHub Actions para el commit corregido `47c3cf0ddc6323d2a34aaa2b57987b0f5f383aff`: la consulta de `check-runs` y `statuses` devuelve cero comprobaciones y estado `pending`. No marcar esta corrección como validada en CI.
- Evidencia histórica: run `51657785490` fue SUCCESS en `f5feea0bb86f5387ed3a2dbcd3cb776879d41267`; run `51657958356` fue FAILURE en `59c09df3ec8e854c796b6d908b98fb48beac83c0`. Ninguno valida el commit corregido posterior.
- No se modificó código en esta iteración. No fusionar ni desplegar.
- Próxima acción: disparar y verificar el workflow de SQLite sobre el commit corregido; luego continuar con la investigación de la vulnerabilidad crítica `tar`.


## CI disparada para commit corregido — 2026-12-26
- [x] Se activó el workflow existente mediante un cambio de comentario no funcional en `.github/workflows/backend-dependencies.yml`; no se alteraron pasos ni dependencias.
- Commit disparador: `ae9e22ae46095c71694352966082e69bcc99fc04`.
- GitHub Actions run `51890542906`: `queued` al momento de la última consulta. Job `npm-ci-and-sqlite` también `queued`.
- [ ] Esperar resultado terminal y revisar los pasos `npm ci`, sintaxis y `tests/database_path.test.js` antes de declarar PASS o corregir fallos.
- La prueba de este run usa el contenido del commit disparador, que incluye la implementación SQLite corregida ya presente en su historial; no se ha fusionado a `main`.


## Resultado CI SQLite — 2026-12-26 (run 51890542906)
- [x] GitHub Actions terminó **SUCCESS** en commit `ae9e22ae46095c71694352966082e69bcc99fc04`: https://github.com/jorgefepa1996/S.O.S-PY-FINAL-2027/actions/runs/51890542906.
- [x] `npm ci` instaló exactamente desde el lockfile (1666 paquetes); SockJS resolvió `websocket-driver@0.8.3`; Firebase Admin verificado en `13.10.0`; sintaxis de los cuatro archivos JavaScript: PASS.
- [x] `node tests/database_path.test.js`: PASS. La prueba inserta `probe-1 = survives restart`, cierra mediante `EmergencyDatabase.close()`, crea una segunda instancia y lee el mismo valor. También valida espera de transacción encolada, rechazo de nuevas transacciones durante cierre, cierre idempotente, propagación de error simulado y reintento; la prueba de FK huérfana bloquea readiness como se esperaba.
- [ ] Remediar las vulnerabilidades detectadas por npm audit antes de aprobar merge/despliegue. Los pasos audit están configurados para continuar aunque reporten vulnerabilidades.
- Advertencia observada: `@firebase/util@1.15.4` declara engine `node >=24.12.0`, mientras este workflow usa Node 22.24.0; npm lo reporta como EBADENGINE pero no aborta. Requiere triaje de compatibilidad separado.
- No se modificó `main`, no se fusionó PR #1 y no se desplegó.
- Siguiente tarea atómica: investigar la ruta de `tar@6.2.1` y el advisory crítico, sin actualizar dependencias/lockfile hasta validar cadena, motores Node y pruebas.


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


## Prueba de contrato backend con libsql — 2026-12-26
- [x] Inspeccionado `database.js` real (73 KB), `database_path.test.js` y los patrones usados: callbacks run/get/all, busyTimeout, lastID/changes, transacciones FIFO, VACUUM INTO, cierre y readiness.
- [x] Creada rama `test/libsql-backend-contract` independiente de PR #1.
- [x] Implementado shim de compatibilidad exclusivamente para CI; no sustituye el driver real ni cambia producción.
- [x] Workflow configurado para correr la suite existente completa en Node 22.24.0 y 24.12.0 con libsql temporal.
- [ ] Revisar resultado y logs de ambos jobs; corregir cualquier incompatibilidad antes de avanzar.
- [ ] No modificar package.json/package-lock.json ni fusionar PR #1 hasta validar todo el contrato y auditoría global.

- [ ] Run `51892602190` está en ejecución/cola; revisar los dos jobs y corregir cualquier error real del adaptador antes de cerrar la validación.

- [x] Corregida primera incompatibilidad observada en el shim: retirar `_metadata` de filas devueltas por libsql para preservar el contrato de filas de sqlite3.
- [ ] Reejecutar suite completa y revisar el siguiente resultado; no ocultar errores de SQL ni modificar aserciones del backend.

- [x] Node 24.12.0: suite real `database_path.test.js` PASS y audit temporal 0/0 en run `51892667095`.
- [ ] Node 22.24.0: job de la misma ejecución pendiente; no cerrar matriz hasta obtener SUCCESS/FAILURE.


## Cierre Node 22/24 y pruebas extendidas — 2026-12-26
- [x] Node 22.24.0 completó el contrato backend en run `51892667095`.
- [x] Node 24.12.0 completó el contrato backend en run `51892667095`.
- [x] Metadatos: `lastID` y `changes` validados para INSERT/UPDATE/DELETE.
- [x] Transacciones: COMMIT conserva escritura; ROLLBACK descarta escritura no confirmada.
- [x] Backup: `VACUUM INTO ?` crea archivo; cierre/reapertura del archivo de backup conserva solo datos confirmados y pasa `integrity_check`.
- [x] Corregido el adaptador de test: libsql expone `result.changes`; mapear solo `rowsAffected` devolvía cero incorrectamente.
- [x] Run final `51893387413`: Node 22 y 24 SUCCESS; suite existente y extendida PASS; auditorías temporales full/production 0/0.
- [ ] No migrar producción a libsql hasta validar plataforma de despliegue, concurrencia/busy timeout, callbacks de error y backend integrado completo.
- [ ] Importar desde `SOSPY_PRODUCTO_UNICO_2026-12-24(2).zip` (493 archivos), contrastando colisiones y sin reemplazar el trabajo SQLite actual.
- [ ] Incorporar la app policial endurecida al mismo árbol; mantener pendientes de host institucional y configuración Firebase/identificadores nativos como bloqueos de activación, no de preservación del código.
- [ ] Excluir de la importación: `emergencies.db`, reportes/resultados Playwright, archivos de prueba generados y cualquier secreto/configuración privada.
- [ ] Preparar y validar el paquete de importación al repositorio. La transferencia directa de ZIP a GitHub no está disponible desde las herramientas actuales de esta sesión; no declarar importación hasta que exista evidencia en el árbol remoto.
- Fecha objetivo del piloto: 15-01-2027; priorizar integración funcional, seguridad, CI y demo verificable.


## Importación unificada preparada — 2026-12-26
- [x] Paquete saneado preparado: 204 archivos; SHA-256 `3ee16f9f770ca376eb4bf2b997dea4e1e263e82ded62dc809b480c2b338caf0c`.
- [x] Automatización GitHub preparada en rama `integration/sospy-unified-import`: verifica el hash, importa solo rutas permitidas, nunca sobrescribe archivos, crea informe de colisiones y corre pruebas.
- [x] Eliminado de la rama de integración el shim y workflow temporales de libsql; permanecen en la rama de pruebas separada.
- [ ] Cargar el paquete exacto en `imports/SOSPY_IMPORT_PACKAGE_2026-12-26.zip` de `integration/sospy-unified-import`.
- [ ] Verificar ejecución del workflow, resultado `IMPORTACION_INTEGRAL_RESULTADO.md`, pruebas backend y scaffold policial.
- [ ] Comparar y reconciliar colisiones sin sobrescribir el código SQLite actual.


- [x] Corregido el trigger: solo se dispara con el push del ZIP exacto en `imports/`. Las ejecuciones iniciales `51893739931` y `51893783788` fallaron por ausencia esperada del paquete antes de su carga; no importaron archivos ni tocaron código funcional.
- [ ] Confirmar el run posterior a la carga; no usar las ejecuciones prematuras como evidencia de fallo de producto.


## Siguiente iteración — desbloqueo TypeScript dashboard (2026-12-26)
- [x] Parche de compatibilidad `date-fns` 2.30.0 añadido al importador (se aplica tras verificar SHA-256 y extraer el paquete).
- [x] Callback del label de Recharts cambiado para consultar `triggerTypeData` por índice y evitar campos inexistentes en `PieLabelRenderProps`.
- [x] Workflow incorpora reconciliación del lockfile y `npm run build` del dashboard.
- [ ] Ejecutar workflow manualmente desde Actions en `integration/sospy-unified-import`; los commits realizados por la integración no iniciaron un nuevo run automáticamente.
- [ ] Resolver cualquier error nuevo antes de habilitar Flutter.
- [ ] Confirmar Flutter tests y commit de importación solamente después de backend + build PASS.


## Estado actualizado — 2026-12-26
- [x] Corrección de TypeScript dashboard y lockfile.
- [x] Pruebas backend/SQLite PASS.
- [x] Build de producción dashboard PASS (con advertencias ESLint heredadas reportadas).
- [x] Validación Flutter app policial PASS (`flutter pub get`, `flutter test --no-pub`).
- [x] Importación integral guardada en `integration/sospy-unified-import`: 201 archivos nuevos; 1 colisión preservada; no se sobrescribió `server/ENVIRONMENT.example`.
- [ ] Próxima tarea atómica: comparar `server/ENVIRONMENT.example` del paquete fuente con el existente en la rama y reconciliar únicamente variables/documentación faltantes, preservando valores locales y secretos.
- [ ] Pendiente separado de seguridad: remediar las 50 vulnerabilidades npm antes de considerar producción.


## Reconciliación de plantilla y estado de importación — 2026-12-26
- [x] Comparar la plantilla `server/ENVIRONMENT.example` de la rama con la del ZIP fuente unificado.
- [x] Confirmar que las 11 variables y valores coinciden; la rama añade únicamente una nota sobre volumen persistente. No fue necesario modificar la plantilla.
- [x] Conservar el archivo existente para no sobrescribir configuración local ni introducir valores inventados.
- [x] Confirmar que la importación unificada está en `integration/sospy-unified-import` y que el run principal `51897187303` terminó SUCCESS.
- [ ] Auditar y priorizar los faltantes funcionales por componente; distinguir scaffold/pruebas automatizadas de funciones operativas integradas.
- [ ] Remediar y volver a auditar las 50 vulnerabilidades registradas previamente.
- [ ] Resolver warnings ESLint del dashboard y validar lint/build sin ocultar advertencias.
- [ ] Completar validación Android de app ciudadana y app policial (build/APK y dispositivo, con configuración oficial).
- [ ] Resolver host HTTPS institucional y Firebase policial; no usar tokens reales mientras no exista allowlist segura.
- [ ] Diseñar y ejecutar pruebas de integración end-to-end con datos ficticios y despliegue autorizado.


## S.O.S-PY — desarrollo de app policial (estado vigente 2026-12-26)
La importación y el scaffold existen en `integration/sospy-unified-import`. La app todavía no es un producto instalable: faltan plataformas nativas completas y `pubspec.lock` propio, según `mobile/police_response_app/README.md`.

### Próxima secuencia de trabajo
- [ ] Completar proyecto Flutter Android/iOS reproducible cuando estén confirmados los identificadores de paquete/bundle institucionales.
- [ ] Extraer y probar cliente API autenticado desde `main.dart` sin cambiar rutas no verificadas.
- [ ] Añadir pruebas de contrato para `/api/police/mobile/me`, `/assignments`, `/device-token`, `/location` y acciones de asignación, cotejando cada ruta con backend.
- [ ] Probar ciclo de estados de asignación y errores 401/403/404/409/5xx.
- [ ] Aislar la cola offline por identidad institucional y servidor; añadir pruebas de FIFO, reintentos, logout y cambio de usuario.
- [ ] Completar pruebas de FCM, Socket.IO, reconexión y ciclo de vida.
- [ ] Completar validación GPS/background Android; definir implementación iOS por separado.
- [ ] Ejecutar análisis, tests, builds y pruebas de integración en cada cambio.

### Regla
Una sola tarea funcional por iteración. No crear mocks que aparenten integración real: los tests unitarios pueden usar dobles, pero el contrato debe contrastarse con rutas y middleware del backend.


## Cola offline policial — actualización 2026-12-26
- [x] Implementar partición por UID Firebase + origen HTTPS institucional.
- [x] Vincular todos los puntos de uso de la cola al agente autenticado y servidor actual.
- [x] Añadir pruebas de aislamiento multiagente, aislamiento entre servidores, no reproducción de cola heredada, FIFO/reintento y validación del ámbito.
- [ ] Ejecutar `flutter pub get`, `flutter analyze` y `flutter test` en GitHub Actions; corregir errores antes de cerrar.

- [x] Corregir el inventario del verificador: añadir `police_outbox_test.dart` y ajustar el total esperado a 13 archivos.
- [ ] Obtener una ejecución CI posterior con `flutter pub get` y `flutter test --no-pub` aprobados; no cerrar la tarea todavía.


## S.O.S-PY — desarrollo del cliente REST policial
- [x] Separado el transporte HTTP autenticado de `main.dart` en `mobile/police_response_app/lib/police_api_client.dart`.
- [x] Centralizada la obtención del Firebase ID token, encabezados JSON, timeout, serialización de solicitudes y manejo uniforme de errores HTTP.
- [x] Restringidas las solicitudes a rutas internas del origen HTTPS institucional; el cliente rechaza métodos HTTP no admitidos y rutas que intenten cambiar de servidor.
- [x] Integrado el cliente en la carga de perfil/asignaciones, registro FCM y envío de acciones pendientes.
- [ ] Continuar con la extracción del canal Socket.IO autenticado y su ciclo de reconexión, manteniendo el mismo origen institucional.


## Desarrollo continuo — app policial (2026-12-26)
- [x] Corregir bloqueo permanente del flush offline cuando no existe usuario autenticado: guardia previa a activar `_flushing` y liberación garantizada en `finally`.
- [x] Liberar el `http.Client` de `PoliceApiClient` al salir de la pantalla operativa.
- [ ] Desarrollar servicio de sesión policial para coordinar identidad Firebase, ciclo de vida del cliente API y limpieza segura al cambiar/cerrar sesión.
- [ ] Integrar estado operativo de disponibilidad del agente con unidad/turno/permisos conforme a contratos existentes del backend.
- [ ] Completar flujo de asignaciones policiales, incluida resolución/cierre solo cuando el backend exponga el estado y endpoint correspondiente.
- [ ] Desarrollar reconexión coordinada REST/Socket.IO/FCM y recuperación de estado tras pérdida de conectividad.
- [ ] Completar app ciudadana, dashboard y backend con el mismo enfoque de integración funcional continua.


## Implementación de sesión policial — 2026-12-26
- [x] Centralizar acceso a Firebase Auth en `PoliceSession`.
- [x] Centralizar validación de UID y obtención de Firebase ID token.
- [x] Conectar login y operaciones de la app al servicio compartido.
- [x] Permitir cerrar sesión conservada y cambiar de agente desde la pantalla de acceso.
- [ ] Conectar cambios de `authStateChanges` con el ciclo de vida del socket, temporizadores y seguimiento de ubicación para invalidar recursos al cambiar identidad desde cualquier punto.


## S.O.S-PY — identidad única para REST y tiempo real (2026-12-26)
- [x] Inyectar `PoliceSession` en `PoliceApiClient`; el cliente REST ya no consulta `FirebaseAuth.instance` por separado.
- [x] Obtener el Bearer token mediante `PoliceSession.requireIdToken(forceRefresh: true)`, compartiendo la misma frontera de identidad usada por login y Socket.IO.
- [ ] La gestión de cambios de UID y cierre remoto de sesión debe invalidar socket, sincronización y seguimiento antes de considerar completo el ciclo de identidad.


## S.O.S-PY — invalidación automática de sesión policial (2026-12-26)
- [x] Escuchar `authStateChanges` desde la pantalla operativa y detectar cierre o cambio de UID.
- [x] Al cambiar identidad, desconectar Socket.IO, detener temporizadores, bloquear nuevos flush y limpiar datos visibles del agente anterior.
- [x] Detener el servicio GPS en segundo plano y limpiar la cola local del UID anterior.
- [x] Si la sesión termina, volver al acceso policial; si cambia el UID, reconstruir la sincronización para la nueva identidad.
- [x] Vincular el servicio GPS Android al UID que lo inició y detenerlo si Firebase informa cierre/cambio de usuario o el UID no coincide antes del envío.
- [ ] Validación integral de ciclo de sesión, cambio de agente, carrera de solicitudes y proceso Android en dispositivo/CI.

- [x] El cliente REST captura el UID que inicia cada solicitud, comprueba identidad antes de enviar y descarta la respuesta si el agente cambió durante la operación.

## Desarrollo app policial — continuidad de identidad (2026-12-26)
- [x] Conectar la pantalla operativa a `PoliceSession.changes` y mantener la suscripción bajo ciclo de vida de widget.
- [x] Serializar invalidaciones para que cambios rápidos de UID no se pierdan mientras se detienen recursos asíncronos.
- [x] Impedir que una transición antigua reactive timers, Socket.IO o sincronización si ya existe otra identidad autenticada.
- [x] Cerrar la suscripción de autenticación del servicio Android en todas las rutas de parada controladas.
- [ ] Validación integral Flutter/Android y pruebas de cambio de agente, cierre durante petición y parada del servicio: reservada para la etapa final de validación.

## App policial — aislamiento de operaciones asíncronas (2026-12-26)
- [x] Vincular registro/confirmación FCM al UID y al token exactos de la operación.
- [x] Descartar resultados tardíos de carga cuando la sesión ya cambió.
- [x] Capturar el ámbito de UID/servidor antes de solicitar GPS y no atribuir una ubicación tardía a otro agente.
- [x] Volver a comprobar UID durante la solicitud de permisos y al completar el arranque del seguimiento Android.
- [ ] Incluir escenarios de cambio de UID durante GPS, FCM y arranque de servicio en la validación integral final.

## App policial — callbacks de tiempo real (2026-12-26)
- [x] Aislar callbacks Socket.IO por instancia de socket y UID autenticado.
- [x] Descartar eventos tardíos de sockets sustituidos o de sesiones anteriores.
- [x] Vincular la lectura del estado del servicio de seguimiento al UID observado al iniciar la consulta.
- [ ] Cubrir eventos tardíos tras logout/cambio de agente y reanudación de app en validación integral.

## App policial — reautenticación rápida (2026-12-26)
- [x] Centralizar activación de timers, sincronización y Socket.IO.
- [x] Encolar la activación cuando un nuevo UID aparece durante la invalidación de la sesión previa.
- [ ] Validar secuencias logout/login rápidas y múltiples cambios de agente durante la validación integral final.

## Cola offline policial — retención entre sesiones (2026-12-26)
- [x] Conservar las acciones pendientes del agente al cerrar sesión; no eliminarlas automáticamente.
- [x] Mantener el aislamiento estricto por UID y servidor para impedir que otro agente las procese.
- [ ] Definir y validar política institucional de expiración/depuración de colas antiguas, con trazabilidad y sin reasignación de acciones.
- [ ] Validar persistencia y reintento en dispositivo durante el cierre integral.

## App policial — callbacks FCM y sesión (2026-12-26)
- [x] Bloquear actualización de interfaz por notificaciones FCM mientras se invalida una sesión o no hay agente autenticado.
- [x] Aplicar la misma guarda a notificaciones abiertas y mensajes iniciales recuperados por Firebase.
- [ ] Validar recepción, apertura y recuperación de notificaciones con cambio de agente en la etapa integral final.

## Cola offline policial — integridad y persistencia (2026-12-26)
- [x] No tratar datos corruptos o con ámbito incorrecto como cola vacía.
- [x] Bloquear el envío de una acción si falla su persistencia local.
- [x] Informar al operador cuando la cola queda bloqueada sin destruir sus registros.
- [ ] Definir procedimiento institucional de recuperación/depuración de cola corrupta con auditoría.
- [ ] Validar persistencia, corrupción controlada, reintentos e idempotencia en dispositivo y backend durante cierre integral.

## Sesión policial — emisión de ID token (2026-12-26)
- [x] Rechazar token si el UID cambia durante su obtención/renovación.
- [ ] Validar renovación, expiración y cambio concurrente de identidad con Firebase institucional en cierre integral.

## App policial — confirmación de acciones (2026-12-26)
- [x] Propagar el resultado del vaciado de cola a la acción del operador.
- [x] Evitar falsos mensajes de confirmación cuando el servidor rechaza acciones o el vaciado no pudo ejecutarse.
- [ ] Validar respuestas 2xx/400/404/409, desconexión y reintento durante cierre integral.

## App policial — cierre manual de sesión (2026-12-26)
- [x] Unificar logout manual con el listener central de cambios de identidad.
- [x] Evitar borrar acciones offline al pulsar cerrar sesión.
- [x] Evitar exigir UID al mostrar el contador de pendientes cuando no hay sesión.
- [ ] Validar logout desde botón, cambio de agente y pendientes almacenados durante la etapa integral final.

## Marca S.O.S-PY — app policial (2026-12-26)
- [x] Sustituir las etiquetas visibles heredadas S.O.S.PY por S.O.S-PY en la app policial y notificaciones Android.
- [x] Identificar el producto como 911 · Policía Nacional del Paraguay en la app y README.
- [ ] Aplicar la identidad gráfica completa (logotipo, paleta, tipografía y recursos nativos) y validar en dispositivos durante cierre integral.


## S.O.S-PY — tarea ejecutada: base de autorización de búsquedas de identidad
- [x] Añadido módulo de política `ai_authorized_identity_search.js` para búsquedas dirigidas con expediente, sujeto registrado, finalidad, referencia de autorización, permisos, fuentes y vencimiento.
- [x] Añadida prueba unitaria `tests/ai_authorized_identity_search.test.js`.
- [ ] Ejecutar la prueba nueva en el runner Node y corregir cualquier fallo.
- [ ] Integrar la política en una ruta autenticada del backend/Dashboard, enlazada al sistema RBAC y al registro de auditoría existente.
- [ ] Después implementar conectores por fuente con contratos reales; sin fingir disponibilidad de cámaras, audio o telecomunicaciones.
- [ ] Implementar enrolamiento biométrico facial con prueba de vida (parpadeo, apertura de boca y giro de cabeza), plantilla facial y huella vocal vinculadas al mismo expediente, con protección, consentimiento/base jurídica aplicable, retención y revocación.
- [ ] Implementar voz bidireccional y razonamiento contextual de ORIÓN IA en el Dashboard, con respuesta basada en fuentes y supervisión humana.


## S.O.S-PY — componente 1: aplicación ciudadana (2026-12-26)
- [x] Revisado árbol y fuentes actuales en `mobile/panic_button_flutter-master/`; no se reinicia ni sustituye la app original.
- [x] Identificado PIN por defecto `1234` y controles de cuatro dígitos en almacenamiento/pantallas.
- [x] Implementada la migración del PIN local a seis dígitos y el rechazo de valores por defecto/heredados débiles; prueba unitaria añadida, aún no ejecutada.
- [ ] Después: continuar con la activación SOS y el feedback de confirmación, luego persistencia/offline, perfil/contactos, permisos y compatibilidad de plataformas.
- [ ] Validación integral de la app ciudadana queda para la fase final, según la secuencia de desarrollo acordada.

- [x] Corrección de integridad de archivos de seguridad: se retiraron colas de código duplicadas/corruptas al final de `storage_service.dart` y `security_code_screen.dart`; validación de seis dígitos ahora muestra error explícito y el consejo ya no recomienda PIN de cuatro dígitos. Pruebas aún pendientes.
- [ ] Próxima tarea: vincular confirmación/vibración SOS al ACK real del servidor; distinguir alerta guardada localmente de alerta recibida por 911.


## S.O.S-PY — app ciudadana: corrección de build Android (2026-12-26)

- [x] Diagnóstico del run `51922547392`: análisis Dart y tests pasaron; APK falló porque AGP 9.1.1 trata como errores las APIs DSL legacy `android {}` y `kotlinOptions`.
- [x] Alineado el toolchain a AGP 8.13.2, Gradle 8.14.3 y Kotlin 2.2.21 sin modificar lógica funcional ni credenciales.
- [ ] Confirmar run `51923174201` completo (analyze + tests + APK + enforce).
- [ ] Tras build: seguir cerrando funciones ciudadanas independientes y sus pruebas; la prueba física Android/iOS y los datos institucionales se registran como validaciones externas, no se simulan.


## CI Android app ciudadana — 2026-12-26
- [x] Identificar incompatibilidad real: Flutter 3.50.4 requiere Gradle 9.3.1/AGP 9.1.1; AGP 9 no está soportado por el conjunto de plugins heredados del proyecto.
- [x] Fijar Flutter CI a 3.41.4, que incluye Dart 3.11.1 requerido por `pubspec.yaml` y permite toolchain AGP 8.
- [ ] Confirmar el run `51923551438`: `flutter analyze`, `flutter test` y `flutter build apk --debug`.


## App ciudadana — ciclo de vida de pantalla de emergencia (2026-12-26)
- [x] Se conserva la suscripción `statusStream` en un `StreamSubscription` propio de `EmergencyActiveScreen`.
- [x] `dispose()` cancela la suscripción junto con la del GPS, evitando callbacks y referencias a la pantalla después de cerrarla.
- [ ] Validar con `flutter analyze`, suite Flutter y compilación APK en CI tras este cambio.


## Cierre de la app ciudadana — estado verificable 2026-12-26
- [x] Corregir el conflicto `android:exported` del servicio de fondo mediante `tools:replace`, conservando `exported=false`.
- [x] Publicar commit `374883c0aae3f18cd7239911fd4ef0bb21d489ec`.
- [x] `flutter analyze` PASS y `flutter test` PASS en run `51925496599`.
- [ ] Esperar resultado final del build APK del run `51925496599`.
- [ ] Ejecutar y registrar prueba física Android del atajo y del comportamiento en bloqueo/segundo plano.
- [ ] Obtener host HTTPS aprobado y desplegado para probar autenticación Firebase y entrega ACK contra backend real; no inventar host ni credenciales.
- [ ] Revisar y validar los flujos/pantallas ciudadanas restantes antes de declarar el componente cerrado.
- [ ] Para iOS: obtener Bundle Identifier institucional y configuración Firebase iOS oficial; luego compilar y probar en dispositivo Apple.
- [ ] Mantener la app ciudadana como componente activo hasta completar los puntos aplicables; no adelantar el cierre por pasar solamente los tests unitarios.


## App ciudadana — corrección compileSdk de plugins (2026-12-26)
- [x] Diagnosticar el fallo real del run `51925496599`: los metadatos AndroidX exigen API 34; el plugin `geocoding_android` se compilaba con API 33.
- [x] Aplicar compileSdk 34 a los subproyectos Android en `android/build.gradle.kts`, sin elevar minSdk ni targetSdk.
- [ ] Confirmar CI nuevo y obtener APK debug instalable.


## App ciudadana — corrección API 36 (2026-12-26)
- [x] Diagnosticar run `51927541873`: análisis y tests PASS; build APK FAIL por dependencias AndroidX que requieren compileSdk 36.
- [x] Configurar `compileSdk = 36` en el módulo app y subproyectos Android, sin alterar minSdk ni targetSdk.
- [ ] Confirmar nuevo CI y luego incorporar publicación del APK debug como artefacto descargable para la prueba física.



## Estado vigente — app policial: identidad del producto (2026-12-26)
- [x] Corregir el nombre visible de la app policial de “ORIÓN PY” a “S.O.S-PY · 911 Policía Nacional del Paraguay” en acceso, pantalla operativa y README.
- [x] Incorporar una comprobación de regresión al verificador del scaffold para impedir que reaparezca “ORIÓN PY” en esos elementos.
- [x] CI 51997078128 terminó SUCCESS; la corrección de inventario del scaffold queda verificada.
- [ ] Próxima tarea funcional, después de CI: revisar contratos reales de recepción de asignaciones y acciones policiales contra rutas/middleware del backend; no asumir endpoints ni estados no implementados.
- [!] App policial aún no genera APK/IPA: faltan plataformas nativas completas, identificadores institucionales aprobados, Firebase policial y host HTTPS autorizado.


## Estado vigente — corrección del inventario policial (2026-12-26)
- [x] Identificada la causa del CI `51996317204`: el verificador esperaba 13 archivos, pero el scaffold versionado contiene 16.
- [x] Incorporados al inventario explícito `lib/police_api_client.dart`, `lib/police_session.dart` y `pubspec.lock`; se conserva la validación de cantidad exacta (16).
- [x] CI 51997078128 SUCCESS: inventario de 16 archivos validado.
- [!] No borrar archivos para satisfacer un conteo desactualizado. La app policial no queda validada hasta que pase CI.


## Contrato app policial ↔ backend — hallazgos verificados (2026-12-26)
- [x] Coinciden rutas REST de perfil, asignaciones, registro FCM, ACK de recepción, cambios en_route/on_scene y GPS.
- [x] Coinciden los campos de respuesta de perfil/asignaciones que consume la UI.
- [x] Coincide autenticación REST Bearer Firebase y Socket.IO /police con firebaseIdToken.
- [!] No hay acción móvil de resolución/completado; no confundir en el lugar con emergencia resuelta.
- [!] No hay endpoint móvil específico para turno/disponibilidad del agente.
- [ ] Siguiente: localizar y contrastar el flujo de cierre de emergencia del dashboard/backend, con autorización y auditoría, antes de implementar resolución desde la app policial.


## App policial — bloqueos para el cierre (2026-12-26)
- [x] Revisado el flujo de resolución del dashboard y autorización emergency.resolve.
- [x] Confirmado que el agente móvil no puede resolver el expediente; completar la asignación no lo resuelve.
- [x] Decisión institucional y datos de plataforma/servidor pendientes documentados en BLOQUEOS.md.
- [ ] Continuar desarrollo autónomo sin inventar permisos, credenciales ni host institucional.


## Cliente REST policial — pruebas automatizadas (2026-12-26)

- [x] Crear `test/police_api_client_test.dart` con cobertura de autenticación, serialización, validación de método/ruta, errores y aislamiento de identidad.
- [x] Ampliar el inventario del scaffold de 16 a 17 archivos sin retirar archivos fuente.
- [ ] Confirmar CI completo del commit y corregir cualquier error de compilación/test antes de la siguiente tarea.


## Marca institucional en notificaciones policiales — 2026-12-26

- [x] Corregir títulos de notificación del servicio Android para mostrar `S.O.S-PY` en todos los estados.
- [x] Hacer recursiva la comprobación anti-regresión `ORIÓN PY` en el scaffold policial.
- [ ] Confirmar CI de inventario y pruebas Flutter antes de continuar.


## Cola offline policial — allowlist de contrato (2026-12-26)
- [x] Implementar allowlist de ACK/status y revalidación de registros persistidos; se conserva la cola si detecta datos fuera del contrato.
- [!] Los runs `52003091983` y `52003749184` fallaron por corrupción del bloque de validación en `police_outbox.dart`; causa identificada y corregida.
- [x] Reconstruir el validador sin regex interpolada; commit `72823e9e2ac0427bcea3391f0dd290c518de4939`.
- [ ] Run `52007412357` debe aprobar toda la suite; la cola sigue NO verificada hasta SUCCESS.


## App policial — pruebas de sesión (2026-12-26)
- [x] Añadidas pruebas deterministas de las guardas de identidad de `PoliceSession`.
- [x] Inventario del scaffold actualizado a 18 archivos.
- [ ] Confirmar CI completo del commit; no marcar verificado hasta SUCCESS.


## App ciudadana — normalización CI y ANR de arranque (2026-12-27)
- [x] Normalizador común de CI aplicado en login, registro, persistencia de perfil y recuperación de contraseña.
- [x] Pruebas unitarias del normalizador añadidas.
- [ ] CI ciudadano pendiente.
- [ ] Diagnosticar y corregir el bloqueo al iniciar: el arranque espera inicialización Firebase, notificaciones y servicio de fondo antes de mostrar la primera pantalla. La corrección debe mantener Firebase inicializado antes de usar Auth/Firestore.

- [ ] Reejecutar CI ciudadano sobre HEAD `0d4b72314f01208777738c2e9f3a8f31c8fbc4d5`; el run `52048240562` quedó cancelado antes de validar el cambio final.


## App policial — carrera de renovación de token (2026-12-27)

- [x] Prueba con Future controlado para cambiar UID mientras Firebase entrega el token del agente anterior.
- [ ] Validar analyze/tests y verificador del scaffold en CI `52050287876` sobre commit `1908ffc26106f80352f7489fc403ef7cf0568edc`.

## App ciudadana — investigación ANR y compatibilidad Android (2026-12-27)

- [x] Inspeccionar el arranque real en `main.dart`: las inicializaciones de notificaciones y servicio foreground estaban bloqueando la llamada a `runApp()`; HomeController y sensores también se iniciaban antes de mostrar UI.
- [x] Mover servicios secundarios después de `runApp()` y aislar errores de cada inicialización.
- [ ] Ejecutar CI ciudadano completo (analyze, tests, APK debug) para commit `658f1e0a4431315659cdaa82d10bc212e0b61e69`; corregir cualquier fallo antes de entregar APK.
- [ ] Probar apertura en Tecno Spark Go 1 Android 14.0.1 y obtener ANR trace si persiste.
- [ ] Validar mínimo Android efectivo y compatibilidad con versiones anteriores y posteriores; revisar permisos foreground service por nivel API sin romper dispositivos antiguos.
- [ ] Contrastar app con backend/Dashboard usando solo endpoint HTTPS aprobado; la falta de servidor puede causar fallos de conexión, pero no se considera causa del ANR sin evidencia.


## App ciudadana — registro y fallo secundario FCM (2026-12-27)
- [x] Aislar FCM del resultado principal del registro después de guardar Auth, Firestore y perfil local.
- [ ] Confirmar CI del commit a014ed97cee57566f8d9ea3fad398dd0e81aade7.
- [ ] Confirmar estado de la cuenta original en Firebase antes de eliminar o volver a registrar.
- [ ] Descargar y verificar la APK solo después de CI SUCCESS.


## Recuperación de contraseña — correo y CI (2026-12-27)
- [x] Corregir comparación literal del correo en Firestore mediante normalización segura (trim + lowercase), manteniendo la coincidencia obligatoria con la CI.
- [x] Añadir tests de normalización de correo.
- [ ] Validar CI ciudadano y corregir cualquier fallo.
- [ ] Si sigue sin coincidir, comprobar documento de perfil en Firebase para UID de la cuenta existente; no borrar ni duplicar usuario.



## Integración app policial — validación de ID de asignación (2026-12-27)
- [x] Detectada discrepancia: la cola offline admitía IDs genéricos, pero el backend solo acepta `asg_` seguido de 20 a 50 caracteres alfanuméricos/guion.
- [x] Alineado el validador local y actualizados los casos positivos de la suite.
- [x] Reparar el validador truncado y retirar el fragmento duplicado que dejaba el archivo Dart sintácticamente inválido (commit `053ef46ffac24819b9d72f9a991e24375a702d66`).
- [x] CI policial run `52068034394` SUCCESS para reparación del validador (commit `053ef46`).
- [x] Alinear IDs de asignación en pruebas REST al patrón real `asg_` + 20–50 caracteres.
- [ ] CI run `52068338292` del commit `008a06c` en cola; pendiente resultado.


## App policial — bootstrap Android/iOS aislado en CI (2026-12-27)
- [x] CI previo 52068338292 SUCCESS (commit 008a06c).
- [x] El workflow ejecuta el verificador del scaffold original antes de generar plataformas nativas en el workspace temporal del runner.
- [x] Incorporar flutter analyze, flutter test y flutter build apk --debug después del bootstrap.
- [ ] Verificar CI nuevo y corregir errores antes de la siguiente tarea.
- [ ] Revisar los archivos Android/iOS generados y las declaraciones de permisos/servicios antes de incorporarlos al repositorio.


## App policial — limpieza de analyzer y validación nativa (2026-12-27)
- [x] Diagnóstico de `52068588976`: generación Android/iOS temporal y resolución de dependencias correctas; analyzer detectó `_lastRealtimeSignal` sin uso.
- [x] Retirado el campo no consumido y sus actualizaciones redundantes en callbacks Socket.IO.
- [ ] CI `52068933847` debe completar `flutter analyze`, `flutter test` y build APK debug.
- [ ] Publicar artefacto técnico temporal de plataformas generadas para revisión antes de incorporarlas al árbol fuente.


## App policial — corrección de toolchain tras run 52068933847 (2026-12-27)
- [x] Run `52068933847` cerrado como FAILURE: `flutter analyze` detectó importación Material obsoleta con Flutter `3.50.4`; tests y APK fueron omitidos.
- [x] Workflow fijado a Flutter `3.41.4` con caché y reporte de versiones para evitar cambios inesperados de `stable`.
- [ ] Confirmar analyze, tests y build APK en el siguiente CI.
- [ ] Si CI pasa, agregar retención temporal de plataformas Android/iOS y APK para inspección; no incorporar plataformas hasta revisar manifiesto, Gradle, permisos, servicios y configuración de plugins.


## App policial — build Android y Java (2026-12-27)
- [x] `52069552090`: analyzer SUCCESS; 27/27 tests SUCCESS; APK FAILURE con error `25.0.5.1` al ejecutar Gradle.
- [x] Añadido JDK Temurin 17 al workflow para evitar usar el Java predeterminado del runner.
- [ ] Confirmar nuevo CI completo; si pasa, retener plataformas y APK para inspección.


## App policial — siguiente corrección de compilación (2026-12-27)
- [x] Diagnóstico run 52070075728: build Android requiere core library desugaring por `flutter_local_notifications`; Java 17 y 27 tests pasaron.
- [x] Bootstrap actualizado para configurar desugaring en Gradle Kotlin DSL/Groovy sin sobrescribir plataformas existentes.
- [ ] CI nuevo debe confirmar analyze, tests y APK debug. No retener ni incorporar plataformas hasta SUCCESS y revisión manual.


## App policial — plantilla Gradle Kotlin DSL (2026-12-27)
- [x] Run `52075469905` FAILURE: el template generado no tenía bloque `dependencies`; la etapa de bootstrap abortó, por lo que analyze/tests/build fueron omitidos.
- [x] Corregido `scripts/bootstrap-police-platforms.sh`: ahora agrega el bloque `dependencies { coreLibraryDesugaring(...) }` cuando no existe, en vez de abortar.
- [ ] Validar el nuevo CI completo. No retener ni incorporar Android/iOS hasta que el APK compile y el job termine SUCCESS.


## App policial — conflicto de manifiesto Android (2026-12-27)
- [x] CI `52164450612`: bootstrap SUCCESS, `flutter analyze` SUCCESS y 27/27 tests SUCCESS; APK falló por discrepancia `android:exported` entre el manifiesto generado y el plugin.
- [x] Corregido el bootstrap y el fragmento de servicio con `tools:replace="android:exported"`, conservando el servicio no exportado.
- [ ] Cerrar CI posterior; si APK compila, retener y descargar Android/iOS para inspección. Si falla, corregir antes de incorporar plataformas.

## App policial — artefacto nativo para revisión (2026-12-28)

- [x] Run `52170340336` SUCCESS: bootstrap Android/iOS, analyzer, tests y APK debug pasaron.
- [x] Añadido `actions/upload-artifact@v4` con `retention-days: 7`, condicionado a `success()`, incluyendo Android, iOS y APK.
- [ ] Verificar nuevo CI y descargar el artefacto `police-native-platforms-review`.
- [ ] Inspeccionar manifiestos, Gradle, permisos, servicios y configuración nativa/plugin; no incorporar plataformas hasta completar revisión.
- [ ] Después continuar con la siguiente integración policial autónoma que coincida con contratos reales del backend.

\n\n## App policial — cierre de CI e inspección nativa (2026-12-28)\n\n- [x] Cerrar run `52388879958` como SUCCESS; job `162048036177` y sus 12 pasos completados, incluidos APK debug y carga del artefacto.\n- [x] Descargar artefacto ID `18089248440` y revisar estructura Android/iOS y APK generado.\n- [x] Registrar hallazgos: Android scaffold compila; iOS scaffold solo generado y no compilado; Bundle IDs provisionales y distintos; no hay entitlements ni evidencia APNs; el servicio iOS de tracking solo inicializa y retorna, no implementa ciclo de ubicación.\n- [x] Estimar desarrollo del componente APK policial en **70 %** (estimación de software, no readiness institucional).\n- [ ] Siguiente tarea: comparar rutas y payloads móviles con el backend actual y completar solo una brecha que tenga endpoint/permiso real. No inventar cierre de emergencia móvil.\n- [ ] No copiar plataformas generadas ni distribuir el APK de CI como release; esperar IDs aprobados, Firebase, host, firma y validación de seguridad.\n

## App policial — hacer verificable el arranque sin Firebase (2026-12-29)
- [x] Capturar fallo de inicialización Firebase antes de `runApp()` y mostrar pantalla de bloqueo informativa.
- [x] Evitar que un fallo de inicialización del servicio de seguimiento impida abrir la app.
- [x] Añadir prueba widget para la pantalla bloqueada sin Firebase.
- [ ] Validar el cambio con CI completo (analyze, tests y APK debug); no distribuir antes del resultado.
- [ ] Para prueba funcional real: incorporar Firebase policial y host HTTPS aprobados, luego generar nuevo APK configurado.


## Corrección puntual del test de arranque policial — 2026-12-29
- [x] Añadir import Material para `TextField` en `police_server_config_test.dart`.
- [ ] Confirmar CI completo en el nuevo commit antes de entregar APK para inspección.


## Auditoría de alta ciudadana — 2026-12-29

- [x] Revisar `AuthService.register`, formulario, login, recuperación, inicialización Firebase, almacenamiento y normalizadores.
- [x] Identificar la lectura Firestore previa a Auth y la posible cuenta huérfana si falla la escritura posterior del perfil.
- [x] Identificar dependencia del login CI→email en Firestore, validación de TLD limitada y recuperación Resend no verificada.
- [x] Confirmar que el flag de simulación existe en almacenamiento pero no gobierna el flujo de autenticación/registro.
- [ ] Obtener reglas Firestore realmente desplegadas y logs de un intento fallido; no inventar la causa runtime.
- [ ] Diseñar y probar la primera corrección atómica del alta, con test que cubra fallo de persistencia y estado de cuenta.
- [ ] Implementar modo demo separado para app ciudadana y app policial, sin tokens ni mensajes a servicios reales.
- [ ] Configurar entorno E2E aislado (Firebase de prueba, backend HTTPS de prueba, dashboard de prueba).
- [ ] Verificar evento ciudadano, ACK backend, visualización dashboard y recepción/asignación policial antes de generar APKs para prueba del usuario.


### Cierre de auditoría del recorrido ciudadano–policía–dashboard
- [x] Confirmar estáticamente el evento SOS ciudadano, autenticación Firebase, persistencia SQLite, ACK y difusión al dashboard.
- [x] Confirmar que la asignación policial actual requiere acción autorizada del dashboard; no es automática.
- [ ] Preparar una unidad/agente ficticios en entorno aislado y verificar que la asignación aparece en la app policial.


## Flujo de autenticación demo ciudadana — 2026-12-29

- [x] Crear servicio local independiente de Firebase Auth/Firestore.
- [x] Persistir cuentas y sesión localmente; guardar contraseña solo como derivación con salt.
- [x] Integrar registro/login/logout en AuthService cuando `isSimulationMode` está activo.
- [x] Evitar iniciar conectividad, FCM, sensores y servicios de fondo en modo demo.
- [x] Añadir pruebas de alta, persistencia, login CI/correo, duplicados y contraseña incorrecta.
- [ ] Cerrar CI run `52543779049` (analyze, tests y APK).
- [ ] Añadir entrada visible y explícita al modo demo sin afectar modo institucional.
- [ ] Verificar que home y acciones SOS permanecen simuladas y no contactan backend.


## Siguiente bloque — demo integrada y expediente de identidad (actualizado 2026-12-29)

- [x] Añadir selector explícito de modo demo en Login ciudadano.
- [x] Mostrar advertencia MODO DEMOSTRACIÓN en acceso y registro.
- [x] Evitar recuperación por correo y arranque del servicio SOS de fondo en modo demo.
- [ ] Confirmar CI del selector demo (analyze, tests, APK).
- [ ] Integrar cédula/documento, selfie, prueba de vida y plantilla facial, y huella de voz en el mismo expediente; con consentimiento, minimización, cifrado, control de acceso y auditoría.
- [ ] Crear entorno E2E aislado con datos ficticios: app ciudadana → backend/dashboard → asignación → app policial → ACK/estados.
- [ ] Verificar que ninguna emergencia demo sale a servicios 911 ni a endpoints institucionales.
- [ ] Completar demo equivalente en app policial y dashboard antes de empaquetar entregables.


## Verificación de demo — 2026-12-29

- [x] Comprobar que el selector de MODO DEMOSTRACIÓN y el formulario de registro ficticio están presentes en la app ciudadana.
- [x] Confirmar CI ciudadano run 52544617470: analyze, tests y build APK debug SUCCESS; artifact publicado, aún no inspeccionado/entregado.
- [x] Confirmar que run 52543779049 terminó CANCELLED y no usarlo como evidencia.
- [x] Auditar entrada policial: Firebase obligatorio y host HTTPS institucional obligatorio; no existe acceso demo offline.
- [ ] Implementar acceso demo policial local y aislado con pruebas; no usar Firebase ni host institucional.
- [ ] Implementar y validar simulación SOS ciudadana → Dashboard → asignación → app policial.
- [ ] Completar expediente ficticio de identidad/documento/selfie/prueba de vida/voz y sus pruebas.
- [ ] Inspeccionar APKs y entregar solo tras E2E completo y verificación de aislamiento.


## Tarea: acceso policial demo local — seguimiento 2026-12-29

- [x] Añadir selector de entorno demo/institucional.
- [x] No inicializar Firebase ni servicios operativos durante el arranque ni al entrar en demo.
- [x] Crear registro local con identificador DEMO- y correo @demo.invalid.
- [x] Crear login por código o correo, logout y persistencia local del perfil demo.
- [x] Añadir pruebas de registro, rechazo de identidad real, login, contraseña incorrecta, logout y ausencia de contraseña en claro.
- [x] Añadir pruebas widget para entrada demo sin Firebase.
- [x] Corregir el validador de scaffold para admitir nuevos archivos de código/pruebas sin perder los archivos originales.
- [ ] CI run 52552581322: scaffold, dependencias, analyze y tests SUCCESS; build Android debug continúa IN_PROGRESS. Pendiente resultado terminal del build/artifact.
- [ ] Después de cerrar esta tarea, implementar el panel de operaciones policiales simuladas y conectarlo al Dashboard de pruebas.


## Operaciones policiales demo locales — 2026-12-29
- [x] Cerrar run 52553138150 sobre commit 4d6e9da965e8d2eab11622d54d80cf7e7e935ba3: SUCCESS en scaffold, dependencias, analyze, pruebas, build Android debug y artefacto.
- [x] Crear servicio local de asignación ficticia y transiciones ordenadas assigned → accepted → enRoute → onScene.
- [x] Incorporar controles de aceptación, en camino y en escena en el panel policial demo.
- [x] Añadir pruebas de máquina de estados para recorrido válido, saltos inválidos, ausencia de asignación y reset.
- [ ] Validar el nuevo commit con CI completo (analyze, tests y APK).
- [ ] Luego implementar el entorno backend/dashboard de simulación con datos ficticios y contratos existentes.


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


## App ciudadana — recuperación local demo (2026-12-30)
- [x] Implementar `resetPassword` local para cuenta demo con CI y correo coincidentes.
- [x] Generar salt nuevo, derivar hash de contraseña y cerrar la sesión anterior.
- [x] Añadir tests de recuperación válida y rechazo de datos no coincidentes.
- [ ] Confirmar CI; conectar la función a la UI de recuperación en la siguiente tarea.


## Dashboard — siguiente corrección CI (2026-12-30)
- [x] Identificar import ESM de `react-leaflet` como causa del fallo Jest.
- [x] Aislar la prueba de login del componente de mapa.
- [ ] Reejecutar tests y build; revisar el lockfile generado antes de consolidarlo.


## Dashboard — entorno de pruebas
- [x] Añadir implementación mínima de `window.matchMedia` en `src/setupTests.ts` para jsdom.
- [ ] Confirmar en CI el test de login y la compilación de producción.


## Dashboard web — siguiente validación
- [ ] Ejecutar CI tras fallback defensivo de `matchMedia`; confirmar suite Jest y build de producción.
- [ ] Si vuelve a fallar, corregir únicamente el siguiente error demostrado por logs.


## Dashboard web — siguiente validación tras corrección (2026-12-30)
- [x] Diagnosticar run `52787096280`: instalación `npm ci` pasó; test falló porque `matchMedia` devolvió `undefined` y `ThemeContext` accedió a `.matches`.
- [x] Aplicar guard defensivo en `ThemeContext.tsx` (commit `abebe5a2d58bc45df112240215a789b9107f058c`).
- [ ] Repetir CI: tests React y build producción deben terminar SUCCESS.
- [ ] Después revisar lockfile artifact `18255557360` antes de versionarlo.

## Siguiente validación Dashboard — 2026-12-30
- [x] Primera advertencia `react-hooks/exhaustive-deps` de `AnalyticsDashboard.tsx` corregida de forma acotada.
- [ ] Revisar el CI disparado por el commit `f2bfb5a820977422bdfa53ce0afec07da89bc172`.
- [ ] Si falla por otra advertencia, abordar solo la siguiente advertencia y repetir validación.

## Dashboard — siguiente comprobación
- [x] `AuditLogs.tsx`: estabilizar `applyFilters` con `useCallback` y declarar dependencias del efecto.
- [ ] Revisar CI disparado por `dea161f21c481ce9a883847f26d7c279ca965874`.


## Dashboard — iteración CI BackupManager (2026-12-30)
- [x] Confirmar run `52794776823`: instalación y tests SUCCESS; build FAILURE por `BackupManager.tsx` (`load` omitida en dependencias del efecto).
- [x] Estabilizar `load` con `useCallback([])` y actualizar el efecto a `[load]`.
- [ ] Verificar el nuevo CI del commit `ae619a944efdf3162dce50cb76357e611f047f69` antes de tocar el siguiente aviso.


## Dashboard — iteración CI EmergencyDashboard (2026-12-30)
- [x] Confirmar run `52795186740`: `npm ci` y tests SUCCESS; build FAILURE.
- [x] Eliminar declaraciones/importaciones sin uso señaladas en `EmergencyDashboard.tsx`.
- [ ] Verificar el nuevo CI del commit `af1e8dedab53efd26351634b4f8f0f5b13f91359` antes de tocar el siguiente componente.


## Dashboard — iteración CI EmergencyDetailsModal (2026-12-30)
- [x] Run `52795512664`: instalación y Jest SUCCESS; build falló por cuatro advertencias en `EmergencyDetailsModal.tsx`.
- [x] Ajustar dependencias de los tres efectos mediante valores derivados de rol/permisos y eliminar la función no utilizada.
- [ ] Verificar el nuevo CI del commit `76f445f0f043dd42ce4c220b88ce9152f0620a92`; no tocar otros archivos antes del resultado.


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
- [x] Limitar Dashboard CI: cancelar ejecuciones anteriores de la misma rama al iniciar una nueva y establecer timeout de 15 minutos (commit `96bb6338753ef80255b4e7f843522ab6617358c7`).
- [ ] Comprobar que el nuevo run se inicia, que el run `52798823157` queda cancelado/sustituido y que el build termina dentro del límite.
- [ ] Si vuelve a atascarse, capturar logs del build y diagnosticar el comando/proceso concreto antes de tocar código.


## Iteración Dashboard CI — LiveEmergencyDisplay (2026-12-30)
- [x] Limpiar referencias sin uso en `LiveEmergencyDisplay.tsx` (commit `6ce07dc312ee3993c2088fbf0d8b081b9540873a`).
- [ ] Validar build Dashboard en CI; si falla, atender el siguiente error real.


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


## Dashboard — validación operativa en navegador (2026-12-30)
- [ ] Confirmar CI de la prueba Playwright de SOS ciudadano → ACK → Dashboard → marcador de mapa → estado `attending`.
- [ ] Si falla, inspeccionar logs y corregir únicamente el primer defecto reproducible.
- [ ] Añadir validación de resolución/cancelación y consistencia del estado persistido después de la transición `attending`.
- [ ] Ejecutar recorrido integrado de las interfaces ciudadana, Dashboard y policial; no confundirlo con el E2E de backend/socket ya aprobado.

## Ciudadano Android — migración AGP 9 / Kotlin integrado
- [x] Identificado que Flutter 3.50 reinyecta modo Kotlin legacy si `android.builtInKotlin` no está definido.
- [x] Retirado el plugin KGP del módulo de aplicación y habilitado Kotlin integrado.
- [ ] Confirmar CI: analyze, tests, APK y upload artifact.

## Android ciudadano — compatibilidad de CameraX con AGP 9
- [x] Identificado `camera_android_camerax 0.6.30` como plugin incompatible con Kotlin integrado.
- [x] Actualizado `camera` a `^0.12.2` para resolver CameraX con soporte AGP 9.
- [x] Workflow publica el lockfile resuelto como artifact.
- [ ] Confirmar CI completo y conservar el lockfile generado en el repositorio.

## Android ciudadano — device_info_plus
- [x] Identificar `device_info_plus 11.5.0` como siguiente bloqueo AGP 9.
- [x] Actualizar a `^13.3.0` con soporte Kotlin integrado.
- [ ] Verificar resolución y APK en CI; fijar lockfile final.

## Android ciudadano — resolver dependencia de vibración
- [x] Identificar conflicto de rango `device_info_plus` causado por `vibration 2.0.1`.
- [x] Actualizar `vibration` a `^3.3.0`, que elimina esa dependencia transitoria.
- [x] Retirar el pin directo `device_info_plus`.
- [ ] Validar pub get y build Android en CI.

## Ciudadano — modo institucional exclusivo
- [x] Retirar UI, servicio local demo y ramas demo de autenticación.
- [x] Forzar Firebase Auth/Firestore y servicios reales desde el arranque.
- [x] Borrar preferencia de simulación heredada y cubrir migración con test.
- [ ] Confirmar CI completo de PR #17 y corregir cualquier fallo.
- [ ] Validar Auth/Firestore/Cloud Functions reales y el endpoint backend autorizado.

## Onboarding y servicio de fondo institucional
- [x] Quitar slide/activación de simulación del onboarding.
- [x] Retirar respuestas simuladas en disparadores físicos y shake; conservar activación SOS real.
- [ ] Confirmar CI Flutter completo.

## Flutter — vibración y análisis estático
- [x] Actualizar checks `Vibration.hasVibrator()` a retorno no nullable.
- [ ] Confirmar analyze sin warnings, tests y APK en CI.

## Android ciudadano — flutter_contacts
- [x] Identificar `flutter_contacts 2.0.0` como plugin KGP incompatible.
- [x] Actualizar a `^2.6.4`, con soporte Kotlin integrado.
- [ ] Confirmar CI y APK.

## Contactos — API flutter_contacts
- [x] Adaptar `showPicker()` a su retorno `Contact?` en la versión 2.6.4.
- [ ] Confirmar CI completo y build APK.

## Contactos — validación final del picker
- [x] Corregir llaves/ramas duplicadas tras migrar `showPicker()` a `Contact?`.
- [ ] Repetir CI completo.

## Android ciudadano — home_widget
- [x] Identificar `home_widget 0.7.0+1` como plugin KGP incompatible.
- [x] Actualizar a `^0.9.4`, que incorpora soporte AGP 9.x.
- [ ] Confirmar CI y build APK.

## Android ciudadano — package_info_plus
- [x] Actualizar `package_info_plus` a `^10.2.2` con soporte Kotlin integrado.
- [ ] Confirmar CI y APK.

## Android ciudadano — grabación de evidencia
- [x] Actualizar `record` a `^7.2.0` para usar `record_android` compatible con AGP 9.
- [x] Confirmar que el flujo de evidencia ya detiene grabación al pasar a background.
- [ ] Validar compilación y comportamiento de grabación en CI/dispositivo.

## Android ciudadano — sensors_plus
- [x] Actualizar `sensors_plus` a `^7.1.1` para AGP 9 built-in Kotlin.
- [ ] Confirmar APK en CI.

## Android ciudadano — shared_preferences_android
- [x] Forzar `shared_preferences_android >=2.4.24` para compatibilidad AGP 9.
- [ ] Validar resolución y APK.

## Ciudadano — cierre de toolchain y build
- [x] Analyze y pruebas Flutter verdes.
- [x] Build APK debug y publicación de artifact verdes.
- [x] Commit de `pubspec.lock` reproducible.
- [x] Workflow read-only con `flutter pub get --enforce-lockfile` restaurado.
- [ ] Confirmar CI final con lockfile fijado.
- [ ] Validar dispositivo físico y servicios institucionales reales.
