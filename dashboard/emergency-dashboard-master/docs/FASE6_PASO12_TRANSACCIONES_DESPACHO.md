# Fase 6 — Paso 12: integridad transaccional del despacho

## Implementado en código
- El despacho usa una transacción SQLite `BEGIN IMMEDIATE`.
- En una sola transacción se comprueba que el móvil exista, esté disponible, tenga agente institucional vinculado y no tenga otra asignación activa.
- La reserva del móvil, creación de la asignación y evento de cronología se confirman juntos o se revierten juntos.
- El cambio de estado desde la app policial también se ejecuta transaccionalmente: asignación, estado del móvil y evento cronológico quedan consistentes.
- Los identificadores idempotentes de la app evitan duplicar eventos cuando se reintenta una transición ya persistida.
- Se configuró `busyTimeout` de SQLite a 5 segundos para reducir fallos inmediatos por contención.

## Pruebas
- Prueba aislada de esquema, UID único, historial GPS y eventos: PASS.
- Prueba aislada de transacción, reserva única y rollback ante fallo: PASS.
- Sintaxis Node y pruebas de autorización, ubicación, autenticación y secuencia de estados: PASS.

## Límites
- Las pruebas SQLite se ejecutaron con SQLite aislado mediante Python; el módulo `sqlite3` de Node no está instalado en esta sesión, por lo que falta validar las transacciones a través de la implementación Node real.
- No se ha ejecutado prueba concurrente de carga ni prueba HTTP integrada con Firebase real.
- La administración manual de estados desde el endpoint institucional existente sigue siendo una ruta administrativa separada; la app policial usa la transición transaccional nueva.
