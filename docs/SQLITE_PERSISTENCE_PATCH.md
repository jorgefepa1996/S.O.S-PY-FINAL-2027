# Parche de persistencia SQLite — backend S.O.S-PY

## Cambio preparado

El backend fuente del ZIP integrado define actualmente `this.dbPath = path.join(__dirname, 'emergencies.db')`. El parche propone:

- `SOSPY_DATABASE_PATH` como ruta absoluta al archivo SQLite.
- Compatibilidad de desarrollo: si no se define, conserva `emergencies.db` junto al código.
- Rechazo de rutas relativas, de la raíz del sistema y de rutas que apunten a enlaces simbólicos o a un objeto que no sea un archivo regular.
- Creación del directorio dedicado con permisos `0700` y base de datos con permisos `0600`.
- Conservación de `databaseExistedBeforeOpen`, `VACUUM INTO`, respaldos previos a migración, migraciones, foreign keys y cola de transacciones existente.
- `server/ENVIRONMENT.example` documenta `SOSPY_DATABASE_PATH=/var/lib/sospy/data/emergencies.sqlite`.

## Prueba añadida

`tests/database_path.test.js` comprueba ruta por defecto, ruta absoluta, rechazo de ruta relativa, creación del directorio, persistencia después de cerrar y reabrir la clase `EmergencyDatabase`, permisos del archivo y conservación del respaldo previo a migraciones.

## Estado de validación

- Sintaxis Node de los cuatro archivos JS: PASS.
- Pruebas locales del helper de rutas: PASS.
- Prueba integral con `sqlite3`: preparada; requiere ejecutar `npm ci` y correrla en GitHub Actions después de importar el código.
- No se afirma que la persistencia integrada esté validada todavía.
- No se ha desplegado ni creado infraestructura.

## Bloqueo de integración

La rama `main` ya contiene el manifiesto y lockfile, pero todavía no contiene el backend completo. En particular, `dashboard/emergency-dashboard-master/database.js` y su dependencia `police_workflow.js` siguen dentro del ZIP fuente. El parche completo está preparado en `SOSPY_SQLITE_PERSISTENCE_PATCH.zip`; debe importarse preservando las rutas antes de que el workflow pueda ejecutar la prueba real contra `EmergencyDatabase`.

SHA-256 del paquete preparado: `fa019be619838a49fbcbf7662beb82c137634d7778c1a3fa3db894eea642adc3`.
