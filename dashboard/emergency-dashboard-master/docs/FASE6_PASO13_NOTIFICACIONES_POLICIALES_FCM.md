# Fase 6 — Paso 13: notificaciones push policiales

## Implementado en código
- La app policial solicita permiso de notificaciones y obtiene el token FCM del dispositivo.
- Registra/actualiza el token en el servidor bajo el UID autenticado y el móvil que el servidor tiene vinculado.
- El backend almacena tokens sin exponerlos a operadores y los relaciona con el móvil y agente autenticado.
- Las rutas `/api/police/mobile/*` quedan fuera del middleware de sesión HMAC del dashboard y todas exigen expresamente `requirePoliceAgent`, que verifica el Firebase ID token y la vinculación UID↔móvil; el resto de la API conserva la autenticación del panel.
- Al confirmar un despacho, el servidor envía una notificación FCM genérica al dispositivo vinculado. El mensaje no contiene nombre, teléfono, dirección ni datos médicos del ciudadano.
- La notificación incluye identificadores de asignación/emergencia en el payload de datos; al abrirla, la app refresca las asignaciones desde el servidor.
- Los tokens FCM que Firebase marca como no registrados se eliminan de la base de datos.
- La app mantiene consulta periódica como respaldo si el push no llega.

## Configuración institucional necesaria
- Habilitar Firebase Cloud Messaging en el proyecto Firebase.
- Configurar credenciales de Firebase Admin en el servidor (ADC o `FIREBASE_SERVICE_ACCOUNT_JSON`) y credenciales APNs para iOS si se publica en iPhone.
- Configurar canales de notificación Android y revisar permisos/notificaciones en dispositivos reales.

## Límites
- El código está implementado, pero no se envió ningún push real en esta sesión: no hay Firebase Admin/FCM institucional configurado ni tokens reales.
- No se compiló la app Flutter ni se probó el flujo de notificación en Android/iOS.
- La notificación push es un aviso, no confirma que el agente la haya leído; la confirmación oficial sigue siendo la acción autenticada dentro de la app.
