# Fase 6 — Paso 32: matriz de autenticación de rutas

## Revisado
- Rutas del dashboard y administración: autenticación HMAC de sesión y permiso RBAC.
- Rutas policiales móviles: `requirePoliceAgent` y Firebase ID token.
- Carga de evidencia ciudadana: `requireCitizenAuth`, propiedad de emergencia y consentimiento explícito.
- Vista previa privada: ticket HMAC firmado y temporal, validación de expediente/evidencia y auditoría.
- Backups: autenticación dashboard y permiso `system.backup`.
- IA de texto/transcripción: autenticación dashboard y permiso `ai.assist.use`.
- Recomendación de móviles: autenticación dashboard y permiso `emergency.assign`.

## Implementado
- Prueba estática de matriz que falla si se quita accidentalmente el middleware propio de una ruta móvil o de respaldo, o el ticket firmado de vista previa.
- Se mantiene `requiresDashboardAuth` como protección global de las rutas restantes `/api`.

## Límites
- Es una revisión estática/unitaria; no sustituye pruebas HTTP reales, fuzzing, DAST ni pentest.
- Cualquier ruta nueva bajo los prefijos exentos (`/mobile/emergencies/`, `/police/mobile/`, `/evidence/preview/`) debe incorporar su propia autenticación, y la matriz debe actualizarse.
