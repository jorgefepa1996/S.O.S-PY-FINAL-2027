# Fase 6 — Paso 9: sincronización resiliente de la app policial

## Implementado en código
- Cola persistente cifrada con `flutter_secure_storage` para acciones policiales y ubicación pendiente.
- Acciones de confirmación y cambio de estado se guardan primero en el dispositivo y luego se intentan enviar.
- Cola FIFO: conserva el orden de confirmación y estados; al recuperar conexión reintenta cada 20 segundos mientras la app está activa y también al abrir la app.
- Ubicaciones GPS pendientes se agrupan: conserva la última posición y reemplaza una anterior todavía no enviada, evitando acumular posiciones viejas.
- `clientEventId` identifica cada acción crítica; el servidor usa `INSERT OR IGNORE` en eventos de cronología para evitar duplicar el evento si el servidor guardó la acción pero la respuesta se perdió.
- Errores de red/servidor y autenticación conservan la cola. Rechazos funcionales 400/404/409 se descartan y se informa al operador para que revise el estado.
- El historial GPS del móvil conserva como máximo las últimas 10.000 posiciones por unidad.

## Límites
- La cola se sincroniza cuando la app está abierta; no hay un servicio Android de trabajo en segundo plano para garantizar sincronización con la app cerrada.
- Las ubicaciones pueden repetirse en el historial si el servidor las guardó y se perdió la respuesta HTTP; se trata de telemetría y no altera el estado de la emergencia.
- El almacenamiento cifrado depende de la correcta configuración del plugin y del dispositivo.
- No se ejecutó Flutter/Dart, compilación APK ni prueba HTTP contra Firebase/SQLite reales en este entorno.
