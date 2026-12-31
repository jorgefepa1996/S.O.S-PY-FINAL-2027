# S.O.S-PY — Aplicación policial institucional

**911 · POLICÍA NACIONAL DEL PARAGUAY**

Base Flutter independiente de la aplicación ciudadana. Este componente contiene la lógica de acceso institucional, recepción y gestión de asignaciones, actualización de estados, navegación a la ubicación del incidente, GPS del móvil policial, cola local cifrada y conexión en tiempo real.

## Funciones presentes en el código

- Inicio de sesión mediante Firebase Authentication; el servidor debe vincular previamente el UID autenticado con una unidad policial.
- Consulta periódica de asignaciones como mecanismo de respaldo y canal Socket.IO en `/police` para eventos en tiempo real.
- Confirmación de recepción, transición a «en camino» y «en el lugar»; el cierre de asignación debe validarse también en el backend.
- Navegación externa a Google Maps después de validar las coordenadas recibidas.
- Envío manual de GPS y módulo Android de seguimiento de patrullaje en segundo plano, condicionado a permisos y notificación persistente.
- Cola local cifrada para conservar eventos/ubicaciones pendientes y reintentar la sincronización.
- La cola offline está particionada por UID del agente y origen HTTPS. Los eventos pendientes no se borran al cerrar sesión ni se transfieren a otro agente; quedan disponibles para el mismo UID cuando vuelva a autenticarse en ese servidor.
- Registro y renovación de token FCM según la configuración del proyecto institucional.

## Bloqueo de compilación actual

**Este directorio todavía no es un proyecto Flutter ejecutable completo.** Incluye `lib/`, `pubspec.yaml` y fragmentos XML/recursos Android, pero no incluye la estructura nativa Android completa (`android/`, Gradle wrapper, `settings.gradle`, `build.gradle`, `MainActivity`, etc.) ni el proyecto iOS (`ios/`, Xcode project, `AppDelegate`, `Info.plist`, capacidades y entitlements). Tampoco se ha generado ni validado un `pubspec.lock` propio de esta app.

Por eso no debe afirmarse que la app policial compila, genera APK/IPA o está lista para instalar. Antes de compilar hay que generar los scaffolds Android e iOS con una versión Flutter/Dart compatible con `environment.sdk`, integrar los permisos/servicios y revisar las diferencias de cada plataforma.

## Configuración institucional necesaria

La compilación permanece inoperativa hasta que la institución proporcione el dominio HTTPS oficial y el pipeline de release autorizado lo incluya en ambos defines. No usar un host de ejemplo ni un servidor temporal.

1. Definir identificadores de paquete/bundle aprobados por la institución para Android e iOS.
2. Crear aplicaciones separadas en Firebase institucional y habilitar Firebase Authentication y Cloud Messaging.
3. Generar la configuración nativa correspondiente (`google-services.json` y `GoogleService-Info.plist`) y configurar FlutterFire para cada ambiente.
4. Vincular los UID de agentes con unidades desde el panel institucional; la app no debe permitir que el agente elija arbitrariamente una unidad.
5. Provisionar el host HTTPS oficial mediante el pipeline de compilación autorizado. La app ya no permite introducirlo desde el teléfono. Se requieren ambos defines `POLICE_API_BASE_URL` y `POLICE_API_ALLOWED_HOSTS`; el host debe coincidir exactamente con la allowlist. Solo se acepta HTTPS en el origen raíz, sin credenciales, rutas, query ni fragmentos. No se incluye ningún host ficticio.
6. Configurar permisos Android de ubicación en segundo plano, servicio en primer plano, notificaciones y canales; probar restricciones de batería/fabricante.
7. Para iOS, diseñar y probar por separado los permisos y modos de ubicación en background, notificaciones/APNs y comportamiento de suspensión. No asumir equivalencia con Android.
8. Ejecutar `flutter pub get`, `flutter analyze`, pruebas unitarias y pruebas de integración en dispositivos reales de cada plataforma.

## Límites y criterios de seguridad

- La ubicación policial en segundo plano descrita por el código actual es Android y requiere autorización explícita del agente y notificación persistente. No se declara implementada para iOS.
- Socket.IO y el polling periódico son dos mecanismos distintos; la disponibilidad real depende de que el backend institucional y sus autorizaciones estén desplegados y probados.
- FCM/APNs requieren configuración real de Firebase y credenciales institucionales; el código presente no prueba conectividad con un proyecto Firebase.
- No incluir claves privadas, service accounts, keystores, perfiles de firma ni configuraciones de Firebase de producción en el repositorio.
- Esta base no constituye autorización para despacho real ni reemplaza protocolos operativos, capacitación, pruebas de seguridad y aprobación institucional.
- Si falta el host oficial o no coincide con la allowlist, el acceso queda bloqueado antes de autenticar al agente. No se envía ningún Firebase ID token a un host ingresado por el usuario.
- La validación exacta de host es una barrera de configuración del cliente, no sustituye la validación TLS del sistema operativo, la seguridad del backend ni la aprobación del pipeline que genera el binario.
- Los tests de `PoliceServerConfig` cubren HTTP, host no autorizado, userinfo, puertos alternativos, rutas, query y fragmentos.


## Arranque seguro sin Firebase institucional
- Si `Firebase.initializeApp()` falla porque falta la configuración oficial, la app muestra una pantalla de bloqueo informativa en lugar de cerrarse antes de `runApp()`.
- Esa pantalla solo permite validar apertura y renderizado; no habilita login, asignaciones ni operación sin Firebase y host HTTPS institucionales.
- Los errores de inicialización del servicio de seguimiento se registran sin impedir mostrar la pantalla de acceso; el seguimiento debe validarse por separado.
