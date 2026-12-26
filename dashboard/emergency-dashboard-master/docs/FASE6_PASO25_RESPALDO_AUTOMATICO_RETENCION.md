# Fase 6 — Paso 25: respaldo automático y retención

## Implementado en código
- El servidor revisa el estado de respaldos un minuto después de iniciar y luego cada hora.
- Si no existe un respaldo o el último supera el intervalo configurado, crea automáticamente una copia SQLite consistente.
- Variables configurables: `SOSPY_BACKUP_INTERVAL_HOURS` (24 por defecto; 0 desactiva el scheduler; máximo 168) y `SOSPY_BACKUP_RETENTION_DAYS` (30 por defecto; rango 1–365).
- La retención elimina respaldos antiguos fuera del período, conserva siempre el más reciente y registra cada eliminación en auditoría.
- Se evita la ejecución simultánea de respaldos manuales y automáticos.
- La pantalla administrativa muestra si el scheduler está habilitado, el intervalo y la retención.
- El directorio de backups se comprueba como directorio real, se restringe a permisos 0700 y los archivos se guardan 0600.

## Límites
- El scheduler funciona dentro del proceso Node: si el servidor permanece apagado, no ejecuta respaldos mientras está detenido. En producción se recomienda además un cron/orquestador externo y monitoreo de fallos.
- El backup automático sigue cubriendo solo SQLite; el volumen de evidencias necesita un sistema separado de backup, cifrado y restauración.
- No se implementa restauración automática ni se ha probado la restauración de una base real de producción.
