# Fase 6 — Paso 22: canal policial en tiempo real

## Implementado en código
- Nuevo namespace Socket.IO `/police` con autenticación Firebase ID token.
- El servidor resuelve el UID autenticado contra la asignación institucional de un móvil y lo incorpora únicamente a la sala de ese móvil.
- Eventos de servidor: nueva asignación, cambio de estado y cambio de disponibilidad del móvil.
- Los eventos contienen IDs y estado; la app vuelve a consultar la API autenticada para recuperar el detalle. No se envía el perfil ciudadano por Socket.IO.
- Al reasignar un móvil, se desconectan las sesiones de agentes anteriores y nuevas para forzar una autenticación/vinculación actualizada.
- Un móvil fuera de servicio pierde el canal en tiempo real; al volver a estar activo, la app puede reconectar.
- La app policial conecta con token Firebase, renueva el token periódicamente, muestra estado EN VIVO/RESPALDO y actualiza la lista al recibir eventos.
- Se mantienen FCM y polling de 20 segundos como mecanismos de respaldo si el socket no está disponible.

## Límites
- No se probó conexión real con Firebase, Socket.IO y dos dispositivos físicos en esta sesión.
- El canal notifica cambios y refresca datos; las acciones operativas siguen pasando por endpoints REST autenticados, con validación de transición y outbox.
- No se transmite audio/video ni datos personales por este canal.
