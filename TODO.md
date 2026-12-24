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
