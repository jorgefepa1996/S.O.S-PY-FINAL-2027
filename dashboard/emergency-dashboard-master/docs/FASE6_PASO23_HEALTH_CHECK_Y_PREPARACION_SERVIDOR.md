# Fase 6 — Paso 23: verificación de salud y preparación del servidor

## Implementado en código
- `GET /health/live`: confirma que el proceso Node responde.
- `GET /health/ready`: verifica conexión SQLite (`SELECT 1`), Firebase Admin inicializado, secreto de sesión de al menos 32 caracteres, volumen privado de evidencias con permiso de escritura y disponibilidad de `fetch`.
- La respuesta solo informa estados booleanos; no expone claves, rutas físicas, credenciales ni contenido de base de datos.
- Si falta una dependencia esencial, readiness devuelve HTTP 503; si está preparado, devuelve HTTP 200.
- También informa si el asistente de texto y voz tienen variables de configuración, sin tratar la IA como dependencia obligatoria para que SOS y despacho funcionen.

## Operación
- Configurar `SOSPY_JWT_SECRET` con al menos 32 caracteres aleatorios.
- Configurar credenciales Firebase Admin en el entorno privado.
- Configurar `EVIDENCE_STORAGE_DIR` en volumen privado con espacio y cifrado de disco.
- Configurar `OPENAI_API_KEY`, `OPENAI_MODEL` y opcionalmente `OPENAI_TRANSCRIPTION_MODEL` si la institución aprueba IA.
- Monitorizar `/health/ready` desde el orquestador o balanceador.

## Límites
- Se probó la política de readiness de forma unitaria y la sintaxis de Node; no se hizo un despliegue real ni una comprobación con SQLite Node/Firebase de producción.
- El endpoint no reemplaza monitoreo de espacio de disco, backups, restauración, latencia, alertas ni pruebas de recuperación ante desastre.
