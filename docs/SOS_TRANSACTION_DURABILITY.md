# Durabilidad del SOS y aislamiento de transacciones
Base: PR #5 (05c41681665ca5ec646ffe991e1a7701b05550b2).

Una prueba aislada reprodujo un riesgo de pérdida: createEmergency devolvía
una inserción correcta durante una transacción de otro flujo; al revertirse
esa transacción, la alerta confirmada no existía. La transacción SQLite es de
la conexión, no del handler HTTP o Socket.IO.

## Corrección
- Una cola por conexión ordena las sentencias que no pertenecen a una transacción;
  el contexto asíncrono conserva la propiedad de toda transacción hasta finalizar.
- createEmergency guarda la alerta y su evento inicial en una transacción
  indivisible. No confirma antes de COMMIT. Si falla el evento, revierte ambos.
- Un fallo de rollback del SOS impide nuevas operaciones; cierre ordenado drena
  la cola, conserva el error y permite reintentar un cierre recuperable.
- No cambia dependencias, rutas API, autenticación, sensores ni despliegue.

## Evidencia local
- Reproducción previa con IDs sintéticos: inserción reportada=1; persistida tras
  rollback ajeno=false.
- Nueva prueba en SQLite original 5.1.7 y adaptador libsql de laboratorio:
  espera de lectura/escritura ajenas, ACK durable, error del evento inicial,
  idempotencia, 120 SOS sintéticos (concurrencia de lote 20), snapshot íntegro
  y cierre/reapertura. Los tiempos de prueba son orientativos del entorno, no
  garantía de latencia productiva.
- CI amplía la suite existente y ejecuta la regresión de concurrencia; queda
  pendiente hasta el resultado de Actions.

El cambio tiene impacto en persistencia central y requiere revisión antes de
integración. No sustituye pruebas de carga prolongada, fallos de disco,
desconexión eléctrica, dispositivos reales ni una aceptación institucional.
