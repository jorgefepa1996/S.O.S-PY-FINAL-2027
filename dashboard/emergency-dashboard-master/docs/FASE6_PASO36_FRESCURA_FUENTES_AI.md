# Fase 6 — Paso 36: frescura y antigüedad de fuentes de S.O.S.PY AI

## Implementado en código
- Cada fuente operacional recibe una clasificación calculada por el servidor: `fresh` (hasta 2 minutos), `recent` (hasta 5 minutos), `stale` (más de 5 minutos), `unknown` o `future`.
- Para móviles se utiliza la última actualización GPS; para emergencias, el último evento del expediente o, si no existe, la ubicación/activación disponible.
- El contexto enviado al proveedor incluye estado de frescura y antigüedad en segundos.
- Las instrucciones de IA obligan a no presentar ubicaciones antiguas como actuales y a pedir verificación humana cuando la fuente es antigua, desconocida o futura.
- El panel muestra la fecha observada y la etiqueta de frescura junto a cada fuente.
- No se añaden coordenadas ni datos personales al contexto de IA.

## Pruebas
- Prueba unitaria de clasificación fresh/recent/stale/unknown/future.
- Sintaxis Node y comprobación TypeScript estática del componente.

## Límites
- La clasificación temporal no valida por sí sola la exactitud del GPS; también se conserva `locationQuality`/accuracy como señal independiente.
- No se probó con proveedor OpenAI real ni con telemetría institucional de producción.
