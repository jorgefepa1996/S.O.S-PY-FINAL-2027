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


## Unificación física del producto — estado verificado 2026-12-24
- [x] Recuperar de Library el ZIP fuente original y el paquete unificado existente; comprobar integridad ZIP y SHA-256.
- [x] Confirmar por árbol GitHub que main tiene la app ciudadana.
- [x] Confirmar que main solo tiene 4 entradas bajo dashboard y no contiene la app policial.
- [x] Crear rama de trabajo integration/product-unification-2026-12-24 desde main; main queda intacta.
- [ ] Importar en esa rama los 200 archivos del dashboard/backend del paquete unificado, revisando solapamientos.
- [ ] Importar los 10 archivos del scaffold policial endurecido y conservar el scaffold sin declarar APK/funcionalidad completa.
- [ ] Comparar los 208 archivos ciudadanos del paquete con los ya presentes en main; no sobrescribir sin revisar divergencias.
- [ ] Integrar los cambios validados del PR #1 SQLite y resolver diferencias de package/lockfile/workflow.
- [ ] Añadir CI por componente y ejecutar build/test frontend, backend, Flutter ciudadano y Flutter policial.
- [ ] Remediar las 45 vulnerabilidades reportadas por npm audit, empezando por las 19 altas, con pruebas de compatibilidad.
- [ ] Resolver la advertencia de engine @firebase/util@1.15.4 (Node >=24.12.0) antes de fijar runtime de producción.
- [ ] Revisar Firebase oficial, identificadores de apps y secretos sin introducir credenciales en Git.
- [ ] Crear pruebas E2E ciudadano → dashboard/backend → despacho → recursos policiales y multiagencia.
- [ ] No fusionar ni desplegar hasta superar criterios de aceptación y recibir autorización explícita.


## Iteración de importación física — 2026-12-24
- [x] Verificar integridad y hash del ZIP unificado.
- [x] Contar y revisar archivos objetivo: dashboard/backend 200 archivos / 9,810,853 bytes; app policial 10 archivos / 38,997 bytes.
- [x] Comparar el árbol remoto: dashboard incompleto (4 entradas); app policial ausente.
- [x] Detectar divergencias en manifests/lockfile existentes; no sobrescribirlos.
- [x] Verificar que el scaffold policial no incluye credenciales/keystores/archivos .env.
- [ ] Transferir dashboard/frontend/backend al árbol GitHub conservando rutas y binarios.
- [ ] Reconciliar package.json, package-lock.json, servidor y cambios SQLite6 antes de sustituir archivos existentes.
- [ ] Transferir mobile/police_response_app/ (10 archivos).
- [ ] Ejecutar tests backend, build/test dashboard y flutter analyze/tests de la app policial.
- [ ] Actualizar CI y validar en GitHub Actions.


## Transferencia a GitHub — estado (2026-12-24)
- [x] Se identificaron las acciones Git Data `create_blob` / `create_tree` / `create_commit`; la limitación no es la ausencia de operaciones Git, sino la falta de acceso de esas acciones a los bytes del ZIP local.
- [ ] No existe aún un puente verificable entre `/mnt/data/sospy_sources/SOSPY_PRODUCTO_UNICO_2026-12-24.zip` y el conector GitHub. No afirmar importación.
- [ ] No importar dashboard, app policial ni lanzar CI de importación hasta transferir y verificar los archivos completos.
- [ ] Mantener la reconciliación SQLite: no reemplazar `package.json` ni `package-lock.json` del candidato `sqlite3@6.0.1` / `tar@8.0.2` / Node `>=20.17.0` sin comparación y validación.
- [ ] `main` y PR #1 permanecen intactos; no merge/deploy.
