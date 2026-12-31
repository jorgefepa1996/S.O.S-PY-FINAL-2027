# Fase 6 — Paso 16: carga de evidencias con consentimiento explícito

## Implementado en código
- Al detener una grabación, al cerrar la emergencia o al volver de una interrupción, la app pregunta si el ciudadano autoriza enviar el archivo al centro de monitoreo.
- Si responde que no, el archivo permanece local y queda marcado como `declined`; no se transmite.
- Si responde que sí, el archivo se transmite por HTTPS en flujo (stream), autenticado con Firebase ID token. El original local se conserva incluso después de subirlo.
- Si falla la red o el servidor, el archivo local no se elimina y la app permite preguntar/reintentar más adelante.
- El backend verifica el UID Firebase, comprueba que el expediente pertenezca a ese UID, valida consentimiento `yes`, modo, MIME, fechas y tamaño.
- El archivo se guarda fuera de directorios públicos, con nombre generado por el servidor, directorios privados y permisos restrictivos; nunca se acepta una ruta enviada por el cliente.
- Se calcula SHA-256 y se registra metadata, consentimiento, tamaño, MIME, modo, timestamps y vínculo con la emergencia.
- Se usa `clientEvidenceId` idempotente para que reintentar una carga ya aceptada no cree una segunda evidencia.
- La evidencia queda en una tabla privada, aparece en la cronología y puede descargarse solo por personal institucional con permiso `emergency.timeline.view`; cada descarga queda auditada.
- Se agregaron límites: 100 MB por archivo, máximo 10 evidencias y 500 MB por expediente.

## Endpoints
- `POST /api/mobile/emergencies/:id/evidence` — Firebase ID token del ciudadano + consentimiento explícito.
- `GET /api/emergencies/:id/evidence` — sesión del centro de monitoreo y permiso `emergency.timeline.view`.
- `GET /api/emergencies/:id/evidence/:evidenceId/download` — descarga autenticada y auditada.

## Configuración de producción
- Configurar `EVIDENCE_STORAGE_DIR` en un volumen privado con cifrado de disco, espacio y copias de seguridad institucionales.
- Publicar el servicio detrás de HTTPS/TLS; la app rechaza carga HTTP salvo localhost/emulador de desarrollo.
- Establecer política de retención, acceso, exportación y eliminación conforme a la normativa aplicable.

## Límites
- No se ejecutó una carga real con Firebase, servidor Node/SQLite y dispositivo Android; en esta sesión no están instalados Flutter/Dart ni el módulo Node `sqlite3`.
- Las pruebas de esquema e idempotencia se realizaron con SQLite aislado; no sustituyen una prueba integrada.
- Los archivos no se cifran individualmente por la aplicación: quedan en almacenamiento privado con permisos restrictivos. Producción debe usar volumen cifrado y controles operativos.
- La interfaz del centro para listar y reproducir/descargar evidencias y la vista de evidencias locales dentro del perfil ciudadano se completarán en el siguiente paso.
