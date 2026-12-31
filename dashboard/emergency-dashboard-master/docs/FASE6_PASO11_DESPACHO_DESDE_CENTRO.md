# Fase 6 — Paso 11: despacho policial desde el expediente

## Implementado en código
- El detalle de una emergencia muestra las unidades asignadas y su estado operativo.
- El operador autorizado puede consultar móviles disponibles y confirmar el despacho desde el expediente.
- La lista incluye únicamente móviles disponibles con agente institucional vinculado y prioriza por distancia aproximada en línea recta cuando el móvil tiene posición reciente (máximo 2 minutos); ubicaciones antiguas se identifican y no se usan para ordenar por cercanía.
- La distancia se presenta explícitamente como aproximación recta, no como ruta vial ni ETA.
- El servidor mantiene la decisión final: valida permiso `emergency.assign`, existencia de emergencia, disponibilidad del móvil, que exista un agente institucional vinculado y que una unidad no tenga otra asignación activa.
- Al confirmar el despacho, el centro refresca unidades, asignaciones y cronología; el mapa recibe el cambio por Socket.IO.
- La cronología identifica eventos del ciudadano, funcionario institucional y agente policial, e incluye código de móvil y estado de asignación cuando corresponde.

## Seguridad
- La interfaz solo muestra controles de despacho a administrador, supervisor y operador.
- La API vuelve a verificar permisos en el servidor; ocultar el botón no sustituye autorización.
- La consulta de móviles y ubicaciones exige `emergency.timeline.view`.
- El rol visualizador no recibe posiciones de móviles.

## Límites
- No se calcula ruta por calles, tráfico, ETA ni cobertura de radio.
- La recomendación por cercanía es una distancia geodésica aproximada; no asigna automáticamente. El operador confirma.
- La interfaz React/TypeScript no pudo compilarse en esta sesión porque faltan las dependencias `node_modules`; no se probó con backend/SQLite real ni con operadores institucionales.
