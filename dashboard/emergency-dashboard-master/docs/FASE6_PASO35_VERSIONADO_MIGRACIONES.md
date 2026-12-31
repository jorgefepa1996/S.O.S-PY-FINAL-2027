# Fase 6 — Paso 35: versionado de migraciones SQLite

## Implementado en código
- Nueva tabla `schema_migrations` con versión y fecha de aplicación.
- Las migraciones se ejecutan en orden y se marcan como aplicadas solo después de terminar correctamente.
- Versiones actuales: columnas base/propiedad/ubicación, cronología, móviles/asignaciones y evidencias.
- Las migraciones siguen siendo idempotentes; si una falla a mitad, no se registra su versión y el siguiente inicio puede reintentarla.
- `schemaReady` espera todas las migraciones versionadas y la verificación de integridad.

## Pruebas
- Prueba SQLite aislada de tabla de versiones, registro de migración y no registro de una migración fallida.
- Sintaxis Node y suite integral.

## Límites
- Las versiones actuales se ejecutan por primera vez en una base histórica durante su próximo inicio real; no se ha aplicado a la base de producción del usuario.
- Cada cambio futuro de esquema debe agregar una nueva versión, no editar una migración ya aplicada.
