# Fase 6 — Paso 31: carga de evidencias por streaming

## Implementado en código
- La app ciudadana ya incluye selección previa de modo `none`, `audio`, `video` o `audio_video`, captura local, recuperación de archivos interrumpidos, perfil de evidencias y solicitud de consentimiento antes de subir.
- El envío conserva el archivo original en el teléfono y permite reintentar una carga fallida.
- El backend reemplaza la recepción `express.raw` (que mantenía hasta 100 MB en RAM) por streaming hacia un archivo temporal privado.
- El backend calcula tamaño y SHA-256 mientras transmite a disco, limita a 100 MB, valida tipo/modo/fechas/consentimiento y elimina archivos parciales ante error.
- La escritura termina en `.uploading` y se renombra atómicamente antes de registrar la evidencia; el respaldo omite archivos temporales.
- La carga exige Firebase ID token, propiedad de la emergencia y consentimiento explícito; la clave idempotente evita duplicados.

## Pruebas
- Prueba unitaria del streaming, hash, tamaño y eliminación de archivos parciales.
- Sintaxis del backend y pruebas de política de evidencia.

## Límites importantes
- No se ha compilado ni probado la captura en teléfonos físicos.
- La captura se detiene cuando Android pone la app en segundo plano; por eso `until_stop` se cumple mientras la app permanece en primer plano, no como grabación continua en background.
- El envío máximo actual es 100 MB por archivo. Archivos mayores permanecen locales y requieren un mecanismo futuro de carga segmentada.
- La grabación y el almacenamiento local dependen de permisos, espacio y compatibilidad del dispositivo.
