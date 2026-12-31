# Fase 6 — Paso 21: entrada y salida de voz para S.O.S.PY AI

## Implementado en código
- El funcionario inicia la grabación manualmente desde el botón «Hablar»; el navegador solicita permiso de micrófono.
- Grabación acotada a 30 segundos y 20 MB. El audio permanece en memoria del navegador hasta que el operador pulsa «Transcribir audio».
- El audio se transmite por HTTPS al endpoint autenticado `/api/ai/transcribe` y se remite a OpenAI Audio Transcriptions usando `gpt-transcribe` por defecto o `OPENAI_TRANSCRIPTION_MODEL`.
- El backend no escribe el audio en disco ni lo guarda en la base de datos; registra hash SHA-256, tamaño, modelo, usuario y longitud de transcripción.
- La transcripción se coloca en el cuadro de texto; el funcionario debe revisarla, corregirla y pulsar «Consultar». No se envía automáticamente a S.O.S.PY AI.
- Se detectan consultas restringidas y se impide que el endpoint de asistencia las envíe al modelo conversacional.
- Las respuestas del asistente pueden leerse con la síntesis de voz local del navegador; no se envía la respuesta de texto a un servicio externo para leerla.
- No hay escucha continua, grabación oculta ni captura de micrófono sin acción del funcionario.

## Límites
- La transcripción requiere `OPENAI_API_KEY`; el modelo predeterminado es `gpt-transcribe`.
- El audio se envía a un proveedor externo para transcripción después de la acción explícita del funcionario. La institución debe aprobar contrato, privacidad, retención y uso de datos antes de producción.
- No se ha probado con clave real, micrófonos físicos ni navegadores/dispositivos institucionales.
- Esta es transcripción de audio grabado, no conversación en tiempo real; no se implementó escucha permanente ni voz bidireccional en streaming.
