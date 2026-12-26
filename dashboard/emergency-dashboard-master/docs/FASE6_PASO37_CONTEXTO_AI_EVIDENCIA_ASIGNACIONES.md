# Fase 6 — Paso 37: contexto AI de asignaciones y metadatos de evidencia

## Implementado en código
- Cuando el operador consulta un expediente concreto por su ID, S.O.S.PY AI incorpora asignaciones policiales vinculadas y metadatos de evidencias cargadas.
- Las asignaciones incluyen móvil, dependencia, estado y tiempos de asignación/liberación.
- Las evidencias incluyen solo identificador interno, modo, MIME, tamaño, fecha de carga y estado.
- Se excluyen rutas privadas, hashes SHA-256, UID, datos del ciudadano y contenido de audio/video.
- Cada asignación y evidencia tiene su propio `sourceId`, fecha observada y clasificación de frescura.
- Las instrucciones impiden que la IA describa el contenido del archivo o afirme que una evidencia prueba un hecho; solo puede informar metadatos.

## Pruebas
- Prueba unitaria que confirma que los sanitizadores eliminan `storage_path`, SHA-256, UID y otros campos sensibles.
- Sintaxis Node y suite local.

## Límites
- La IA no reproduce ni analiza audio/video; solo conoce metadatos del expediente.
- No se probó con proveedor OpenAI real ni con datos institucionales reales.
