# Fase 6 — Paso 8: aplicación policial y API móvil institucional

## Implementado en código
- Autenticación de la app policial mediante Firebase ID token verificado en servidor.
- Vinculación administrativa de UID Firebase con un solo móvil (`PATCH /api/police-units/:id/agent`); índice único impide vincular el mismo UID a más de un móvil.
- API policial separada: identidad/unidad, asignaciones activas, confirmación de recepción, estados y ubicación.
- El servidor determina el móvil por UID autenticado; no acepta `unitId` enviado por el cliente.
- El agente solo puede operar asignaciones pertenecientes a su móvil. Un móvil no disponible/ocupado no puede recibir otra asignación; se devuelve conflicto.
- Transiciones controladas: `assigned → en_route → on_scene`; no se permite saltar directamente a «en el lugar».
- GPS validado con `normalizeLocation`; se almacena como última ubicación del móvil y en historial separado de posiciones. El acceso al historial exige rol con permiso de cronología y queda auditado. En cada expediente activo se registra calidad/fuente/precisión, sin duplicar coordenadas en la cronología.
- Aplicación Flutter separada en `mobile/police_response_app`: login, lista de asignaciones, confirmar recepción, «en camino», «en el lugar», refresco periódico y GPS optativo en primer plano.
- Cola local cifrada mediante almacenamiento seguro del dispositivo para acciones críticas y última ubicación; reintento periódico. Las acciones de cronología llevan identificador idempotente para evitar eventos duplicados cuando el servidor ya aceptó una operación y se perdió la respuesta.

## Endpoints policiales
- `GET /api/police/mobile/me`
- `GET /api/police/mobile/assignments`
- `POST /api/police/mobile/assignments/:id/ack`
- `PATCH /api/police/mobile/assignments/:id/status`
- `POST /api/police/mobile/location`
- `GET /api/police-units/:id/locations` (consulta institucional con auditoría)
- Vinculación administrativa: `PATCH /api/police-units/:id/agent`

Todos los endpoints móviles exigen un Firebase ID token válido y UID previamente vinculado a un móvil.

## Configuración necesaria antes de usar
- Registrar package ID Android independiente en Firebase y añadir el `google-services.json` correspondiente; la app usa `Firebase.initializeApp()` con configuración nativa.
- Crear cuenta de cada agente bajo administración institucional y vincular su UID al móvil mediante el endpoint administrativo protegido `PATCH /api/police-units/:id/agent`; la interfaz gráfica para esta vinculación queda pendiente.
- Configurar URL HTTPS de servidor.
- Completar manifiesto Android con permisos de Internet y ubicación, instalar dependencias y ejecutar análisis/compilación.

## Límites conocidos
- No se incluye alta pública de agentes ni se permite que el agente elija su móvil.
- La app permite seguimiento GPS optativo cada 20 segundos mientras permanece en primer plano; también se puede enviar una ubicación manual. Al pasar a segundo plano se pausa el temporizador. Las acciones y la última ubicación pendiente se guardan en cola cifrada local y se reintentan cada 20 segundos. No se ha implementado seguimiento de fondo ni Socket.IO/push policial.
- La app es una base Flutter fuente independiente; aún necesita registro Android propio en Firebase y configuración nativa para generar APK.
- No se ejecutó `flutter pub get`, `flutter analyze`, build Android, prueba con Firebase real ni prueba HTTP/SQLite integrada en este entorno. El esquema SQLite y la lógica de estados/idempotencia sí se verificaron mediante pruebas aisladas.
- La seguridad depende de proteger el panel institucional, las cuentas Firebase y el vínculo administrativo UID↔móvil.
