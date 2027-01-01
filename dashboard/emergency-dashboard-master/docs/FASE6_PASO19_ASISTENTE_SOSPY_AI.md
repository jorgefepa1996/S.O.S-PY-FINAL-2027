# Fase 6 — Paso 19: primera integración de S.O.S.PY AI

## Implementado en código
- Nuevo módulo de asistencia de texto en el centro de monitoreo, visible para administrador, supervisor y operador; el rol visualizador no tiene acceso.
- API `POST /api/ai/assist` protegida por sesión institucional y permiso `ai.assist.use`.
- El backend prepara contexto mínimo desde emergencias activas y móviles registrados: IDs, estados, tipo, tiempos, calidad de ubicación, departamento y estado del móvil. No envía perfiles, documentos, teléfonos, contactos, datos médicos, coordenadas ni UID de agentes.
- Si se consulta un expediente por ID, incorpora su cronología saneada, sin identificadores internos de ciudadanos o funcionarios.
- La integración usa OpenAI Responses API, `store:false`, salida estructurada y modelo configurado por `OPENAI_MODEL`; la clave permanece solo en el servidor.
- Las respuestas incluyen estado (`grounded`, `insufficient_data`, `not_connected`), IDs de fuentes verificables, sugerencias y revisión humana obligatoria.
- El servidor valida los IDs de fuente contra el contexto realmente entregado; una respuesta sin fuente no puede presentarse como fundamentada.
- Las consultas se limitan a 20 por usuario/hora y se auditan con hash de pregunta, usuario, estado, fuentes y modelo, sin guardar el texto de la consulta.
- Se bloquean consultas para identificar/buscar personas, consultar órdenes de captura, antecedentes, matrículas, cédulas, datos de contacto, reconocimiento facial o escucha de celulares: no hay conectores institucionales autorizados para esos fines.
- La IA no ejecuta despachos, cambios de estado, cierres ni detenciones.

## Configuración necesaria
- Modelo recomendado para asistencia operacional y desarrollo: `gpt-6.3-astra` mediante OpenAI Responses API.
- Configurar `OPENAI_MODEL=gpt-6.3-astra` y `OPENAI_API_KEY` únicamente en el entorno privado del servidor; nunca en React, Flutter, APK ni repositorio.
- `OPENAI_MODEL` continúa siendo obligatorio y explícito: no se agrega un fallback silencioso que pueda activar consumo de API sin decisión del operador.
- La API no llama al proveedor si falta cualquiera de esas variables.
- Antes de habilitar datos operacionales reales, verificar acceso del proyecto API al modelo, presupuesto/límites de consumo y aprobación institucional del proveedor y tratamiento de datos.
- La institución debe aprobar proveedor, tratamiento de datos, retención, contrato y controles de seguridad antes de usar datos operacionales reales.

## Límites
- No se ha configurado una clave ni ejecutado una consulta real al proveedor en esta sesión. La entrada por voz aún no está implementada.
- No hay conectores a bases policiales externas, órdenes de captura, registros de personas/vehículos, cámaras ni sistemas KOICA.
- La consulta de contexto se limita a los registros operacionales de S.O.S.PY y no sustituye revisión humana.
- No se ha compilado el frontend React por falta de dependencias completas; el servidor pasa verificación de sintaxis y las políticas de seguridad tienen pruebas unitarias.

La integración usa la Responses API actual y salida estructurada mediante `text.format`; la guía oficial de migración indica que Assistants API fue retirada el 26 de agosto de 2026 y recomienda Responses para integraciones nuevas.
