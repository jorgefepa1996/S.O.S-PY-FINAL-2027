# Fase 6 — Paso 18: ubicación del incidente en la app policial

## Implementado en código
- La API de asignaciones policiales devuelve al agente autenticado únicamente los datos operativos mínimos de la emergencia: coordenadas, precisión, calidad, hora de captura y referencia geográfica.
- No entrega al móvil policial el perfil completo, documento, teléfono, contactos ni datos médicos del ciudadano.
- La app muestra dirección de referencia, coordenadas GPS, precisión, calidad y fecha de la posición.
- El agente puede abrir una aplicación de mapas mediante una acción explícita; se intenta primero el esquema `geo:` y luego un enlace de Google Maps.
- Si no hay coordenadas, la app informa que debe esperar la actualización GPS del ciudadano.
- La consulta queda limitada al móvil vinculado al UID autenticado por Firebase.

## Límites
- La navegación externa es una ayuda; no se calcula ruta vial, tráfico ni ETA dentro de S.O.S.PY.
- La ubicación puede ser aproximada, antigua o no estar disponible; la app muestra precisión/calidad y no debe interpretarse como identificación de una persona.
- No se probó con Firebase, dispositivo Android ni base SQLite Node real en esta sesión.
