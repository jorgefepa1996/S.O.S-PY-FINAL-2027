# Fase 6 — Paso 14: seguimiento de patrullaje en segundo plano (Android)

## Implementado en código
- Servicio Android de primer plano para reportar GPS del móvil cada 20 segundos.
- Inicio y detención explícitos desde la app policial; no arranca automáticamente ni al instalar.
- Requiere que el agente conceda ubicación «Permitir siempre» y mantenga GPS habilitado.
- Notificación persistente del sistema informa que el móvil comparte ubicación durante el patrullaje y muestra la hora del último envío confirmado.
- Cada posición se envía al endpoint policial autenticado con Firebase ID token; el servidor valida UID y móvil vinculado.
- Si hay error de red, el servicio vuelve a intentar en el siguiente ciclo; la cola cifrada de la app conserva las acciones críticas y la última posición pendiente cuando se usa desde la interfaz.
- Al cerrar sesión, la app detiene el servicio.

## Límites y protección
- Solo Android en esta versión; iOS necesita una implementación nativa/Background Modes específica y validación de políticas de Apple.
- No se ejecutó build Android ni prueba en dispositivo, porque Flutter/Dart no están instalados en este entorno.
- Se requiere copiar los fragmentos de manifiesto y el icono incluidos en la carpeta de la app policial, registrar el package ID propio en Firebase y validar permisos en Android 13/14+.
- No se inicia rastreo sin acción explícita del agente; el servicio mantiene una notificación visible.
- La ubicación del patrullero es telemetría institucional; el acceso al historial queda limitado por `emergency.timeline.view` y auditado.
