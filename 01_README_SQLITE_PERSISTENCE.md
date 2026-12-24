# Parche de persistencia SQLite — S.O.S-PY

Este paquete aplica la configuración de la base de datos SQLite sin cambiar el esquema, las migraciones ni la cola de transacciones existente.

## Archivos y destinos

- `dashboard/emergency-dashboard-master/database.js` — integra `SOSPY_DATABASE_PATH` en la clase `EmergencyDatabase`, prepara el directorio antes de abrir SQLite y restringe permisos del archivo.
- `dashboard/emergency-dashboard-master/database_path.js` — resuelve y valida rutas absolutas; crea el directorio de datos con permisos privados y rechaza archivos/directorios simbólicos.
- `dashboard/emergency-dashboard-master/police_workflow.js` — dependencia directa ya existente de `database.js`, incluida para que la unidad importada conserve su dependencia real.
- `dashboard/emergency-dashboard-master/tests/database_path.test.js` — prueba ruta por defecto, ruta absoluta, rechazo de rutas relativas, creación de directorio, persistencia tras cerrar/reabrir la clase y backup previo a migraciones.
- `dashboard/emergency-dashboard-master/server/ENVIRONMENT.example` — documenta la variable de entorno.
- `.github/workflows/backend-dependencies.yml` — valida `npm ci`, Firebase Admin 13.x, sintaxis y la prueba SQLite.

## Configuración

Configurar `SOSPY_DATABASE_PATH` con una ruta absoluta dentro del volumen persistente, por ejemplo:

`/var/lib/sospy/data/emergencies.sqlite`

No usar una ruta relativa ni guardar la base dentro del directorio del código. Configurar también `SOSPY_MIGRATION_BACKUP_DIR` en almacenamiento persistente. El directorio dedicado de SQLite queda con permisos `0700` y el archivo de base con `0600`.

Si la variable no se define, se conserva el comportamiento anterior (`emergencies.db` junto al código) para desarrollo/compatibilidad. Para cualquier despliegue, la variable debe definirse explícitamente en el entorno del servicio.

## Validación

- `node --check` de `database.js`, `database_path.js`, `police_workflow.js` y la prueba: PASS.
- Pruebas locales del helper de rutas: PASS.
- La prueba de persistencia integrada requiere `npm ci` (sqlite3) y debe ejecutarse en GitHub Actions; no se declara aprobada hasta que el archivo fuente esté importado y el workflow la ejecute.

## Aplicación

Extraer el contenido en la raíz del repositorio, preservando las rutas. Este paquete no incluye secretos, datos operativos ni archivos de base de datos. No realiza despliegue.
