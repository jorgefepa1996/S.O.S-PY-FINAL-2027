# Fase 6 — Paso 24: respaldos consistentes de la base institucional

## Implementado en código
- Pantalla administrativa de respaldos, visible solo al rol con permiso `system.backup` (administrador por defecto).
- `POST /api/system/backups` crea una copia SQLite consistente con `VACUUM INTO`, sin copiar el archivo activo mientras está en uso.
- `GET /api/system/backups` lista nombre, fecha y tamaño de copias válidas.
- `GET /api/system/backups/:filename/download` permite descargar una copia con sesión y permiso de administrador.
- Directorio configurable `SOSPY_BACKUP_DIR`; por defecto `private_backups`, fuera de carpetas públicas.
- Directorio privado 0700 y archivos 0600.
- Se valida nombre de archivo, se rechazan symlinks, se registra creación y descarga en auditoría y se limita la creación manual a una cada 15 minutos por administrador.
- Se evita crear dos respaldos simultáneos desde el mismo proceso.

## Límites importantes
- El respaldo cubre la base SQLite, no el volumen de evidencias audio/video. Ese volumen necesita backup separado, cifrado, retención y restauración probada.
- No se ofrece restauración desde la interfaz web para evitar sobrescribir la base activa accidentalmente. La restauración debe hacerse mediante procedimiento controlado, con mantenimiento y verificación de integridad.
- No hay programación automática de backups ni política de retención automática todavía.
- Se probó `VACUUM INTO` con SQLite aislado; no se ejecutó el método Node con el módulo `sqlite3` de producción en esta sesión.
