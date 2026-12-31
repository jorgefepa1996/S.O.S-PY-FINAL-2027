# Fase 6 — Paso 30: recomendación de móviles cercanos con ubicación confiable

## Implementado en código
- Nuevo endpoint autenticado `GET /api/emergencies/:id/recommended-units`, protegido por permiso `emergency.assign`.
- La recomendación se calcula en servidor, no depende exclusivamente del navegador.
- Solo considera móviles disponibles, con agente vinculado, coordenadas válidas, GPS de hasta 120 segundos y precisión reportada de hasta 100 metros.
- Recupera precisión y origen GPS de la última fila de `police_unit_location_history`.
- Ordena por distancia geodésica en línea recta (Haversine) y devuelve máximo diez opciones.
- Informa edad y precisión de la posición; excluye móviles ocupados, sin agente, con posición antigua, imprecisa o inválida.
- Registra en auditoría la consulta de recomendaciones.
- El panel usa la clasificación del servidor, pero mantiene selección manual si no hay posiciones confiables.
- No calcula ETA vial, no despacha automáticamente y exige confirmación del operador.

## Pruebas
- Prueba unitaria de ordenamiento, precisión, antigüedad, disponibilidad, agente y ubicación faltante.
- Prueba SQLite aislada del join a la última ubicación del móvil.

## Límites
- No se conecta a un proveedor de rutas viales; la distancia es aproximada en línea recta.
- No se ha probado con GPS de móviles reales ni con el backend Node/SQLite de producción.
