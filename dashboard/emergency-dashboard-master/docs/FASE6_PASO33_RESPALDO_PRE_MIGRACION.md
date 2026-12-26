# Fase 6 — Paso 33: respaldo automático antes de migrar una base existente

## Implementado en código
- Antes de ejecutar migraciones de esquema, el backend detecta si ya existe una base SQLite con contenido.
- Si existe, genera una copia consistente mediante `VACUUM INTO` en `SOSPY_MIGRATION_BACKUP_DIR` (por defecto `private_migration_backups`).
- Directorio con permisos 0700 y archivo con permisos 0600.
- Conserva las diez copias previas más recientes.
- Si no se puede crear la copia previa, la inicialización/migración se detiene y el servidor no comienza a escuchar.
- Las bases nuevas no generan una copia vacía previa.

## Pruebas
- SQLite aislada confirma que la copia conserva todos los registros anteriores y no incluye cambios aplicados después de crearla.
- Sintaxis de Node.

## Límites
- No se ejecutó esta ruta con el módulo Node `sqlite3` sobre la base histórica real.
- El directorio de copias previas debe estar en un volumen privado y con espacio suficiente.
- El backup previo protege la base SQLite, no el volumen de evidencias; esos snapshots son independientes.
