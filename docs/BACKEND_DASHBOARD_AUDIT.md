# Auditoría de backend y dashboard — ZIP integrado

**Fecha:** 2026-12-23  
**Fuente:** `SOSPY_INTEGRADO_CONTINUIDAD_2026-12-21_V4_REAUDITADO.zip`  
**Directorio fuente:** `SOS.PY_FINAL_INTEGRADO/dashboard/emergency-dashboard-master/`  
**Resultado:** inventario y auditoría estática completados. No se importó ni modificó código de aplicación.

## 1. Inventario físico

El subárbol contiene **198 archivos y 9.829.993 bytes**. No existe un subdirectorio `backend/` separado: backend Node y dashboard React conviven en una única aplicación `emergency-dashboard-master`.

| Área | Contenido encontrado |
|---|---|
| Servidor | `server.js` (Express + HTTP + Socket.IO), `database.js` (SQLite), inicialización, middlewares, rutas y health checks |
| Autenticación/autorización | `authz.js`, `mobile_auth.js`, `api_route_auth.js`, matriz RBAC y verificación Firebase ID token |
| Políticas y servicios | calidad de ubicación, límites, mensajes móviles, evidencias, tokens de vista previa, backups, IA, frescura de fuentes y recomendaciones policiales |
| Dashboard React | `src/App.tsx`, `src/index.tsx`, contextos de usuario/notificaciones/tema, servicios WebSocket/Analytics/Notification y componentes operativos |
| Componentes UI | mapa, alertas en vivo, acciones, historial, detalle de emergencia, usuarios, notificaciones, auditoría, backups, analítica, login, estado de conexión y asistente S.O.S.PY AI |
| Assets web | `public/`: HTML, manifest, iconos y logotipos |
| Pruebas | 17 pruebas Node de políticas/servicios, 11 pruebas Python SQLite, 1 prueba Playwright/TypeScript y múltiples scripts manuales en raíz |
| Documentación | 34 documentos Markdown en `docs/`, además de README, instrucciones de comunicación y guías de despliegue |
| Configuración | `package.json`, `package-lock.json`, TypeScript, Tailwind, PostCSS, Playwright, `.gitignore`, ejemplo de entorno y manifiesto Render heredado |

### Árbol funcional

```text
emergency-dashboard-master/
├── server.js
├── database.js
├── package.json / package-lock.json
├── authz.js / mobile_auth.js / api_route_auth.js
├── políticas y módulos JS de soporte
├── server/ENVIRONMENT.example
├── src/
│   ├── App.tsx, index.tsx, estilos y tipos
│   ├── components/
│   ├── contexts/
│   ├── services/
│   └── utils/
├── public/
├── tests/
├── docs/
└── scripts de diagnóstico, simulación y pruebas manuales
```

No se encontró `Dockerfile`, `docker-compose`, `firebase.json`, una carpeta de migraciones independiente ni un segundo `package.json`.

## 2. Funcionalidad ya presente en el código (no equivale a integración probada)

- API REST para autenticación de operadores, usuarios/roles, auditoría, emergencias, unidades policiales, asignaciones, ubicaciones, eventos, estadísticas, analítica, notificaciones, evidencias, backups y asistencia IA.
- Socket.IO con namespaces separados `/dashboard`, `/mobile` y `/police`.
- El dashboard React consume el namespace `/dashboard`; en producción construye la conexión en el mismo origen HTTPS y el servidor Express sirve `build/`.
- La identidad ciudadana y policial se valida mediante Firebase Admin y Firebase ID tokens; el dashboard usa sesión HMAC y permisos RBAC.
- SQLite implementa tablas, migraciones versionadas, integridad referencial, cronología, móviles/asignaciones, evidencias y cola de serialización para límites de evidencias.
- Hay políticas para límites de solicitudes, CORS explícito, HTTPS en producción, cabeceras HTTP, evidencias privadas, backups y health checks.
- Hay módulos de recomendación de móviles, notificaciones FCM y asistente IA supervisado; su disponibilidad depende de credenciales/configuración y validación funcional real.

## 3. Hallazgos que impiden importar y declarar listo sin correcciones

### Bloqueantes de dependencias y validación
1. **Desfase confirmado de lockfile:** `package.json` declara `firebase-admin: ^13.0.2`, pero la raíz de `package-lock.json` declara `^11.11.1` y resuelve `11.11.1`. Debe regenerarse/actualizarse el lockfile desde el manifiesto acordado y validarse con `npm ci`; no se debe importar una pareja manifiesto/lock inconsistente.
2. El script `npm test` ejecuta solo Create React App/Jest. Los 17 tests Node y 11 scripts Python no están incorporados como una suite única de CI; solo tres scripts Node tienen comandos npm explícitos. Crear comandos/workflow reproducibles que ejecuten todas las pruebas aplicables.
3. No se ejecutó `npm ci`, `npm test`, `npm run build`, ni Playwright porque no se instalaron dependencias. El intento de instalación previo falló por DNS `EAI_AGAIN`.
4. La prueba Playwright `tests/emergency_flow.spec.ts` contiene credenciales de prueba fijas `admin/admin123` y abre el namespace móvil sin pasar `firebaseIdToken`; el middleware del servidor rechaza ese socket. Debe reescribirse para usar un entorno de prueba efímero y credenciales/token de Firebase de prueba, sin secretos reales.
5. `tests/evidence_upload_policy.test.js` necesita el árbol hermano `mobile/panic_button_flutter-master/` del ZIP integrado; pasa cuando se ejecuta desde el árbol completo, pero falla si se extrae únicamente el subdirectorio dashboard. El workflow debe preservar esa dependencia de fixture o desacoplarla con un fixture aislado.

### Configuración/arquitectura de despliegue
6. **SQLite no configurable:** `database.js` fija `__dirname/emergencies.db`; no existe `SOSPY_DATABASE_PATH`. Antes de despliegue debe aceptar una ruta absoluta externa y validar directorio/permisos/volumen persistente, manteniendo compatibilidad y backups.
7. `server/ENVIRONMENT.example` omite variables obligatorias de arranque/autenticación: `SOSPY_JWT_SECRET` (mínimo 32 caracteres), `SOSPY_ADMIN_USERNAME`, `SOSPY_ADMIN_PASSWORD`, y configuración Firebase Admin (`FIREBASE_PROJECT_ID` + `FIREBASE_SERVICE_ACCOUNT_JSON` o ADC). El readiness también requiere almacenamiento de evidencias y backups escribible. Completar la plantilla y la guía sin poner valores secretos.
8. La plantilla actual configura rutas bajo `/var/lib/sospy`, pero no existe todavía un servicio/volumen real que las provea. Deben definirse directorios persistentes separados para SQLite, evidencias, backups y copias de migración.
9. `render.yaml` heredado configura plan Free sin disco persistente. **No desplegarlo** para el sistema integrado ni almacenar datos que deban persistir en ese filesystem.
10. El backend y el dashboard no son dos servicios separados en esta fuente: React se construye en `build/` y Express sirve esos estáticos en el mismo proceso. El despliegue inicial puede ser un servicio web único; no crear un despliegue independiente del frontend salvo que se rediseñe y valide explícitamente.
11. El frontend usa mismo origen en producción para Socket.IO/API; el dominio final, TLS/reverse proxy, `SOSPY_ALLOWED_ORIGINS` y `SOSPY_TRUST_PROXY_HOPS` deben corresponder al dominio y topología reales.
12. Firebase Admin, FCM y OpenAI no están configurados por el ZIP. Las credenciales deben suministrarse como secretos del entorno de despliegue, nunca como archivos commiteados.
13. No hay procedimiento automatizado de restauración integral probado. Las copias de SQLite y de evidencias son separadas; debe probarse restauración coordinada, integridad y recuperación antes de cualquier piloto con datos operativos.

### Integración funcional aún pendiente
14. Comparar formalmente contratos REST/Socket.IO del backend con las versiones ciudadana y policial que se integren (nombres de eventos, payloads, autenticación, ACK, idempotencia, cancelación, expiración y reconexión). La presencia de namespaces no prueba compatibilidad entre versiones.
15. Confirmar con pruebas de extremo a extremo el flujo ciudadano → backend → dashboard, asignación → app policial, recepción/ACK/estado/ubicación y revocación/cambio de sesión.
16. La IA, recomendaciones, FCM y seguimiento móvil requieren configuración, límites, pruebas y supervisión; no deben considerarse funcionales solo por existir módulos/rutas.

## 4. Validaciones estáticas ejecutadas en esta auditoría

| Validación | Resultado |
|---|---|
| Inventario ZIP del subárbol | 198 archivos / 9.829.993 bytes |
| Sintaxis Node `node --check` | 92 archivos JS, 0 errores |
| Pruebas Node de políticas/servicios | 17/17 PASS desde el árbol completo |
| Pruebas Python SQLite | 11/11 scripts PASS, ejecutados individualmente |
| Dependencias instaladas | No |
| `npm ci` / `npm test` / build React | No ejecutados |
| Playwright/E2E real | No ejecutado |
| Arranque Express + SQLite Node + Firebase | No ejecutado |
| Despliegue/HTTPS/almacenamiento persistente | No ejecutado |

Las pruebas Python son scripts ejecutables independientes, no casos descubiertos por `unittest discover`; la ejecución de `unittest discover` por sí sola informó cero tests. La prueba Node de subida de evidencias pasó al extraer el ZIP completo, que incluye el fixture ciudadano hermano.

## 5. Trabajo de desarrollo requerido antes de importar

Orden recomendado, sin desplegar todavía:

1. Alinear `package.json` y `package-lock.json`; ejecutar `npm ci` en runner con acceso a npm.
2. Formalizar los scripts de validación Node/Python/React y añadir CI backend/dashboard.
3. Reparar la prueba Playwright: credenciales de prueba efímeras y autenticación móvil de Firebase Emulator/test; eliminar credenciales fijas y datos personales ficticios persistentes.
4. Externalizar `SOSPY_DATABASE_PATH`; validar ruta, permisos y volumen persistente sin perder la cola de transacciones ni las migraciones.
5. Completar `server/ENVIRONMENT.example` y documentación operativa con todas las variables obligatorias/opcionales y secretos exclusivamente externos.
6. Revisar el frontend y las rutas de producción, health checks, CORS/proxy y despliegue de un solo servicio.
7. Ejecutar build y pruebas reales; corregir todos los fallos antes de importar el árbol de aplicación.
8. Después de importar, verificar los contratos con las apps móvil ciudadana y policial y realizar pruebas de integración con datos ficticios.

## 6. Decisión de importación

**No importar todavía el árbol de aplicación ni desplegar.** La fuente es sustancial y contiene gran parte de la funcionalidad, pero el lockfile está desalineado, falta externalizar la base SQLite, la configuración de entorno es incompleta y la prueba E2E está desactualizada. La siguiente tarea atómica debe ser corregir el manifiesto/lockfile y establecer una validación de dependencias reproducible; no se debe alterar la lógica funcional de emergencias en esa tarea.
