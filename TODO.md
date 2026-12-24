# TODO — S.O.S-PY-FINAL-2027

## Tarea activa: persistencia configurable SQLite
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


## Evaluación aislada de JCode
- [x] Localizar repositorio oficial y revisar arquitectura, telemetría y riesgos de seguridad.
- [x] Confirmar que el entorno actual carece de Rust/Cargo y no resuelve DNS para GitHub; no se pudo clonar ni ejecutar JCode.
- [x] Registrar el bloqueo y el protocolo de evaluación en `PLAN.md` y `BLOQUEOS.md` en la rama `audit/jcode-isolated-evaluation`.
- [ ] Reanudar en runner Linux desechable con Rust/Cargo y red controlada.
- [ ] Ejecutar pruebas de instalación, checksum, permisos, aislamiento de rutas, telemetría y prompt injection.
- [ ] Emitir decisión documentada de aprobación/rechazo. No instalar en producción ni conceder acceso a S.O.S-PY mientras esté pendiente.


## Evaluación aislada de JCode — preparación del runner
- [x] Fijar el código fuente upstream a commit `236aa648b79f69a70f4a73b18bb413849eec268e`.
- [x] Crear workflow aislado en `.github/workflows/jcode-isolated-evaluation.yml`, rama `audit/jcode-isolated-evaluation`, commit `cdb41ea9596e4fe02db771297eb1612bf55be1db`.
- [x] Configurar runner GitHub-hosted efímero, sin checkout del repositorio S.O.S-PY, sin secretos/credenciales/MCP y con permisos de token vacíos.
- [ ] Revisar el run disparado por el push y corregir cualquier fallo de instalación/compilación antes de avanzar.
- [ ] Después de compilar, ejecutar únicamente pruebas de seguridad aisladas y no destructivas dentro de un workspace descartable.
- [ ] No autorizar JCode para producción ni para acceder a S.O.S-PY.

## Evaluación aislada de JCode — estado tras compilación
- [x] Compilación remota del commit fijado: run `51517575186`, job `159213439889`, conclusión `success`.
- [x] Confirmado que el job completo terminó sin fallos.
- [x] Añadido al workflow un smoke test de CLI sin credenciales: `jcode --version` y `jcode --help`, HOME/XDG temporales y entorno de variables limpio.
- [ ] Ejecutar y revisar el smoke test en el siguiente run.
- [ ] Después, revisar opciones reales de permisos/sandbox del CLI y diseñar pruebas no destructivas de confinamiento de archivos; no inventar flags ni APIs.
- [ ] No ejecutar una sesión de agente ni habilitar MCP/proveedores hasta que exista un aislamiento verificable.
- [ ] Emitir decisión de aprobación/rechazo solo después de completar las pruebas y revisar sus evidencias.


## Evaluación JCode — revisión de aislamiento
- [x] Confirmar run 51518383424: build y smoke test terminados en success.
- [x] Revisar la política de herramientas y documentación de sandbox en el commit upstream fijado.
- [x] Registrar que read_only/tool_allowlist restringen herramientas, pero no confinan filesystem ni procesos; JCODE_HOME/JCODE_RUNTIME_DIR solo separan estado propio.
- [x] Registrar que el backend Docker elastic-linux es opcional y requiere infraestructura dedicada; la guía lo define como canary single-trust, no aislamiento multi-tenant de producción.
- [ ] Inspeccionar jcode --help completo y configuración efectiva por defecto para listar controles reales sin asumir flags.
- [ ] Diseñar y ejecutar pruebas negativas de filesystem/procesos/red en sandbox descartable con archivos canario externos.
- [ ] Revisar riesgos de MCP, subagentes y aprobación de comandos antes de habilitar cualquier agente.
- [ ] Emitir decisión formal de aptitud. Hasta entonces, JCode no tiene autorización para acceder a S.O.S-PY.


## Inspección CLI/config JCode
- [x] Revisar argumentos globales y subcomandos en el código fuente fijado.
- [x] Revisar defaults de configuración y precedencia de variables de entorno.
- [x] Detectar defaults no seguros para nuestra evaluación: perfil de herramientas `full`, built-in tools habilitadas, MCP `auto`, Codemode habilitado.
- [x] Modificar workflow para capturar ayuda completa de CLI raíz, `run`, `serve` y `mcp` sin ejecutar agente; commit `f8b3fe5c505353b119da7312c72bee73fca71005`.
- [ ] Verificar nuevo run y leer salidas completas.
- [ ] Probar config restrictiva en HOME temporal, sin login ni ejecución de agente.
- [ ] Preparar canarios fuera del workspace y pruebas de escape solo tras disponer de host Docker aislado y controles de red/proceso verificables.

## JCode — estado 2026-12-24
- [x] Compilación del commit upstream fijado y smoke test CLI: PASS.
- [x] Captura completa de ayuda CLI (jcode, run, serve, mcp): PASS en run 51583482486.
- [ ] Validar configuración restrictiva efectiva sin provider/agente/MCP; no asumir que los flags de herramientas aíslan filesystem o red.
- [ ] Obtener/validar sandbox de sistema operativo antes de pruebas con canarios fuera del workspace.
- [ ] No autorizar uso de JCode en S.O.S-PY hasta completar evaluación de seguridad independiente.
