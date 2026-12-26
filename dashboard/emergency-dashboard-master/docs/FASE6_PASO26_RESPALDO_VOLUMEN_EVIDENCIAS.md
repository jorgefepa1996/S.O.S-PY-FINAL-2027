# Fase 6 — Paso 26: respaldo del volumen privado de evidencias

## Implementado en código
- Segundo sistema de respaldo para los archivos de audio/video, separado de las copias SQLite.
- `POST /api/system/backups/evidence` crea un snapshot completo del volumen `EVIDENCE_STORAGE_DIR` en `SOSPY_EVIDENCE_BACKUP_DIR`.
- `GET /api/system/backups/evidence` lista snapshots y metadatos; `GET /api/system/backups/evidence/:snapshotId/manifest` permite al administrador consultar el manifiesto.
- El manifiesto contiene rutas relativas internas, cantidad, tamaño y SHA-256 de cada archivo; no contiene nombre, cédula, teléfono ni UID del ciudadano.
- Se copian archivos regulares y directorios; se rechazan symlinks y tipos especiales; los archivos temporales `.uploading` se omiten.
- Se comprueba que origen y destino sean volúmenes separados. Directorios con permiso 0700 y archivos/manifiestos con 0600.
- Se aplica la misma programación/retención configurada para backups (`SOSPY_BACKUP_INTERVAL_HOURS`, `SOSPY_BACKUP_RETENTION_DAYS`), se preserva el snapshot más reciente y se auditan creación y eliminación.
- El panel administrativo permite crear snapshots y consultar su manifiesto SHA-256.
- La carga original de evidencia ahora escribe primero en un archivo temporal y lo renombra al terminar, evitando que el backup capture un archivo incompleto.

## Configuración
- `SOSPY_EVIDENCE_BACKUP_DIR` debe apuntar a un volumen distinto del almacenamiento original y con capacidad suficiente.
- Mantener cifrado de disco, control de acceso al volumen, copias externas y monitoreo de espacio.

## Límites
- Los snapshots de evidencias son copias completas, no incrementales; pueden consumir mucho almacenamiento.
- El sistema no restaura snapshots desde la interfaz. La restauración debe hacerse con el servidor en mantenimiento y verificando el manifiesto y la relación con el respaldo SQLite correspondiente.
- Los respaldos de base de datos y evidencias se generan secuencialmente, pero no son una transacción distribuida; una restauración debe verificar consistencia.
- No se ha probado con un volumen de evidencias real de producción ni con múltiples gigabytes de archivos.
