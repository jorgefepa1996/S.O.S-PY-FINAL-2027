# Fase 6 — Paso 10: mapa operativo de móviles policiales

## Implementado en código
- El servidor incluye móviles registrados y última posición conocida en la carga inicial del dashboard.
- Difunde `police_units_updated` cuando cambia una posición o estado, se registra un móvil o se asigna una unidad.
- El cliente escucha el evento y actualiza el estado del mapa sin recargar la página.
- El mapa muestra marcadores policiales diferenciados de las alertas ciudadanas, con código de móvil, dependencia, estado y hora de la última posición reportada.
- El encuadre inicial considera emergencias y móviles con coordenadas válidas.
- Las posiciones solo se difunden a sesiones del centro de monitoreo autenticadas con permiso `emergency.timeline.view`; los usuarios con rol visualizador no reciben coordenadas de móviles.

## Limitaciones
- No se ha compilado el frontend TypeScript/React porque no hay dependencias instaladas en este entorno.
- No se ha realizado prueba visual con Leaflet ni prueba de sockets en un servidor real.
- La posición del móvil es la última ubicación recibida; el mapa muestra su hora para que el operador pueda detectar datos antiguos.
- No se calcula ruta/ETA ni se hace seguimiento GPS si el dispositivo policial no transmite.

## Control de acceso
- La carga inicial y las actualizaciones en vivo solo incluyen posiciones policiales para roles con `emergency.timeline.view` (administrador, supervisor y operador en la matriz actual).
- El rol visualizador no recibe coordenadas de móviles. El endpoint de consulta de móviles también exige el permiso de cronología.
