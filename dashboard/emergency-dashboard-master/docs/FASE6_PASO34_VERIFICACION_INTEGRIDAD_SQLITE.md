# Fase 6 — Paso 34: verificación de integridad SQLite

## Implementado en código
- Después de las migraciones de inicio, el servidor ejecuta `PRAGMA quick_check`.
- Si SQLite informa corrupción/inconsistencia, `schemaReady` falla y el servidor no comienza a aceptar operaciones.
- También ejecuta `PRAGMA foreign_key_check` y registra el número de relaciones históricas huérfanas sin exponer datos personales.
- El health check publica `databaseIntegrity` y `foreignKeyViolations`; si hay violaciones históricas, el estado es `ready_with_warnings` en vez de ocultar el problema.

## Pruebas
- SQLite aislada: `quick_check` normal, `foreign_key_check` limpio y detección de una relación huérfana preexistente.
- Sintaxis de Node y suite local.

## Límites
- No se ejecutó `quick_check` sobre la base histórica real del usuario.
- Las violaciones históricas requieren revisión y reparación controlada; no se borran registros automáticamente.
