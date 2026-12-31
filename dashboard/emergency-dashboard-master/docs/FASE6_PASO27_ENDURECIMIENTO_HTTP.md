# Fase 6 — Paso 27: endurecimiento HTTP y límites de solicitudes

## Implementado en código
- Cabeceras de seguridad: `nosniff`, `DENY` para framing, política de referencia restrictiva, políticas de cámara/micrófono/geolocalización, aislamiento de origen y HSTS cuando la conexión es HTTPS.
- En producción, las rutas de operación rechazan HTTP y requieren HTTPS; las rutas de health quedan disponibles para el control interno del balanceador.
- `SOSPY_TRUST_PROXY_HOPS` controla cuántos proxies confiables se reconocen. No se confía automáticamente en cabeceras `X-Forwarded-*` si no se configura.
- CORS conserva una lista explícita `SOSPY_ALLOWED_ORIGINS`; no se habilita `*`. Las apps nativas sin Origin siguen pudiendo autenticarse con Firebase.
- Las respuestas API llevan `Cache-Control: no-store`.
- Rate limit general de 120 solicitudes por minuto y por IP, con `Retry-After` y limpieza de entradas vencidas. Se mantienen límites más estrictos en login, IA y respaldos.
- La política permite micrófono únicamente desde el mismo origen para la función de voz de S.O.S.PY AI; bloquea cámara en el panel.

## Configuración de producción
- Publicar detrás de TLS y establecer `SOSPY_TRUST_PROXY_HOPS` según el número real de proxies confiables (por ejemplo, 1 si hay un único reverse proxy).
- Configurar `SOSPY_ALLOWED_ORIGINS` con los dominios institucionales exactos.
- No exponer el puerto Node directamente a Internet si el diseño de despliegue requiere reverse proxy/firewall.

## Límites
- El rate limit es en memoria y por proceso; no sustituye un limitador distribuido en despliegues con varias réplicas.
- No se ha ejecutado un escaneo DAST ni prueba de penetración externa.
- La compatibilidad final de cabeceras y HTTPS debe probarse en el reverse proxy institucional y en los dispositivos móviles.
