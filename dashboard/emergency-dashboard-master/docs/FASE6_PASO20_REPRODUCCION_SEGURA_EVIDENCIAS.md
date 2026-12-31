# Fase 6 — Paso 20: reproducción privada de evidencias

## Implementado en código
- El detalle del expediente ofrece reproducción de audio y video además de descarga.
- El funcionario debe tener sesión institucional y permiso `emergency.timeline.view` para solicitar un ticket temporal.
- El ticket se firma con HMAC usando `SOSPY_JWT_SECRET`, contiene solo IDs internos y vence en cinco minutos.
- El reproductor usa el ticket firmado; no recibe la ruta física ni el token de sesión del funcionario.
- El endpoint de reproducción valida firma y vencimiento, verifica el registro, restringe la ruta al volumen privado y admite solicitudes HTTP Range para búsqueda dentro del video.
- La respuesta es `inline`, `private, no-store`, `nosniff` y no se publica en `express.static`.
- Cada emisión de ticket y acceso al archivo queda en auditoría.

## Pruebas
- Prueba unitaria de firma, vencimiento, alteración y secreto débil del ticket temporal.
- Sintaxis de servidor verificada.

## Límites
- No se probó reproducción real en navegador con archivos reales ni la integración de extremo a extremo con SQLite Node.
- El ticket es un recurso portador de corta duración; debe usarse siempre HTTPS y proteger los registros del servidor.
