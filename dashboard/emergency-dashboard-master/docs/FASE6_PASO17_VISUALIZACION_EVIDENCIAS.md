# Fase 6 — Paso 17: visualización de evidencias en perfiles y monitoreo

## App ciudadana
- El perfil del usuario muestra sus evidencias locales asociadas al UID autenticado.
- Muestra emergencia, tipo, tamaño y estado (local, enviada, interrumpida o con error).
- El ciudadano puede decidir el envío posteriormente o reintentar una carga fallida; cada decisión vuelve a pedir confirmación.
- El archivo local se conserva después de una carga exitosa.

## Centro de monitoreo
- El detalle del expediente muestra evidencias recibidas, modo, tamaño, fecha de recepción y huella SHA-256 abreviada.
- El funcionario autorizado puede descargar el archivo mediante endpoint privado autenticado.
- Cada descarga se registra en auditoría institucional.
- La UI no expone rutas internas ni URL públicas; no se sirve evidencia desde `express.static`.

## Límites
- La interfaz permite descargar, pero no reproducir audio/video directamente dentro del panel.
- La app móvil y el panel React no se pudieron compilar en esta sesión por ausencia de Flutter/Dart y dependencias Node completas.
- No se realizó carga/descarga real con Firebase y SQLite Node; las pruebas de esquema y políticas son aisladas.
