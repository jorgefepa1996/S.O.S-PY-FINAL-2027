# Fase 6 — Paso 28: migraciones de inicio e integridad relacional

## Implementado en código
- SQLite activa `PRAGMA foreign_keys = ON` al abrir la conexión.
- Se introduce `schemaReady`, una barrera de inicio que espera las migraciones antes de permitir el arranque del servidor.
- Las migraciones idempotentes aseguran columna `owner_uid`, metadatos de calidad de ubicación, tabla de cronología, tablas de móviles/asignaciones y tabla de evidencias.
- La creación del administrador inicial ahora espera `schemaReady`, no solo la tabla de usuarios.
- Si una migración falla, `bootstrapReady` rechaza y el servidor no empieza a escuchar.
- Esto evita que el primer ciudadano, operador o policía descubra por primera vez una tabla faltante durante una emergencia.

## Pruebas
- Prueba SQLite integrada aislada: emergencia → asignación de móvil → cambio de estado → evidencia → cronología ordenada.
- Se verifican claves foráneas y unicidad del identificador idempotente de evidencia.
- Se verificó sintaxis de Node.

## Límites
- No se ejecutó el arranque completo con el módulo Node `sqlite3` en esta sesión; la prueba integrada usa SQLite Python y reproduce el flujo relacional.
- Antes de producción debe ejecutarse migración sobre una copia de la base histórica real, revisar duplicados y confirmar plan de rollback.
