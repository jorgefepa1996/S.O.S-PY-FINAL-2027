## Dashboard — build de producción aún bloqueada (2026-12-30)
- Run `52788436477` terminó FAILURE: `npm ci` y el test de login pasaron; `npm run build` falló porque Create React App trata advertencias ESLint como errores cuando `CI=true`.
- Primera corrección aplicada: se quitó el import `ConnectionStatus` no utilizado de `src/App.tsx` (commit `ec070491013ef11db9d493e93cad4f35cc4240b3`).
- Siguen pendientes advertencias en varios componentes (hooks con dependencias incompletas y símbolos no utilizados). No desactivar ESLint ni afirmar build válida hasta que el build completo pase.

- Run `52784747870` FAILURE antes de tests/build: lockfile no sincronizado (`yaml@2.9.1` ausente) y engine de `@firebase/util@1.15.4` requiere Node `>=24.12.0`.
- Workflow corregido para Node `24.12.0` y reconciliación temporal del lockfile; run `52784933845` pendiente. La desincronización del lockfile versionado solo se considera resuelta cuando se revise y se incorpore el artifact generado.

## Dashboard — validación y captura visual pendientes (2026-12-30)
- El nuevo workflow `Dashboard web validation` (run `52784747870`) está en cola; hasta que termine no se declara aprobada la instalación, los tests ni el build.
- El script heredado `capture-dashboard-screenshot.js` requiere `puppeteer`, pero `package.json` no declara esa dependencia. No ejecutarlo ni añadir dependencia a ciegas; preferir la infraestructura Playwright ya declarada o corregir el mecanismo con evidencia.
- El README heredado menciona credenciales `admin/admin123` como ejemplo de acceso. No utilizarlas en un entorno expuesto ni tratarlas como credenciales institucionales; la demostración visual debe usar un entorno aislado y datos ficticios.
- La IA ya tiene componente frontend y módulos de política/pruebas en el repositorio. Su conexión operacional y sus fuentes autorizadas deben auditarse por separado; no afirmar que una IA productiva está conectada solo por existir la pantalla.

---

## App policial — bloqueos de CI resueltos / límites vigentes (2026-12-30)
- [x] Los fallos de widget test registrados en runs `52773692460`, `52774139746` y `52774587404` quedaron corregidos en iteraciones sucesivas.
- [x] Run `52775020699` SUCCESS: análisis, 41 tests, compilación Android debug y publicación de artefacto.
- [x] Artefacto descargado e íntegro; APK debug extraída y hash calculado. ZIP SHA-256 `9be8dce4d10ec62293d6c7566fb49d024288f5fe5f71342a5e8b1338b3b8a179`; APK SHA-256 `b1511ad06a11e1d16d8bd3010411f1845513ae46c98527872ff2260b09fe4160`.
- [ ] Pendiente validar instalación y ejecución en dispositivo Android real. No es release firmada ni prueba de conexión institucional.
- Bloqueos institucionales vigentes: falta Firebase policial oficial, host HTTPS aprobado, allowlist institucional, credenciales de prueba y firma release. No inventar ni desactivar el fail-closed.

---

## App policial — widget test y compilación pendiente (2026-12-30)
- Run 52773692460 FAILURE: 40 tests pasaron y falló el widget test `police_demo_flow_test.dart` al no encontrar “Agente Prueba” tras el registro; analyze pasó. El build Android y artifact se omitieron por el fallo de tests.
- Commit `212face48babfbf5b3fafdce7eb3bb36ff85ec25` añade unfocus explícito del teclado antes de desplazar y tocar el botón de registro.
- Run 52774139746 está IN_PROGRESS; hasta su resultado no existe APK nueva verificable de esta revisión. No afirmar compilación aprobada.
- Bloqueos institucionales independientes: Firebase policial oficial, host HTTPS aprobado, allowlist, credenciales de prueba y firma release siguen sin estar disponibles. No inventar ni desactivar fail-closed.

## App ciudadana — validación de aislamiento Firebase (2026-12-30)

- Corrección subida a `integration/orionpy-unified-import`: el arranque consulta primero la preferencia persistida `is_simulation_mode`; en demo no ejecuta `Firebase.initializeApp` ni registra el handler FCM.
- Se añadieron pruebas unitarias de la decisión de arranque. **Pendiente CI**: hasta que el workflow termine, no se declara validado ni compilado este cambio.
- No bloquea esta corrección: en modo institucional, Firebase sigue siendo requisito. La disponibilidad real de recuperación institucional depende de la Cloud Function y de sus secretos/configuración; no se ha probado en entorno real.
- Requisito demo pendiente: la recuperación local de acceso está actualmente desactivada en `login_screen.dart`; debe implementarse de forma local y sin correo/SMS externo en una tarea posterior.

---

## Corrección de CI Flutter — 2026-12-26

- El run anterior detectó una llave de cierre faltante en `AuthService` y una comprobación null redundante en `ConnectivityService`; ambos defectos fueron corregidos.
- El build APK del run anterior quedó omitido porque la ejecución fue cancelada al entrar nuevos commits; no se toma como validación de APK.
- Run actual `51922392956` en curso sobre el commit `345a098882f2b60a3fb44ed0618372e6a86f22a3`.

## Estado GPS y atajo físico — 2026-12-26

- El GPS del servicio de fondo ahora se activa solo cuando hay una emergencia local activa y se cancela al cerrarla o detener el servicio.
- Android muestra un permiso independiente de ubicación en segundo plano (`locationAlways`); debe concederse para que el seguimiento durante pantalla bloqueada funcione según límites del sistema.
- El atajo de volumen preserva los controles normales; el sistema puede mostrar overlay/sonido. La app ya lo aclara en la pantalla de permisos. La ausencia de overlay no está garantizada.
- CI Flutter `51922392956` pendiente sobre el código actual.


## Geocodificación — 2026-12-26

- La app ya no envía directamente coordenadas a Nominatim.
- `geocoding` continúa usando el geocodificador nativo del sistema operativo para convertir coordenadas en dirección; el proveedor depende de la plataforma y debe declararse en la política de privacidad antes del piloto.
- CI Flutter `51922392956` pendiente.


## Protección de identidad y cuenta — 2026-12-26

- Outbox ahora se almacena por UID Firebase; la conexión Socket.IO queda ligada al UID que obtuvo el token. ACK/rechazos de un socket con identidad distinta no modifican la cola.
- Los mensajes legacy se migran solo cuando el UID original puede demostrarse; los mensajes huérfanos no se transmiten. Se requiere revisión manual para cualquier caso legacy no atribuible.
- Logout no está permitido si existe SOS activo o mensaje crítico pendiente. Revoca token FCM, detiene socket y servicio de fondo y solo después firma salida; si no puede revocar/detener, conserva sesión para evitar mezclar identidades.
- Se eliminó la consulta de CI al servicio privado `turuc.com.py`. No existe integración oficial autorizada en el repo; el registro permite carga manual sin enviar CI a terceros.
- Los logs de Auth ya no incluyen DNI, correo o UID.
- CI Flutter run `51921718105` pendiente para validar los cambios.


## Bloqueo de endpoint institucional y plataforma física — 2026-12-26

- El endpoint heredado `https://emergency-dashboard-utyi.onrender.com` fue retirado como default. La app ya no conecta a ese servidor ni permite enviar Firebase ID token a cualquier URL introducida.
- `DashboardEndpointPolicy` exige coincidencia exacta con `SOSPY_API_BASE_URL` de compilación para el servidor primario HTTPS; el fallback también debe estar aprobado o ser loopback/emulador en debug.
- No se ha suministrado hostname HTTPS definitivo del servidor propio. Hasta incorporarlo en un build autorizado, la app permanece desconectada y conserva mensajes críticos en outbox. Esto evita fuga de tokens y evita enviar SOS al servidor antiguo.
- La pantalla de configuración ya no pide una API key manual no utilizada. Autenticación Socket.IO continúa basada en Firebase ID token.
- Atajo físico: `EmergencyAccessibilityService.onKeyEvent` devuelve false para preservar el volumen normal; por eso Android puede mostrar el overlay/sonido del sistema. Suprimirlo consumiendo teclas afectaría el control normal de volumen. Requiere decisión de UX y prueba física; no declarar modo completamente silencioso.
- iOS no tiene Bundle Identifier aprobado ni `GoogleService-Info.plist`; `firebase_options.dart` solo configura Android. No fabricar estos valores.
- CI Flutter run `51920830880` pendiente sobre el código actual de endpoints, evidencia y ACK. Backend run `51920268183` SUCCESS.


## Estado actualizado — 2026-12-26 (contratos móviles)

- El cliente y backend ya comparten los eventos de refuerzo y finalización:
  - `mobile_reinforcements_request`: requiere UID autenticado propietario, emergencia activa y `messageId`; se registra en SQLite con ID idempotente.
  - `emergency_resolved` / `emergency_cancelled`: se persisten en backend y devuelven ACK correlacionado; el cliente mantiene la emergencia local si no llega confirmación.
- Los refuerzos notifican al Dashboard mediante el evento de notificación existente `new_notification` y quedan en la bitácora.
- Se minimizan datos del evento de refuerzo: no se almacenan coordenadas crudas; solo código de motivo, tipo de gatillo permitido y calidad de ubicación.
- Se detectó que `npm ci` fallaba por desincronización de `package-lock.json` (faltaba `yaml@2.9.1`). El workflow ahora sincroniza el lockfile desde `package.json`, lo publica en la rama de integración y luego ejecuta instalación reproducible. Run `51920103299` en curso.
- CI Flutter para los cambios de refuerzo/cierre/rechazo: run `51920233739` en curso; incluye JDK 17 y build APK debug.
- Sigue pendiente confirmar ambos workflows, build APK con JDK 17, prueba física Android con pantalla bloqueada/proceso terminado y configuración/validación iOS. No declarar la app ciudadana terminada hasta cerrar estas comprobaciones.
- No hay evidencia de un despliegue backend conectado a un dispositivo real; las pruebas de CI no sustituyen esa validación.


## Actualización vigente — 2026-12-26
- **Compatibilidad Flutter/Android:** el run `51918744616` reveló que Flutter 3.50.4 requiere Gradle 9.3.1, AGP 9.1.1 y Kotlin Gradle Plugin 2.4.10 o posterior. Proyecto actualizado a Gradle 9.3.1, AGP 9.1.1, KGP 2.4.20, Google Services 4.6.0 y JDK 17. Run `51919093262` pendiente para confirmar build.

- **Build Android:** CI ejecutó `flutter analyze` y `flutter test` con éxito, pero el build APK falló porque el runner tomó Temurin JDK `25.0.5.1`; Kotlin no puede parsear esa versión de Java. El workflow ya fuerza JDK 17; run `51918744616` pendiente para confirmar que el bloqueo queda resuelto.
- **Atajo físico Android:** el flujo de código ahora persiste el gatillo desde el receiver nativo y lo consume el isolate de fondo. Falta validar en teléfono real con pantalla bloqueada y proceso terminado; las restricciones Android de inicio de foreground service deben probarse en dispositivo.
- **iOS:** no hay atajo de volumen equivalente implementado; la pantalla ahora informa que no está disponible. Sigue pendiente `GoogleService-Info.plist` y Bundle Identifier iOS aprobado.
- **Contrato backend aún pendiente para cerrar la app ciudadana:** el servidor no maneja `mobile_reinforcements_request`; el cliente usa `emergency_finalization_confirmed` mientras el backend acepta `emergency_resolved` y `emergency_cancelled`. Corregir contrato y confirmaciones antes de declarar completo el componente.
- La app ciudadana no se declara terminada ni apta para emergencias reales hasta superar validación integral y pruebas físicas.

---

## Contexto previo — antes de la actualización de esta sesión (2026-12-26)

- La rama contiene `lib/firebase_options.dart` y `android/app/google-services.json` para el proyecto Firebase informado `sos-py-final-2027`; su presencia no demuestra autenticación ni conectividad real.
- La configuración Firebase iOS (`ios/Runner/GoogleService-Info.plist`) y el Bundle Identifier iOS aprobado siguen pendientes.
- Esta nota es histórica; la implementación ACK, los tests y el estado CI vigente están detallados en la actualización inicial de este archivo.
- No se ha demostrado entrega end-to-end contra un backend desplegado ni se ha validado el flujo en teléfonos físicos.
- La app ciudadana permanece en desarrollo. No declarar instalable/operativa para emergencias reales hasta completar análisis, pruebas, build nativo, permisos y validación física.

---

# BLOQUEOS — S.O.S-PY-FINAL-2027

## Configuración Firebase de la app ciudadana
- Run `51181659954`, commit `0defd77a843004dc9f7b972a467f28741a36cc1a`: `flutter pub get` y publicación del lockfile correctos; 6/6 pruebas aprobadas.
- `flutter analyze` falla por cinco errores:
  - `lib/main.dart`: import `firebase_options.dart` ausente y dos referencias `DefaultFirebaseOptions` indefinidas.
  - `lib/services/background_service.dart`: import `../firebase_options.dart` ausente y referencia `DefaultFirebaseOptions` indefinida.
  - `lib/services/cleanup_service.dart`: import `../firebase_options.dart` ausente.
- `AppTheme.orange500` ya está corregido y no aparece entre los errores.
- El análisis registra 321 issues totales; warnings e infos restantes no equivalen a errores de compilación.
- Android aplica Google Services; falta `android/app/google-services.json`. Para iOS, si está en alcance, se requiere `ios/Runner/GoogleService-Info.plist`.
- El propietario debe generar la configuración oficial del proyecto Firebase correcto y entregarla por canal privado. No crear archivos ni valores ficticios ni publicar secretos.

## App policial — scaffold fuente auditado; paquete manual preparado, importación pendiente
- Fuente: `DOC-20261220-WA0021.zip`, SHA-256 `e494314b13767517561d65090e03a114146a8fc09c69e2b0c1243f1cbbb86dfc`.
- El ZIP contiene `mobile/police_response_app/` con 10 archivos (README, pubspec, 3 Dart, 3 fragmentos Android/XML/recursos y estado de bootstrap) y `scripts/bootstrap-police-platforms.sh`.
- Verificación del árbol remoto `main`: `mobile/` contiene únicamente `panic_button_flutter-master/`; la app policial y el script bootstrap no están publicados.
- El scaffold policial no incluye directorios nativos Android/iOS, `pubspec.lock` ni pruebas. No se debe presentar como app compilable.
- El script bootstrap fija `--org py.sospy` y el nombre de proyecto `sospy_police_response`. No ejecutarlo hasta confirmar los identificadores institucionales Android/iOS.
- Bloqueo crítico de seguridad: `lib/main.dart` permite introducir cualquier URL HTTPS y luego envía el Firebase ID token como Bearer a ese host. Antes de cualquier uso con cuentas reales, se debe limitar el destino a un host institucional confiable, provisionado y verificable. El host aún no fue suministrado; no inventarlo.
- La cola local policial usa `FlutterSecureStorage`, pero los elementos no llevan ámbito explícito de UID/servidor. Revisar aislamiento y comportamiento de cambio de sesión antes de despliegue multiagente.
- El callback iOS de background retorna `true` sin implementar el ciclo de seguimiento. La UI ya limita el seguimiento a Android; no declarar seguimiento iOS operativo.
- Firebase policial institucional no está configurado; `Firebase.initializeApp()` no basta sin archivos/configuración oficiales.

## Otros límites de validación
- No existe `key.properties` ni keystore; no ejecutar build release firmado.
- Las 6 pruebas ciudadanas no validan build Android, Firebase real, integración institucional ni pruebas en dispositivos.
- El repositorio público debe permanecer libre de secretos, datos personales y credenciales institucionales.


## Paquete de configuración Firebase — 2026-12-22
- Se inspeccionó el código de `main`: faltan `lib/firebase_options.dart`, `android/app/google-services.json` e `ios/Runner/GoogleService-Info.plist`.
- El identificador Android actual `com.example.panic_button_flutter` es provisional; no registrar hasta confirmación institucional.
- El ID Firebase fue informado por el propietario (`sos-py-final-2027`); no se generaron opciones ni archivos falsos. El identificador Android fue aprobado como `py.sospy.ciudadana`; iOS está confirmado en alcance, pero su Bundle Identifier aún debe definirse y aprobarse.
- Se publicó la guía segura `docs/FIREBASE_SETUP.md`; contiene pasos oficiales, validaciones y exclusiones de secretos.


## Paquete manual de scaffold policial — 2026-12-22
- Paquete: `SOSPY-police-scaffold-manual-upload.zip`; SHA-256 `82fdd658b517b712d609e162e1abdb18d2daf02a16937257456ceccbee3d0b2c`.
- Incluye 10 archivos originales en `mobile/police_response_app/`, `scripts/bootstrap-police-platforms.sh`, `scripts/verify-police-scaffold.sh`, y `.github/workflows/police-scaffold-validation.yml`.
- Validación local aprobada: inventario exacto, sintaxis Bash y prueba de integridad ZIP. La carga a GitHub y el workflow remoto siguen pendientes.
- El paquete contiene `docs/POLICE_SCAFFOLD_IMPORT_NOTES.md` con los bloques documentales para registrar el avance sin sobrescribir el historial existente.
- Bloqueo crítico sin resolver: restringir el host HTTPS antes de enviar el Firebase ID token como Bearer. No usar cuentas reales ni desplegar hasta implementar y probar una allowlist institucional.
- No ejecutar el bootstrap hasta confirmar institucionalmente `py.sospy` y `sospy_police_response`; no generar plataformas ni credenciales ficticias.


## Paquete de preparación Firebase — 2026-12-22
- ZIP preparado: `SOSPY-Firebase-Setup-Package.zip` (3.893 bytes; SHA-256 `2e261fe73e2305caa18bfc899ecbba15c3e37d07334b076ab66f0045c3386fea`).
- Contenido: guía de configuración, datos que debe confirmar el propietario y script de verificación local. Integridad ZIP y sintaxis Bash verificadas.
- Este paquete no contiene `firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist` ni credenciales; no puede completar Firebase por sí solo.
- El propietario informó el ID Firebase `sos-py-final-2027` y aprobó Android `py.sospy.ciudadana`. iOS está confirmado en alcance, pero falta definir/aprobar su Bundle Identifier. El paquete no contiene configuración generada; no inventar archivos ni reutilizar el ID Android provisional anterior.
- El paquete Firebase es distinto del ZIP `SOSPY-police-scaffold-manual-upload.zip`; no sustituye ni importa el scaffold policial.


## Actualización Firebase — 2026-12-22
- El propietario informó que creó el proyecto Firebase con nombre visible `sospyfinal2027` e ID `sos-py-final-2027`.
- El ID se registra como dato proporcionado por el propietario; no se afirma una verificación independiente dentro de la cuenta Firebase.
- El `applicationId` leído en `android/app/build.gradle.kts` es `com.example.panic_button_flutter` y el propio archivo lo identifica como valor por personalizar; se considera provisional y no debe registrarse en Firebase sin aprobación.
- El identificador Android definitivo `py.sospy.ciudadana` fue aprobado posteriormente; iOS también fue confirmado en alcance. No generar ni inventar `firebase_options.dart` o archivos de plataforma antes de completar la migración Android y definir/aprobar el Bundle Identifier iOS.


## Decisión de identificador Android — 2026-12-22
- El propietario aprobó `py.sospy.ciudadana` como identificador de la app ciudadana.
- El código actual usa `com.example.panic_button_flutter` en `applicationId`, `namespace`, paquetes Kotlin y canales/acciones internos. No basta con cambiar una sola línea.
- La migración integral y su validación de compilación quedan pendientes. No registrar todavía la app Android en Firebase ni generar archivos de configuración hasta completar y validar esa migración.
- iOS está confirmado en alcance por el propietario (2026-12-22); falta definir y aprobar su Bundle Identifier. Android conserva prioridad.


## Alcance iOS confirmado — 2026-12-22
- El propietario confirmó que la app ciudadana debe contemplar Android e iOS.
- Android mantiene prioridad: completar primero la migración integral a `py.sospy.ciudadana` y validar compilación.
- Bloqueo iOS pendiente: definir y aprobar el Bundle Identifier antes de registrar la app en Firebase y generar su configuración oficial.
- No prometer equivalencia de funciones en segundo plano entre Android e iOS; deben validarse por separado según las capacidades y restricciones del sistema operativo.


## Migración Android — 2026-12-22
- Migrados `applicationId` y `namespace` a `py.sospy.ciudadana`.
- Migradas las declaraciones de paquete Kotlin de MainActivity, EmergencyAccessibilityService, PanicTriggerReceiver, PanicWidgetActionReceiver, PanicWidgetProvider y ScreenStatusReceiver.
- Migradas las acciones de broadcast del flujo SOS/widget y el MethodChannel de Flutter; AndroidManifest actualizado.
- La ruta física Kotlin todavía conserva `com/example/panic_button_flutter/`; no impide la compilación Kotlin por sí misma, pero queda pendiente normalizarla.
- La compilación Android aún no está validada. El workflow CI vigente no ejecuta `flutter build apk`; además la app no dispone todavía de `lib/firebase_options.dart` ni `android/app/google-services.json`. No fabricar configuración ni credenciales. La validación integral requiere registrar la app Android en el proyecto Firebase informado y obtener su configuración oficial.


## Estado confirmado de CI — 2026-12-22
- Workflow ciudadano `51192414548`, commit `30a13599e06363685659448d84f2aa6026264512`: `flutter pub get` y publicación del lockfile aprobados; `flutter test --no-pub` aprobó 6/6 pruebas.
- `flutter analyze` falla por seis errores de configuración: falta `firebase_options.dart` en `lib/main.dart`, `lib/services/background_service.dart` y `lib/services/cleanup_service.dart`; faltan las referencias `DefaultFirebaseOptions` en `main.dart` (dos) y `background_service.dart` (una).
- El workflow termina en failure porque la etapa de validación exige `ANALYZE_RESULT=success`; no se debe interpretar como fallo de las seis pruebas.
- Bloqueo real: falta generar la configuración oficial para la app Android registrada con package `py.sospy.ciudadana` dentro del proyecto Firebase informado `sos-py-final-2027`. No crear opciones falsas ni subir archivos de configuración/credenciales al repositorio público.
- La compilación APK todavía no se ha ejecutado por CI. Requiere configuración oficial Firebase antes de afirmar build validado.


## Actualización de verificación Firebase Android — 2026-12-22
- El propietario confirmó que pulsó Confirmar cambios en GitHub.
- Archivo encontrado y leído en `mobile/panic_button_flutter-master/android/app/google-services.json`.
- Validación estructural: JSON parseable; `project_info.project_id=sos-py-final-2027`; paquete cliente `py.sospy.ciudadana` coincide con el `applicationId` aprobado.
- Gradle: `android/settings.gradle.kts` ya declara `com.google.gms.google-services` versión 4.4.2 y `android/app/build.gradle.kts` ya aplica el plugin. No hace falta añadirlo otra vez.
- Bloqueo restante confirmado: no existe `lib/firebase_options.dart`, requerido por `main.dart`, `background_service.dart` y `cleanup_service.dart`. El JSON Android no genera ese archivo Dart ni elimina esos errores de análisis.
- Próximo paso: generar/obtener las opciones Dart oficiales mediante FlutterFire CLI en un entorno con Flutter/Firebase CLI y acceso autorizado al proyecto. El usuario está trabajando desde Android móvil; no pedirle ejecutar comandos locales que no puede correr. No inventar `firebase_options.dart` ni declarar build APK validado.

## Generación de opciones Firebase Android — 2026-12-22
- Creado `mobile/panic_button_flutter-master/lib/firebase_options.dart` con los valores de configuración leídos del `android/app/google-services.json` oficial, cuyo `project_id` y paquete se verificaron previamente. No se fabricaron valores.
- La configuración solo habilita Android. En iOS/web/escritorio la propiedad `currentPlatform` falla explícitamente con `UnsupportedError` para evitar inicializar Firebase con datos Android en otra plataforma.
- Añadido test de consistencia `test/firebase_options_test.dart`.
- El entorno de ejecución de esta sesión no tiene Flutter ni Dart instalados y no permite ejecutar localmente `flutter analyze`/ `flutter test`. GitHub Actions se disparó automáticamente en el commit `5d0f0f0fb029847effc3f5c87c86a37eb32d7f57`; el resultado está pendiente de revisión.
- La salida no debe describirse como generación ejecutada por FlutterFire CLI: los campos se derivaron directamente del archivo oficial descargado. Para añadir iOS u otras plataformas sí debe ejecutarse FlutterFire CLI con el proyecto y registros oficiales de cada plataforma.
- No se ha ejecutado `flutter build apk` ni se ha validado instalación en dispositivo.

## Resultado CI tras incorporar Firebase Android — 2026-12-22/23
- Run `51212688817`: dependencias correctas; `flutter test` aprobó 7/7; la nueva prueba `firebase_options_test.dart` pasó.
- `flutter analyze` ya no reporta errores de configuración Firebase: se verificaron 0 diagnósticos `error`; sí reportó 14 warnings y 302 infos (316 issues) y terminó con exit code de fallo por warnings existentes.
- Los warnings incluyen campos/variables/imports no usados; se eliminaron los tres imports sin uso de `cleanup_service.dart` en commit `828aab365dff970a21e41ee65663e696906d2df0`.
- Segundo run `51212958219` para ese commit estaba en ejecución al registrar esta actualización; consultar resultado final antes de cerrar.
- No confundir análisis sin errores Firebase con CI completamente verde: las advertencias preexistentes siguen siendo deuda de calidad. No desactivar reglas ni rebajar el control para forzar un verde artificial.
- No se ejecutó build APK ni se validó en dispositivo.

## Cierre CI Firebase Android — run 51212958219
- Run del commit `828aab365dff970a21e41ee65663e696906d2df0`: `flutter pub get` success, lockfile publish success y `flutter test` 7/7 success.
- `flutter analyze` no presenta errores (0 `error`), pero sigue devolviendo exit code 1 por 11 warnings de código preexistente y 301 infos. Los warnings se concentran en campos/variables no usados y dos variables de excepción no usadas; ubicaciones exactas están en el log del run.
- El enforcement falla únicamente porque exige `ANALYZE_RESULT=success`; no ocultar los warnings ni relajar el workflow para forzar un resultado verde.
- Los errores de Firebase por archivo ausente/referencias indefinidas quedaron resueltos con `lib/firebase_options.dart` y la prueba de consistencia Android.
- Pendiente en tarea separada: revisar los 11 warnings de forma segura, validar tests y análisis nuevamente. No ejecutar APK build hasta que se defina/complete esa validación.

## Corrección de warnings Dart — 2026-12-22
- Se actualizaron los 11 puntos marcados por el análisis previo. Los cambios están publicados en la rama main.
- La corrección se hizo preservando comportamiento: fecha/hora y cierre ahora se presentan en historial; iconos de estado se muestran en cronología; el loading de ubicación informa cuando no hay posición; mensajes de PlatformException muestran su detalle.
- La variable de dirección local no usada fue retirada, pero el mapa de dirección enriquecida continúa incluido en el envío existente.
- Los campos de servicios biométricos/almacenamiento sin uso fueron retirados junto con sus imports en esas pantallas; los servicios y sus funciones no fueron borrados ni modificados.
- Pendiente de validación: esperar el workflow posterior a estos cambios y confirmar flutter analyze y flutter test. No se ha ejecutado flutter build apk.


## Revisión workflow 51213680083 — 2026-12-22
- Resultado: `flutter test` aprobó 7/7. `flutter analyze` reportó cero errores y cero warnings, pero 301 infos y salió con código 1 porque Flutter 3.50.4 los trata como fatales por defecto.
- Se cambió únicamente la invocación del analizador en CI a `--no-fatal-infos --fatal-warnings`. Los infos permanecen visibles en el log; los warnings y errores siguen siendo bloqueantes. No se ocultaron diagnósticos ni se deshabilitaron reglas.
- Pendiente confirmar el siguiente workflow con este criterio y volver a comprobar las pruebas.
- No se ha ejecutado build APK.


## Validación CI — run 51214043826 (2026-12-23)
- [x] Workflow completo `51214043826` terminó con conclusión `success`.
- [x] Análisis Dart/Flutter: success usando `--no-fatal-infos --fatal-warnings`; no se suprimen warnings ni errores.
- [x] Pruebas Flutter: success.
- [x] Enforcement: success.
- [ ] Esta validación no ejecutó `flutter build apk`, no prueba instalación/dispositivo ni integra Firebase institucional real.
- [ ] Sigue pendiente importar el scaffold policial; no hacerlo hasta resolver el host HTTPS arbitrario que podría recibir el Firebase ID token como Bearer y revisar aislamiento de identidad de la cola.
- [ ] El ZIP de preparación Firebase no contiene credenciales ni configuración de plataforma; no reemplaza los archivos oficiales ni el proceso de registro iOS.


## Reauditoría del paquete policial — 2026-12-23
- ZIP `SOSPY-police-scaffold-manual-upload.zip`: 21.842 bytes; SHA-256 `82fdd658b517b712d609e162e1abdb18d2daf02a16937257456ceccbee3d0b2c`; integridad ZIP aprobada.
- Inventario exacto del scaffold: 10 archivos. Los scripts `bootstrap-police-platforms.sh` y `verify-police-scaffold.sh` pasan `bash -n`; el verificador termina con PASS para el inventario y advierte expresamente que no valida build y que el host debe restringirse.
- Bloqueo confirmado en código: `PoliceLogin.login()` acepta cualquier URL HTTPS. `PoliceHome` usa esa base para REST y Socket.IO con Firebase ID token; `police_background_tracking.dart` usa el mismo host configurado y transmite el token Bearer. Validar solo esquema HTTPS no valida identidad/autorización del servidor.
- Dato crítico faltante: host HTTPS institucional oficial/autorizado y mecanismo confiable de provisión. No inventar hostname ni allowlist; no subir/activar la app policial ni probar con cuentas reales hasta resolverlo.
- También falta aprobación institucional explícita de `py.sospy` y `sospy_police_response` antes de ejecutar bootstrap para plataformas nativas.

- Detalle confirmado en logs del run `51214043826`: 301 `info`, 0 warnings, 0 errors; pruebas Flutter 7/7 aprobadas.


## Actualización — servidor policial endurecido (2026-12-23)
- Se preparó un paquete actualizado que elimina el campo donde el agente podía introducir cualquier servidor.
- El acceso ahora requiere dos valores de build: `POLICE_API_BASE_URL` y `POLICE_API_ALLOWED_HOSTS`. La coincidencia del hostname es exacta; sin configuración válida no se inicia Firebase Authentication.
- REST, Socket.IO y seguimiento de fondo usan el origen validado; el isolate de seguimiento repite la validación antes de enviar ubicación.
- Se añadieron pruebas unitarias para HTTP, host ajeno, userinfo, puertos alternativos, rutas, query y fragmentos.
- Validación local disponible: verificador del scaffold PASS, Bash syntax PASS, comprobaciones estáticas de flujos PASS, ZIP íntegro. No hay Flutter/Dart SDK en este entorno, por lo que no se afirma que los tests Dart hayan corrido.
- BLOQUEO INSTITUCIONAL PENDIENTE: falta el hostname HTTPS oficial y autorizado. No inventarlo ni probar credenciales reales. La app permanece fail-closed hasta recibirlo y aprobar el pipeline que genera el binario.
- El paquete no genera plataformas nativas, Firebase institucional ni firma; los identificadores Android/iOS siguen pendientes de aprobación institucional.


## Infraestructura propia S.O.S-PY — decisión inicial (2026-12-22)
- El propietario confirmó que S.O.S-PY tendrá servidor propio; no se solicitará acceso al servidor de la Policía Nacional.
- El backend fuente se encontró en el ZIP integrado de continuidad, bajo `dashboard/emergency-dashboard-master/`, pero todavía no está importado en `main`.
- Auditoría preliminar: Node.js >=18.17, Express, Socket.IO, SQLite mediante `sqlite3` y Firebase Admin.
- `database.js` fija SQLite en `__dirname/emergencies.db`; no se encontró una variable de entorno para cambiar ese path. Los datos de evidencias y respaldos tienen rutas locales por defecto y deben migrarse explícitamente a almacenamiento persistente.
- El manifiesto heredado de Render utiliza plan gratuito, sin disco persistente. Render documenta que el filesystem por defecto es efímero y que los discos persistentes requieren servicios pagos. La región de Render tampoco incluye Sudamérica. No desplegar con ese manifiesto.
- Railway no lista regiones de ejecución sudamericanas. Fly.io publica una consolidación: GRU (São Paulo) se migra a SJC a partir de febrero de 2027. No seleccionar esas plataformas para este despliegue inicial.
- Proveedor elegido para primera etapa: Amazon Lightsail, Linux en São Paulo (`sa-east-1`). Referencia de plan 2 GB: USD 12/mes; la cuenta, la región opt-in, impuestos, tráfico y extras pueden cambiar el costo final. AWS publica disponibilidad de Lightsail en São Paulo y los bundles de instancia.
- **Bloqueo de cuenta/costo:** no se ha conectado ni autorizado una cuenta AWS, no se creó infraestructura y no se generó ningún cargo. El propietario debe controlar la cuenta y aprobar el presupuesto antes de crear recursos.
- **Bloqueo de dominio:** no se ha proporcionado ni adquirido un dominio propio. No inventar hostname. HTTPS y allowlist policial se configuran solo después de controlar el dominio y desplegar el backend.
- **Bloqueo técnico:** antes del despliegue hay que externalizar la ruta SQLite a un directorio persistente, ajustar evidencias/backups, revisar dependencias y crear CI Node.js. No publicar ni usar datos reales hasta validar controles de seguridad, copias y restauración.
- **Límite operativo:** una única instancia SQLite es una primera etapa de desarrollo/piloto controlado; no proporciona alta disponibilidad ni justifica declarar el sistema apto para emergencias reales.

Referencias oficiales consultadas el 2026-12-22:
- AWS Lightsail regiones: https://docs.aws.amazon.com/lightsail/latest/userguide/understanding-regions-and-availability-zones-in-amazon-lightsail.html
- AWS Lightsail precios: https://aws.amazon.com/lightsail/pricing/
- Render discos persistentes: https://render.com/docs/disks
- Render regiones: https://render.com/docs/regions
- Railway regiones: https://docs.railway.com/deployments/regions
- Fly.io consolidación regional: https://fly.io/changelog/2027-region-consolidation/


## Importación del backend propio — bloqueo de validación (2026-12-23)
- Se inspeccionaron el ZIP integrado de continuidad y el ZIP de parche del backend.
- El ZIP integrado contiene el árbol `dashboard/emergency-dashboard-master/` (198 archivos; aprox. 9.83 MB extraídos), con `server.js`, `database.js`, módulos de autorización/políticas, frontend, pruebas y documentación.
- El `server.js` del parche es idéntico al integrado. Su `database.js` elimina `evidenceLimitTransactionQueue`, que serializa las transacciones de límites de evidencias sobre una conexión SQLite compartida. No aplicar esa sustitución sin pruebas de concurrencia/regresión; se prioriza el archivo integrado.
- Se intentó `npm ci --no-audit --no-fund` con Node v22.16.0 y npm 10.9.2. npm no pudo resolver/descargar desde `registry.npmjs.org` (error `EAI_AGAIN`); no se completó la instalación y no se ejecutaron tests.
- **Bloqueo actual:** falta una ejecución con acceso de red a npm para instalar dependencias y validar scripts/tests antes de importar el backend. No declarar CI verde ni backend probado.
- No se importó ningún archivo de backend en GitHub ni se desplegó nada. El manifiesto `render.yaml` heredado sigue sin ser apto para persistencia en plan gratuito.


## Auditoría backend/dashboard del ZIP integrado — 2026-12-23

Fuente auditada: `SOS.PY_FINAL_INTEGRADO/dashboard/emergency-dashboard-master/`, 198 archivos / 9.829.993 bytes. Inventario y resultados completos en `docs/BACKEND_DASHBOARD_AUDIT.md`.

Bloqueos técnicos confirmados antes de importar/desplegar:
- `package.json` requiere `firebase-admin ^13.0.2`, mientras `package-lock.json` declara `^11.11.1` y resuelve 11.11.1. Alinear ambos y validar `npm ci` con runner que tenga acceso a npm.
- `database.js` guarda SQLite en `__dirname/emergencies.db`; falta variable de ruta configurable para volumen persistente.
- `server/ENVIRONMENT.example` no documenta variables obligatorias `SOSPY_JWT_SECRET`, `SOSPY_ADMIN_USERNAME`, `SOSPY_ADMIN_PASSWORD`, `FIREBASE_PROJECT_ID` y `FIREBASE_SERVICE_ACCOUNT_JSON`/ADC. No agregar secretos al repositorio.
- Playwright contiene credenciales fijas `admin/admin123` y abre el namespace móvil sin Firebase ID token; no es una prueba E2E válida en el estado actual.
- `npm test` no ejecuta toda la suite de políticas Node ni los scripts SQLite Python. Se requiere un pipeline reproducible que incluya los tests aplicables.
- La prueba `evidence_upload_policy.test.js` depende del directorio hermano de la app ciudadana del ZIP completo; el workflow debe preservar ese fixture o aislarlo.
- No hay validación de `npm ci`, build React, Playwright, arranque completo Node/SQLite/Firebase ni despliegue.
- `render.yaml` heredado utiliza plan Free sin disco persistente; no desplegarlo para datos que deban conservarse.
- Falta probar compatibilidad real REST/Socket.IO con las apps ciudadana/policial y restauración coordinada de base SQLite + evidencias.

Validaciones limitadas aprobadas: sintaxis de 92 archivos JS; 17 tests Node de políticas/servicios; 11 scripts Python SQLite, todos PASS. Esto no equivale a build ni prueba integral.

Decisión: no importar ni desplegar todavía. Próxima tarea: alinear manifiesto/lockfile y validar instalación reproducible en GitHub Actions; luego corregir configuración de persistencia, pruebas E2E y entorno antes de importar.


## CI de dependencias backend — 2026-12-23

- `package.json` importado con `firebase-admin ^13.0.2`.
- El workflow inicial falló antes de instalar dependencias porque `actions/setup-node` configuraba caché contra un `package-lock.json` que aún no existía. El workflow se corrigió para generar el lockfile primero y luego ejecutar `npm ci`.
- El run `51262612603` no alcanzó a ejecutar npm. Aún no hay un nuevo run visible para la versión corregida; el lockfile no se ha generado ni publicado. Mantener este punto abierto hasta comprobar `npm ci` y el lockfile resultante.


## Dependencias backend y persistencia SQLite — 2026-12-23
- Lockfile resuelto: `firebase-admin ^13.0.2` en manifiesto y lockfile; paquete bloqueado `13.10.0`. Run GitHub Actions `51263591920` aprobó `npm ci` y la comprobación de versión. Commit del lockfile `38dcad40cc03ee945b9e7dec5d735905000b90df`.
- Persistencia SQLite: preparado `SOSPY_SQLITE_PERSISTENCE_PATCH.zip` con la modificación de `database.js`, helper de ruta, prueba integrada y ejemplo de entorno. SHA-256 `fa019be619838a49fbcbf7662beb82c137634d7778c1a3fa3db894eea642adc3`.
- Validaciones locales del parche: sintaxis Node y helper de rutas PASS. La prueba con la clase `EmergencyDatabase` no se ejecutó todavía porque el backend fuente no está importado en `main`; el ZIP es el origen auditado. No marcar persistencia como implementada ni probada hasta importar el parche y ejecutar el test en Actions.
- Bloqueo vigente: importar el parche conservando rutas y ejecutar la prueba SQLite. No desplegar ni crear infraestructura.


## Integración de persistencia SQLite — 2026-12-23
- El ZIP de parche y el ZIP fuente integrado fueron recuperados y comparados. El `database.js` parcheado parte de la clase original y añade resolución configurable de `SOSPY_DATABASE_PATH`, preparación segura del directorio y permisos restrictivos del archivo.
- En `main` existen `package.json`, `package-lock.json` y el workflow de dependencias, pero siguen ausentes `database.js` y `police_workflow.js`.
- El parche no fue publicado: la vía GitHub disponible acepta contenido UTF-8 de archivos, no la carga directa del ZIP local. No se debe sustituir el archivo grande por una versión truncada/reconstruida.
- No se ejecutó prueba de persistencia en Actions. El test de integración requiere el `database.js` real, `sqlite3` instalado mediante `npm ci` y su dependencia `police_workflow.js`.
- **Bloqueo operativo:** transferir los archivos extraídos como contenido de repositorio (incluido el `database.js` completo) mediante una vía de carga de archivos que preserve bytes/texto; luego ejecutar el workflow y corregir cualquier fallo. No desplegar.


## Estado tras recibir nuevamente el ZIP SQLite — 2026-12-23
- El adjunto está disponible en `/mnt/data/files/SOSPY_SQLITE_PERSISTENCE_PATCH.zip`; ZIP íntegro, 7 archivos, SHA-256 `fa019be619838a49fbcbf7662beb82c137634d7778c1a3fa3db894eea642adc3`.
- Validación local previa a importación: sintaxis de los cuatro archivos JavaScript PASS y pruebas del helper de rutas PASS. Estas comprobaciones no sustituyen la prueba real con `sqlite3`.
- Bloqueo restante: transferir el contenido completo del ZIP al árbol `main`. Las acciones GitHub disponibles crean/actualizan archivos de texto pero no aceptan una ruta local ni el archivo adjunto como fuente. No se debe reconstruir ni truncar `database.js`.
- No se ejecutaron `npm ci` ni el test real de cierre/reapertura. La tarea sigue abierta y no se desplegó.


## Reanudación SQLite — 2026-12-24 (auditoría posterior a recuperar el ZIP)
- [x] ZIP recuperado desde el adjunto: 7 archivos, 81.281 bytes descomprimidos; SHA-256 del ZIP `fa019be619838a49fbcbf7662beb82c137634d7778c1a3fa3db894eea642adc3`; `unzip -t` PASS.
- [x] `node --check` PASS en los cuatro archivos JavaScript del parche.
- [x] Pruebas aisladas de `database_path.js`: ruta por defecto, ruta absoluta, rechazo de ruta relativa/raíz, creación de directorio y permisos 0700: PASS.
- [ ] Prueba de integración `tests/database_path.test.js`: no ejecutable en este contenedor porque no está instalada la dependencia `sqlite3` (`MODULE_NOT_FOUND`). Debe ejecutarse en GitHub Actions tras `npm ci`.
- [x] Confirmado que `main` sigue en `bc3904d5e3bec4898239fd0076878a8a762fe45e` antes de los cambios de documentación; workflow existente conserva generación de lockfile, `npm ci` y verificación de Firebase Admin 13.x.
- [ ] Integración de los 7 archivos no realizada. Aunque el ZIP está disponible en el entorno de contenedor, las herramientas GitHub expuestas no admiten una ruta local/archivo como fuente: `create_blob` requiere el contenido completo como string y no puede leer el sistema de archivos del contenedor. No reconstruir ni truncar el `database.js` de 70.462 bytes.
- **Bloqueo operativo vigente:** falta un puente de transferencia de archivo desde el adjunto montado a GitHub (por ejemplo, una acción de carga de archivo binario o una sesión de repositorio con acceso al archivo). No declarar integración ni prueba real aprobadas. No desplegar.
- **Próximo paso:** transferir los archivos originales completos; incorporar los paths del parche al workflow existente sin eliminar la generación/publicación del lockfile; ejecutar `npm ci`, `node --check` y `node tests/database_path.test.js` en Actions; corregir fallos antes de cerrar.

## Persistencia SQLite — transferencia del parche (2026-12-24)
- El ZIP original fue recuperado de Library: 21.595 bytes; SHA-256 `fa019be619838a49fbcbf7662beb82c137634d7778c1a3fa3db894eea642adc3`; `unzip -t` PASS.
- Inventario verificado: 7 archivos. `database.js` ocupa 70.462 bytes; el paquete también contiene helper de rutas, dependencia `police_workflow.js`, prueba de persistencia, ejemplo de entorno, workflow y README.
- La prueba incluida crea un registro SQLite, cierra la conexión, instancia de nuevo `EmergencyDatabase` y comprueba que el registro persiste; también comprueba permisos y backup de migración.
- El workflow vigente de GitHub genera el lockfile, ejecuta `npm ci` y verifica Firebase Admin 13.x. El workflow incluido en el ZIP omite la generación/publicación del lockfile; debe integrarse por fusión de pasos, no reemplazarse directamente.
- **Bloqueo real:** las herramientas GitHub conectadas no ofrecen carga desde una ruta local del contenedor. `create_blob` requiere que el contenido completo se entregue como string/Base64 y no puede leer el archivo materializado. No se transfirió ni modificó ningún archivo del parche.
- No se ejecutó GitHub Actions ni se gastaron créditos en esta iteración. No se tocó `main` con código de aplicación y no se desplegó.
- Próximo paso: habilitar un puente de carga de archivos o una sesión Git con acceso al archivo local; después publicar los 7 archivos en rama de integración, fusionar correctamente el workflow y ejecutar las pruebas.


## SQLite — actualización de bloqueo (2026-12-24)
- Resuelto el bloqueo de ubicación de `server/ENVIRONMENT.example`: el archivo fue creado directamente por GitHub API en `dashboard/emergency-dashboard-master/server/ENVIRONMENT.example`, rama `integration/sqlite-persistence`, commit `d7f94ee8d829179c4f688cbd0176c5ffcca80436`.
- Lectura remota posterior confirmó los 625 bytes y blob SHA `ad3cb5bb0bc80bd0c25aba6c9618d585872dad3c`; contenido coincide con el archivo original del ZIP. No se añadieron secretos.
- El bloqueo de validación permanece: aún no se ejecutaron `npm ci`, `node --check` sobre el árbol integrado ni la prueba real `node tests/database_path.test.js` con `sqlite3`.
- El workflow requiere fusión cuidadosa: conservar generación/publicación del lockfile y verificación Firebase Admin 13.x, agregando solo los filtros/pasos de validación que correspondan. No lanzar Actions hasta revisar la configuración final.


## Estado CI SQLite — 2026-12-24
- Workflow actualizado en `integration/sqlite-persistence` (commit `1bfa6f17bbe0c549480a90cef77845e726c4faba`). Se preservan `npm install --package-lock-only`, `npm ci`, Firebase Admin 13.x y commit automático del lockfile; se agregan `node --check` y prueba de cierre/reapertura SQLite.
- Todavía no se ejecutó el workflow. No afirmar instalación, sintaxis o persistencia probadas hasta que exista un run completado.
- Antes de consumir créditos, queda revisar que los archivos publicados correspondan exactamente al ZIP original y resolver el duplicado `02_database.js` sin borrar nada a ciegas.


## Auditoría de integración SQLite — 2026-12-24
- Auditoría SHA completada: los seis archivos del ZIP distintos del workflow coinciden exactamente con sus blobs publicados. El README está correctamente ubicado como `01_README_SQLITE_PERSISTENCE.md`.
- `02_database.js` compartía exactamente el mismo blob SHA y tamaño con `database.js`; se retiró solo esa copia redundante en `integration/sqlite-persistence`. Se conserva `database.js` como fuente canónica. El árbol del paquete no muestra otro módulo de base de datos competidor.
- El workflow de GitHub es una fusión intencional, no una copia byte-a-byte del ZIP, para no perder la generación/publicación de lockfile, `npm ci` y la verificación Firebase Admin.
- Validación pendiente: aún no se ejecutaron GitHub Actions, `npm ci`, comprobaciones `node --check` ni la prueba SQLite de cierre/reapertura. No declarar pruebas aprobadas hasta completar el run.


## Resultado de validación SQLite — 2026-12-24
- [x] Bloqueo de prueba resuelto: la ejecución inicial #4 falló con `SQLITE_ERROR: no such table: main.auth_users` durante la inicialización del esquema.
- [x] En `database.js` se serializó la creación de `auth_users`, `auth_audit_logs` y sus índices; los errores ahora rechazan `authReady` y `schemaReady` en lugar de quedar como errores asíncronos no gestionados.
- [x] Ejecución #5 de GitHub Actions aprobada (run ID `51650054016`, commit `7504da5ea563553a425c54c85f00eb6560c1b106`). `npm ci`, comprobación Firebase Admin 13.x, los cuatro `node --check` y la prueba SQLite de cierre/reapertura pasaron.
- No hay bloqueo activo para la validación SQLite en esta rama. No se realizó despliegue ni modificación de `main`.


## Revisión previa a integración SQLite — 2026-12-24
- Comparación de refs informa `diverged`: rama integration 24 commits ahead y 2 behind main; merge-base `1b9b17c47faea96bfe4a06dc06ffef9d5a592767`.
- El árbol de main tiene el archivo adicional `ENVIRONMENT.example` en raíz (SHA `ad3cb5bb0bc80bd0c25aba6c9618d585872dad3c`); la rama no lo contiene. Debe preservarse al integrar. No confundirlo con `dashboard/emergency-dashboard-master/server/ENVIRONMENT.example`, que main tiene vacío y la rama completa con la plantilla del ZIP.
- `package.json` y `package-lock.json` coinciden exactamente entre refs; no hace falta modificar dependencias.
- No se detectaron colisiones de blobs en rutas de archivos compartidas en la comparación de árboles. Aún debe confirmarse el resultado de mergeabilidad del PR de borrador.
- No se ha fusionado ni modificado main. Mantener esta condición hasta revisión/aprobación explícita.


## Bloqueo de integración SQLite — PR #1 — 2026-12-24
- PR #1 creado en borrador: https://github.com/jorgefepa1996/S.O.S-PY-FINAL-2027/pull/1.
- GitHub devuelve `mergeable=false` y `mergeable_state=dirty`; por tanto no se autoriza la fusión.
- El endpoint de archivos del PR muestra los 10 archivos del diff, pero no expone directamente el detalle del conflicto. La comprobación de merge devuelve 404 mientras el PR no esté fusionado; no se usó ninguna acción de merge.
- Próximo paso: identificar con una operación de comparación/merge segura qué archivo(s) provocan el estado dirty. Cualquier resolución debe hacerse en `integration/sqlite-persistence` o una rama temporal derivada de main, nunca directamente en `main`.


## Auditoría final PR SQLite #1 — 2026-12-24
- **Hallazgo documental corregido:** los tres documentos fueron restaurados íntegramente desde el commit previo a la auditoría. La comparación actual muestra adiciones, sin eliminaciones de su historial.
- **Bloqueo alto — transacciones:** assignPoliceUnit, transitionPoliceAssignment y _createEmergencyEvidenceRecordWithinLimits abren transacciones BEGIN IMMEDIATE sobre la misma conexión; solo el flujo de evidencia tiene cola propia. Operaciones concurrentes de tipos distintos pueden solaparse y fallar/interferir. Se requiere una cola transaccional común.
- **Bloqueo alto — rutas:** prepareDatabaseDirectory comprueba con lstat solo el directorio padre inmediato y el archivo final; no recorre los componentes ancestrales. Un componente superior simbólico puede hacer que la validación aparente sea insuficiente. Se requiere validación por componentes y pruebas específicas.
- **Cobertura insuficiente:** el test cierra first.db directamente y no valida EmergencyDatabase.close(), que no devuelve una promesa ni propaga errores. No hay pruebas de concurrencia entre tipos de transacción, rutas con symlink ancestral, fallo de backup/migración ni restauración.
- **Integridad:** verifyIntegrity() bloquea por quick_check, pero las violaciones de claves foráneas solo se registran y el inicio continúa. La política de aceptación debe definirse y probarse antes de producción.
- **CI/dependencias:** run #5 aprobó instalación, sintaxis y persistencia básica; no ejecutó npm audit y muestra dependencias obsoletas/deprecadas. El workflow conserva contents: write porque publica lockfiles automáticamente; debe revisarse si esa capacidad sigue siendo necesaria y limitarse si no.
- PR #1 permanece abierto, en borrador y mergeable_state=clean; esto solo acredita ausencia de conflictos Git, no aprobación de seguridad. No se modifica main ni se despliega.


## Transacciones SQLite compartidas — actualización 2026-12-24
- Se publicó una cola FIFO común `_runSerializedTransaction` en `database.js` y se conectaron a ella las tres rutas transaccionales que usan `BEGIN IMMEDIATE` sobre la misma conexión: asignación policial, transición policial y evidencia con límites.
- Se agregó prueba de concurrencia en `tests/database_path.test.js`, con tres transacciones simultáneas y escenario de rollback/error seguido por una operación válida.
- **Estado de validación:** los cambios están publicados en la rama de integración, pero todavía no se ejecutó la prueba ni CI; por tanto no se declara corrección validada.
- No se modificó `main`, no se fusionó ni desplegó. PR #1 sigue en borrador.
- Próxima tarea: validar la cola y su prueba; luego corregir inspección de symlinks en todos los segmentos de la ruta. Ejecutar CI completo después de ambas correcciones.


## Rutas SQLite — estado de corrección — 2026-12-24
- Se modificó `database_path.js` para recorrer todos los componentes de la ruta desde la raíz usando `lstat`, en vez de comprobar solo el directorio padre inmediato.
- Se rechazan componentes ancestrales simbólicos/no-directorio, se crean directorios faltantes uno a uno y se revalidan después de su creación. El archivo de base existente también debe ser regular y no simbólico.
- Se agregaron pruebas para un enlace simbólico ancestral con dos niveles descendientes y para el archivo final enlazado.
- **Validación pendiente:** no declarar la prueba ni CI como aprobadas hasta obtener el resultado del workflow.
- Limitación real: persiste una ventana TOCTOU entre inspección y uso del path. Las APIs Node.js empleadas no proporcionan una cadena portable de operaciones `openat` relativas a descriptor que elimine esa carrera; el control es una defensa adicional, no una garantía contra sustitución concurrente.
- No se modificó `main`, no se fusionó ni desplegó. PR #1 sigue en borrador.


## Validación confirmada — GitHub Actions run #9 — 2026-12-24
- **SUCCESS:** https://github.com/jorgefepa1996/S.O.S-PY-FINAL-2027/actions/runs/51657376426 (head `01d32145483f194508d8554a1cefc07d1cf70905`).
- Pasaron instalación `npm ci`, comprobación de Firebase Admin 13.x, sintaxis JavaScript de los cuatro archivos y `node tests/database_path.test.js`.
- La prueba integrada incluye serialización de transacciones concurrentes, recuperación tras rollback, rechazo de symlink en un ancestro con descendientes y rechazo de symlink en el archivo SQLite final.
- No cubrió `npm audit`, la política de claves foráneas ni el método público `EmergencyDatabase.close()`; esos puntos siguen abiertos.
- Se mantiene la limitación TOCTOU entre `lstat` y uso del path. No es una protección atómica contra sustitución concurrente.
- PR #1 continúa abierto y en borrador. `main` no se modificó, no se fusionó ni se desplegó.


## Cierre público SQLite — 2026-12-24
- La implementación de EmergencyDatabase.close() y su prueba pública se actualizaron en integration/sqlite-persistence.
- El cierre ahora espera schemaReady y la cola de transacciones, evita aceptar nuevas transacciones serializadas durante el cierre y propaga el error de SQLite. Si el cierre falla, permite reintentar.
- La prueba incluye una transacción pendiente, cierre repetido, error de cierre simulado y reintento.
- Validación pendiente: los cambios aún requieren ejecución CI; no declarar PASS hasta revisar el resultado.
- Próximo paso: resolver política de claves foráneas; luego revisar permisos mínimos del workflow y ejecutar auditoría de dependencias.
- main permanece sin cambios; PR #1 sigue sin fusionar y no hay despliegue.


## Validación del cierre público — CI run #11 — 2026-12-24
- **SUCCESS:** https://github.com/jorgefepa1996/S.O.S-PY-FINAL-2027/actions/runs/51657785490.
- Pasaron npm ci, verificación Firebase Admin 13.x, comprobación de sintaxis y node tests/database_path.test.js.
- La prueba cubrió el método público close(): espera de transacción encolada, rechazo de nueva transacción durante el cierre, cierre repetido, propagación de error simulado, reintento y persistencia tras reabrir.
- No se ejecutó npm audit ni se cambió la política FK o los permisos del workflow; siguen pendientes.
- main permanece intacta; PR #1 continúa sin fusionar y no se desplegó.


## Validación definitiva close() — 2026-12-24
- Corrección adicional de prueba: run #13 falló porque assert.throws no captura una Promise rechazada. Se cambió a await assert.rejects; no fue un fallo de la implementación de cierre.
- **Run #14 SUCCESS:** https://github.com/jorgefepa1996/S.O.S-PY-FINAL-2027/actions/runs/51658112929 (commit 76239022142d423c55c68f5f572ba0511632e5db).
- Los pasos npm ci, Firebase Admin 13.x, sintaxis JavaScript y node tests/database_path.test.js terminaron correctamente.
- La prueba pública verificó cierre ordenado, cola pendiente, llamadas concurrentes, rechazo de nuevas transacciones, propagación del error simulado, reintento y persistencia tras reapertura.
- Nota de precisión: run #11 fue SUCCESS, pero no contenía la cobertura pública añadida después; la validación completa de close() es run #14.
- Pendientes: política FK, permisos mínimos del workflow y npm audit. main intacta; PR #1 no fusionado; no se desplegó.


## Política de claves foráneas — 2026-12-24
- **Decisión:** fail closed. Una o más violaciones devueltas por PRAGMA foreign_key_check bloquean la finalización de migraciones y el arranque de la aplicación mediante rechazo de schemaReady. La corrupción física detectada por quick_check ya tenía la misma política.
- No se corrigen ni eliminan filas automáticamente. El error incluye cantidad de violaciones y una muestra de tabla/rowid/tabla padre; se conserva foreignKeyViolations para diagnóstico e integrityCheckOk queda false.
- Test de arranque con DB heredada y FK huérfana aprobado; DB limpia también verificada.
- **CI run #18 SUCCESS:** https://github.com/jorgefepa1996/S.O.S-PY-FINAL-2027/actions/runs/51662049094 (commit 8240356adadd9a978ec6b3c52a440903106a4b99). Sintaxis, npm ci, Firebase Admin 13.x y prueba SQLite integradas PASS.
- **Consideración operativa:** las bases existentes con violaciones requerirán revisión y remediación controlada antes de reiniciar; no desplegar esta política sobre producción sin revisar primero sus datos y respaldos.
- Pendientes: revisar permisos mínimos del workflow y ejecutar npm audit. main intacta; PR #1 no fusionado; no se desplegó.


## Readiness de autenticación y esquema — validación final FK — 2026-12-24
- Hallazgo adicional durante la revisión de arranque: authReady se resolvía antes de ejecutar migraciones/verifyIntegrity. Aunque schemaReady fallaba ante FK huérfanas, un consumidor que solo esperara authReady podía interpretar prematuramente que el almacenamiento estaba listo.
- Corregido: authReady y schemaReady ahora se resuelven únicamente después de migraciones e integridad exitosas; ante error ambas se rechazan. Test cubre ambas promesas.
- **CI final run #20 SUCCESS:** https://github.com/jorgefepa1996/S.O.S-PY-FINAL-2027/actions/runs/51662226856 (commit 6f9bc6f928f7904b4ffc0913ab35bcc8cc44971e).
- Política fail-closed confirmada: toda violación FK bloquea readiness; no hay reparación automática.
- Próximos: workflow permissions y npm audit. main intacta; PR #1 abierto en borrador, sin merge ni despliegue.


## Permisos backend workflow — 2026-12-24
- Se identificó que contents: write era requerido solo por el paso automatizado que hacía commit y push del lockfile regenerado.
- Se retiró ese mecanismo de mutación. El workflow conserva instalación reproducible por npm ci, verificación Firebase Admin 13.x, sintaxis y pruebas SQLite.
- Permisos explícitos del job: contents: read. No requiere escritura de contenido ni push.
- **Validación pendiente:** run #21 está en cola. Si falla, corregir antes de avanzar a npm audit.
- Próxima tarea: npm audit una vez que la validación read-only pase.


## Bloqueo de seguridad de dependencias — 2026-12-24
- **Auditoría completa y omit-dev ejecutadas en CI run #23:** ambas informan 51 vulnerabilidades (2 críticas, 24 altas, 16 moderadas, 9 bajas). El paso de auditoría usa continue-on-error para que los tests funcionales sigan mostrando su resultado; no interpretar CI SUCCESS como auditoría limpia.
- Directas identificadas: `firebase-admin` (moderada), `react-scripts` (alta) y `sqlite3` (alta). Transitivas críticas: `tar` y `websocket-driver`.
- `--omit=dev` no reduce el resultado porque el manifiesto coloca herramientas frontend/build/test en `dependencies`; solo `@playwright/test` y `concurrently` aparecen en `devDependencies`.
- Las propuestas automáticas de fix incluyen saltos mayores (firebase-admin 14.7.0, sqlite3 6.0.1 y react-scripts); no aplicar `npm audit fix --force` sin migración y pruebas.
- Run #23: https://github.com/jorgefepa1996/S.O.S-PY-FINAL-2027/actions/runs/51662773274. GITHUB_TOKEN confirmado read-only en logs del run #22/#23.
- **Bloqueo vigente:** no aprobar merge ni desplegar hasta triage y remediación de las vulnerabilidades críticas/altas, y verificar clasificación runtime/dev. main permanece intacta; PR #1 sigue draft, sin merge ni despliegue.


## Triaje de dependencias — avance 2026-12-24
- **Corregido y validado:** vulnerabilidad crítica asociada a `websocket-driver` en la ruta SockJS. El lockfile anterior mantenía `sockjs/node_modules/websocket-driver@0.7.5` aunque existía `websocket-driver@0.8.3` en la raíz. Se aplicó override acotado y el lockfile ahora resuelve SockJS a 0.8.3.
- **Validación:** CI #28 SUCCESS con `npm ci` desde el lockfile comprometido, comprobación explícita de `SockJS websocket-driver 0.8.3`, Firebase Admin 13.x, sintaxis y test SQLite. Auditoría nueva: 1 critical, 23 high, 17 moderate, 9 low (50 total).
- **Bloqueo crítico restante:** `tar` vulnerable, dependiente de `sqlite3@5.1.7` y `node-gyp@8.4.1`. El fix sugerido por npm apunta a `sqlite3@6.0.1` (salto major); la ficha de npm marca node-sqlite3 como deprecated/unmaintained. No aplicar sin evaluar impacto/alternativas y ejecutar pruebas.
- **Bloqueo alto restante:** `react-scripts@5.0.1` y transitivas del toolchain CRA/webpack. No hay upgrade estable compatible indicado por audit; requiere migración planificada (p. ej. sustituir CRA) y pruebas build/dev.
- `npm audit --omit=dev` sigue devolviendo mismos totales porque muchas herramientas de build/test están declaradas actualmente bajo `dependencies`. No moverlas hasta comprobar usos y dependencias del servidor/build.
- No se ejecutó `npm audit fix --force`; no se tocó `main`, no se fusionó PR ni se desplegó.
- Próxima tarea atómica: resolver la cadena `sqlite3` → `node-gyp` → `tar` crítico, documentando compatibilidad Node y API SQLite.


## Bloqueo de remediación crítica `tar` — 2026-12-24
- El lockfile resuelve `tar@6.2.1` en las rutas `sqlite3@5.1.7` → `tar` y `sqlite3` → `node-gyp@8.4.1` → `make-fetch-happen@9.1.0` → `cacache@15.3.0` → `tar`.
- Las declaraciones upstream limitan ambas rutas a `tar ^6` (`sqlite3`: `^6.1.11`; `node-gyp`: `^6.1.2`). El fix propuesto por npm requiere `sqlite3@6.0.1`, salto major. La ficha npm marca node-sqlite3 como deprecated/unmaintained y advierte que los prebuilds publicados son para Node 20.17.0+; el proyecto declara `engines.node >=18.17`.
- No se aplicó un override `tar@7` fuera de esos rangos: antes hay que verificar que `node-gyp@8.4.1` y `sqlite3@5.1.7` mantienen compatibilidad real con esa API y probar los entornos Node admitidos. Tampoco se actualizó el driver porque no hay evidencia suficiente de soporte para el mínimo Node 18.17.
- **Bloqueo activo:** falta una ruta de remediación que elimine el advisory crítico sin degradar la matriz Node ni arriesgar la persistencia. Se requiere decidir entre elevar formalmente Node mínimo y validar sqlite3 6.x, o planificar la migración a un driver mantenido. Hasta entonces, no declarar audit limpia, no fusionar ni desplegar.
- Estado de esta iteración: solo investigación y documentación; `package.json` y `package-lock.json` permanecen sin cambios. `main` permanece intacta; PR #1 continúa abierto y en borrador.


## Estado de prueba aislada tar 7.x — 2026-12-24
- La prueba está aislada en `test/tar7-sqlite-node18-node22`; no hay cambios de dependencias en el PR.
- Actions run `51665508998` está en curso; no se han confirmado todavía los resultados de Node 18 y 22.
- Dos intentos previos fallaron por defectos del workflow de prueba (JSON temporal con escape incorrecto y validación de módulos antes de `npm ci`); ambos se corrigieron en commits posteriores de la rama de prueba. Esos fallos no prueban incompatibilidad de tar ni de SQLite.
- **Bloqueo de seguridad independiente:** `tar` 7.x no es candidato de remediación final porque la cadena de advisories vigente incluye correcciones disponibles solo en `tar` 8.0.2+. El salto a `node-gyp@13.2.0` requiere revisar el mínimo Node; el changelog indica una nueva matriz de engines que excluye Node 18. No promover ningún override hasta tener ruta que preserve los runtimes soportados y deje `npm audit` en cero.


## Resultado prueba aislada tar 7.x y bloqueo de ruta segura — 2026-12-24
- **Prueba técnica PASS:** Actions run `51665508998` completó SUCCESS ambas matrices: Node 18.20.8 y Node 22.24.0. En ambas, `sqlite3@5.1.7` se compiló desde fuente, `node-gyp@8.4.1` y las rutas de dependencia de SQLite/node-gyp resolvieron `tar@7.5.24`, y pasaron el SQL smoke test y `node tests/database_path.test.js`.
- La prueba permanece en la rama independiente `test/tar7-sqlite-node18-node22`, commit `497956ff103102203bd33794408305b57cac9e27`. No se incorporó override ni modificación de package.json/package-lock.json al PR.
- **Decisión de seguridad:** tar 7.x queda descartado como remediación final; la compatibilidad de build no elimina advisories de seguridad que requieren tar 8.0.2+. La vulnerabilidad crítica sigue abierta y no se declara auditoría limpia.
- **Nuevo bloqueo de compatibilidad real:** npm emitió EBADENGINE en la instalación aislada. En Node 18 se observaron paquetes Firebase/Playwright que exigen Node >=20 y @firebase/util >=24.12; en Node 22 persiste el requisito >=24.12 de @firebase/util. npm no detuvo la instalación, por lo que el PASS de SQLite no valida toda la aplicación ni demuestra que el lockfile actual respete `engines.node >=18.17` o Node 22.
- **Siguiente investigación obligatoria:** identificar qué dependencias aportan esos engines y si son runtime, build o test; evaluar una alternativa SQLite mantenida que no dependa de la cadena vulnerable `node-gyp/tar`, o una arquitectura de instalación compatible con ambos Node. Validar las APIs y datos existentes antes de migrar.
- No modificar dependencias hasta disponer de una opción que pase instalación estricta, build, pruebas completas de persistencia y `npm audit` con cero vulnerabilidades. main permanece intacta; PR #1 sigue abierto en borrador, sin merge ni despliegue.


## Decisión de candidato para sustituir sqlite3 — 2026-12-24
- **Candidato seleccionado para prueba, no para adopción todavía:** `libsql@0.5.29` usando un archivo local. El paquete se presenta como fork SQLite, compatible con la API better-sqlite3 y con API Promise opcional; su paquete publica `engines.node >=10`, usa N-API y declara solo `@neon-rs/load` y `detect-libc` como dependencias directas. La ruta evita la cadena actual `sqlite3 → node-gyp → make-fetch-happen → cacache → tar` en su diseño declarado.
- **Alternativas descartadas para esta restricción:** `node:sqlite` (Node >=22.5, no Node18); `better-sqlite3` moderno (la línea 12 requiere Node20+, línea 13 Node22+); `sql.js` / SQLite WASM (modelo en memoria/import-export; el proyecto oficial de SQLite WASM limita Node a memoria sin persistencia).
- **Trabajo técnico pendiente:** el backend actual usa la API callback de `sqlite3`; `libsql` no es drop-in. Hace falta un adaptador/refactor con validación de callbacks, metadatos `lastID/changes`, transacciones, FIFO, `VACUUM INTO`, cierre, integridad, readiness y pruebas de datos existentes.
- **Próxima acción:** prueba aislada en Node 18.20.8 y Node 22 que instale el paquete, confirme binding N-API real, abra archivo en disco y ejecute persistencia, concurrencia, rollback, backup/reapertura, suite existente y `npm audit` completo y de producción. Si falla alguna validación, no migrar.
- **Advertencia de seguridad runtime:** Node 18 está EOL desde 2025-04-30 y ya no recibe parches. La compatibilidad solicitada puede comprobarse, pero Node 18 no debe considerarse destino de producción seguro; producción debe correr Node 22 LTS o superior.
- No se modificó el driver, `package.json` ni lockfile. PR #1 sigue draft y sin merge; `main` sigue intacta.


## Evidencia pendiente — cierre público SQLite (2026-12-25)
- El código de `EmergencyDatabase.close()` y sus pruebas de error/reintento están presentes en `integration/sqlite-persistence`.
- El commit corregido `47c3cf0ddc6323d2a34aaa2b57987b0f5f383aff` no tiene check-runs ni statuses asociados (consulta GitHub: `total_count=0`; estado `pending`).
- Un run anterior falló (`51657958356`) y otro anterior fue exitoso (`51657785490`), pero no validan el commit corregido. Mantener la validación como pendiente hasta ejecutar CI en el SHA corregido.


## Ejecución CI pendiente — 2026-12-26
- Run `51890542906` disparado para revalidar SQLite, commit `ae9e22ae46095c71694352966082e69bcc99fc04`.
- Último estado observado: `queued`; aún no existe resultado de `npm ci` ni de cierre/reapertura/persistencia. No declarar PASS.
- No se avanzó a la remediación `tar`: queda condicionada al resultado de este workflow y a revisar cualquier fallo.


## Estado tras CI SQLite — 2026-12-26
- **Cerrada la validación funcional SQLite:** run 51890542906 SUCCESS en `ae9e22ae46095c71694352966082e69bcc99fc04`. La prueba confirmó persistencia real de un registro después de cerrar la primera instancia y reabrir la base desde una segunda instancia; también pasaron pruebas de cola transaccional, cierre público/reintento, rutas simbólicas y fail-closed ante FK huérfana.
- **No significa auditoría limpia:** `npm audit` completo y `--omit=dev` reportaron ambos 50 vulnerabilidades: 1 crítica, 23 altas, 17 moderadas y 9 bajas. `tar@6.2.1` aparece como crítico (rango afectado hasta 8.0.1); npm propone como fix elevar `sqlite3` a `6.0.1` mediante salto major. No se aplicó ninguna actualización.
- El workflow finalizó SUCCESS porque los pasos de audit usan `continue-on-error`; el resultado funcional no debe interpretarse como aprobación de seguridad.
- Advertencia de engines: `@firebase/util@1.15.4` requiere Node `>=24.12.0`, pero CI corre Node 22.24.0; npm emitió EBADENGINE sin detener instalación. La compatibilidad global de dependencias sigue sin resolverse.
- **Bloqueo de seguridad vigente:** no aprobar merge ni desplegar hasta investigar y remediar `tar` y el resto de vulnerabilidades críticas/altas, resolver engines Node y volver a ejecutar auditoría y pruebas. `main` intacta; PR #1 sigue en borrador.


## Triaje crítico tar — decisión técnica 2026-12-26
- [x] Revisado el log de `npm audit --json` del run 51890542906 y el lockfile real: existe una única instalación física `node_modules/tar@6.2.1`; todas las rutas siguientes convergen en ella: (1) `sqlite3@5.1.7 -> tar ^6.1.11`; (2) `sqlite3@5.1.7 -> node-gyp@8.4.1 -> tar ^6.1.2`; (3) `sqlite3 -> node-gyp@8.4.1 -> make-fetch-happen@9.1.0 -> cacache@15.3.0 -> tar ^6.0.2`.
- [x] Confirmados los 25 avisos que npm agrega para tar: GHSA-34x7-hfp2-rc4v, GHSA-8qq5-rm4j-mr97, GHSA-83g3-92jg-28cx, GHSA-qffp-2rhf-9h96, GHSA-9ppj-qmqm-q256, GHSA-r6q2-hw4h-h46w, GHSA-vmf3-w455-68vh, GHSA-w8wr-v893-vjvp, GHSA-23hp-3jrh-7fpw (CRÍTICO), GHSA-8x88-c5mf-7j5w, GHSA-gvwx-54wh-qm9j, GHSA-r292-9mhp-454m, GHSA-mhqm-9wj8-w7r4, GHSA-hqgx-p3r3-2cfg, GHSA-gvrf-jx37-rjv5, GHSA-wpwg-r92p-fjjh, GHSA-qv2w-fc3h-pm27, GHSA-mpg7-vg3p-wc3m, GHSA-ffhw-4r4q-5cwv, GHSA-7c32-79xj-j3jp, GHSA-xm6h-2993-3ch9, GHSA-9hmx-4f52-v64x, GHSA-5qxq-cgm8-6j7r, GHSA-343g-5v7x-x325 y GHSA-9239-v992-p74f. El advisory crítico GHSA-23hp-3jrh-7fpw afecta `<=7.5.18` y su parche mínimo es 7.5.19; otros avisos de la misma familia afectan versiones hasta 8.0.1, por lo que el umbral global que reporta audit exige tar >=8.0.2.
- [x] Comparado `sqlite3@6.0.1`: declara Node `>=20.17.0`, usa `node-gyp@12.x` opcional y declara `tar ^7.5.10`. El repositorio node-sqlite3 está archivado desde 2026-07-01 y npm lo marca deprecated/unmaintained. Por tanto, el salto major no resuelve todos los avisos de tar: su rango permite 7.x, mientras hay advisories que requieren 8.0.2+. Forzar tar 8.x sería override fuera del rango declarado y tar 8 exige Node >=22 y contiene cambios de API; no se aprueba ese override.
- [x] Comparado `libsql@0.5.29` local: API orientada a better-sqlite3 con opción Promise; dos dependencias directas (`@neon-rs/load`, `detect-libc`) y bindings opcionales por plataforma; su árbol declarado evita `sqlite3/node-gyp/make-fetch-happen/cacache/tar`. El paquete no declara un engines.node explícito; no asumir compatibilidad de runtime hasta probar Node 22 y 24 y las plataformas de despliegue.
- [x] Medido el impacto del adaptador: `database.js` tiene ~73 KB y usa callbacks `run` (70), `all` (24), `get` (19), `configure('busyTimeout')` y `close`; depende de `lastID`, `changes`, transacciones FIFO, `VACUUM INTO`, PRAGMA de integridad, readiness y cierre/reintento. libsql no es drop-in; una migración exige adaptador/refactor y pruebas específicas.
- [x] Detectada restricción de runtime adicional: el lockfile contiene `@firebase/util@1.15.4` con `engines.node >=24.12.0` (anidado bajo `@firebase/database-types`), aunque otra copia `1.15.3` requiere Node >=20.0. El workflow Node 22 emite EBADENGINE; el manifiesto raíz aún dice >=18.17. La matriz de Node debe resolverse antes de certificar producción.
- **Decisión:** no actualizar `sqlite3` a 6.0.1 ni forzar `tar` 8.x. Mantener el driver y lockfile actuales sin cambios hasta completar una prueba aislada de `libsql@0.5.29` en Node 22 y 24.12+, con archivo local real, binding nativo, API adapter, concurrencia/rollback, backups, integridad, cierre/reapertura y suite funcional. Ejecutar `npm audit` completo y `--omit=dev` en ese entorno aislado.
- [ ] Próxima tarea atómica: crear el arnés/branch aislado de compatibilidad libsql (sin cambiar el driver, package.json ni package-lock del PR). Si falla, registrar el motivo y reevaluar; si pasa, diseñar el adaptador antes de migrar datos.
- No se modificaron dependencias, lockfile ni código funcional. `main` sigue intacta y PR #1 sigue draft/no merge.


### Rectificación y comparación adicional del triaje tar — 2026-12-26
- La metadata publicada de `libsql@0.5.29` no declara un campo `engines.node`; la nota anterior de `engines >=10` no debe tratarse como garantía oficial. La compatibilidad debe medirse en CI por runtime y plataforma.
- `node-gyp@13.2.0` ya documenta `tar@8.0.2`, pero su matriz de engines es `^22.22.2 || ^24.15.0 || >=26.0.0`. Esto demuestra que existe una línea upstream que consume tar 8.0.2, pero no es una solución drop-in para `sqlite3@6.0.1`, que declara `node-gyp@12.x` opcional/peer. Forzar node-gyp 13.x requeriría override fuera del contrato declarado y además el driver node-sqlite3 está archivado/deprecated. No se recomienda esa combinación.
- `tar@8.2.1` es la versión publicada más reciente observada al 2026-12-26; la rama 8 requiere Node >=22 y cambia API respecto a 7 (incluye eliminación de callbacks y comandos/streams diferentes). No debe forzarse dentro de las dependencias actuales que declaran rangos 6.x o 7.x.
- Alcance: el triaje cubre el lockfile y los siete archivos SQLite actualmente presentes en `dashboard/emergency-dashboard-master` de la rama de integración; no certifica todavía el árbol completo del dashboard/backend, que debe reauditarse después de la importación integral.


## Contrato real libsql — 2026-12-26
- La prueba básica libsql en Node 22.24.0 y 24.12.0 fue SUCCESS y ambos npm audit temporales informaron 0 vulnerabilidades; logs verificados.
- El nuevo adaptador es un shim de CI y NO es apto para producción. Emula callback de sqlite3 sobre API síncrona de libsql; requiere validación con la suite real y pruebas adicionales antes de considerarlo.
- Puntos de riesgo que la suite existente debe confirmar: `VACUUM INTO ?` con parámetros, `lastID/changes`, semántica de callback/contexto, PRAGMA busy_timeout, FIFO, rollback, cierre fallido/reintento y FK.
- No se cambia el driver ni lockfile de integración. Si el contrato falla, corregir el shim o descartar libsql; nunca ocultar fallos con skip ni adaptar la aplicación a una prueba falsa.
- La auditoría 0 del workspace libsql no representa auditoría completa del dashboard/backend.

- Run `51892602190` todavía no ha terminado: Node 24.12.0 en configuración y Node 22.24.0 en cola al último sondeo. No hay aún resultado de contrato backend con libsql.

- El primer run de contrato `51892602190` falló en ambos Node por diferencia concreta: libsql añade propiedad `_metadata` a los objetos de fila, mientras que sqlite3 devuelve solo columnas. Se corrigió el adaptador de CI para normalizar la salida. La suite no ha pasado aún; quedan por verificar backups, lastID/changes, FIFO y cierre.

- Resultado parcial de run `51892667095`: Node 24.12.0 PASS para suite backend y auditoría temporal (0 vulnerabilidades full/production). Node 22.24.0 aún instala la dependencia; hasta que termine no se declara matriz completa.


## Estado tras cierre del contrato extendido — 2026-12-26
- [x] Node 22.24.0 y Node 24.12.0 pasan el contrato backend aislado en run `51892667095`.
- [x] Run `51893387413` pasa en ambos runtimes: suite `database_path.test.js`, prueba extendida de metadatos, COMMIT/ROLLBACK, backup `VACUUM INTO`, restauración e integridad; audit temporal full y production 0/0.
- [!] El adaptador sigue siendo exclusivamente de CI. No es driver de producción ni evidencia de que el dashboard/backend completo esté integrado.
- [!] Primer fallo extendido detectó incompatibilidad real de metadatos (`changes`); se corrigió el shim para usar `result.changes`, y la prueba volvió a ejecutarse con éxito. No se cambió la aplicación ni se alteraron aserciones.
- [!] El servidor del ZIP fuente original no debe importarse como servidor activo: presenta CORS universal y no exige autenticación completa en los canales/socket. Usar como fuente la versión endurecida del ZIP unificado, sometiéndola a revisión y pruebas tras la importación.
- [!] Bloqueo de transferencia de esta sesión: no hay acción disponible que transfiera automáticamente el contenido binario de ZIP local al repositorio GitHub; el contenedor no dispone de conectividad Git ni credenciales CLI. Se pueden escribir documentos y archivos UTF-8 mediante el conector, pero no materializar un árbol de cientos de archivos binarios directamente desde el ZIP. No afirmar importación remota.
- [!] Bloqueo de activación institucional policial: falta el hostname HTTPS oficial que debe provisionarse como `POLICE_API_BASE_URL` y `POLICE_API_ALLOWED_HOSTS`; no inventar host ni enviar tokens Firebase a servidores no aprobados.
- [!] Bloqueo de despliegue: no declarar el piloto listo hasta importar el servidor endurecido, verificar RBAC/Firebase/Socket.IO, revisar dependencias y CORS/HTTPS, ejecutar CI integral y validar las tres aplicaciones en entorno controlado.
- Fecha objetivo de piloto 15-01-2027: se mantiene como objetivo de planificación, no como compromiso garantizado. Prioridad inmediata: superar el bloqueo de importación y obtener un árbol único con evidencia de build/test.


## Transferencia de importación — vía automatizada preparada — 2026-12-26
- La limitación de transferencia binaria quedó resuelta operativamente con un paquete saneado y un workflow de importación en la rama `integration/sospy-unified-import`; no se afirma que los archivos ya estén en el árbol remoto.
- Paquete: `SOSPY_IMPORT_PACKAGE_2026-12-26.zip`, 7.220.691 bytes, SHA-256 `3ee16f9f770ca376eb4bf2b997dea4e1e263e82ded62dc809b480c2b338caf0c`.
- Única acción pendiente del propietario: subir el ZIP con ese nombre a la carpeta `imports/` de la rama `integration/sospy-unified-import`. No subir a `main`, no renombrar.
- El workflow verifica hash, rutas y archivos protegidos; importa solo archivos nuevos, registra colisiones sin sobrescribir, elimina el ZIP y ejecuta validaciones antes de hacer commit en la misma rama.
- El importador fue probado localmente con 204 archivos y un archivo protegido preexistente; PASS. El workflow remoto aún no se ejecutó porque requiere el ZIP cargado en GitHub.
- Bloqueos institucionales siguen vigentes: hostname HTTPS oficial para app policial; configuración Firebase/identificadores nativos y builds de plataforma; CI integral del backend y revisión de cualquier colisión.


- Las ejecuciones `51893739931` y `51893783788` fallaron al comprobar que aún no existía el ZIP en `imports/`; el log confirma ese motivo. El disparador se restringió al archivo ZIP exacto y se añadieron Node 24.12.0 y pruebas Flutter policiales. No se modificó el código de producto ni se importaron archivos en esos runs.


## Bloqueo activo — revalidación TypeScript/importación (2026-12-26)
- El run `51895970935` falló en TypeScript: incompatibilidad entre `date-fns@4.4.0` y `typescript@4.9.5`; además el label de Recharts usaba propiedades `type` y `percentage` que no existen en `PieLabelRenderProps`.
- Se publicaron correcciones en `scripts/import-sospy-source.py` y `.github/workflows/import-sospy-source.yml` en `integration/sospy-unified-import`. El importador fija `date-fns@2.30.0` y ajusta el label; el workflow regenera lockfile, ejecuta `npm ci`, suite backend y build del dashboard.
- **Pendiente de evidencia:** el workflow actualizado aún no tiene un run asociado. Debe iniciarse desde GitHub Actions con `workflow_dispatch` en la rama `integration/sospy-unified-import`. No declarar corrección validada, importación guardada ni Flutter PASS antes del resultado.
- La auditoría de dependencias del dashboard continúa registrando 50 vulnerabilidades (1 crítica, 23 altas, 17 moderadas, 9 bajas) en el último `npm ci`; esta tarea no remedia esas vulnerabilidades.
- `main` no se modificó.


## Resultado de importación y validación — 2026-12-26
- [x] Se resolvió la incompatibilidad TypeScript detectada en `date-fns`/Recharts. `date-fns` quedó fijado en `2.30.0`; TypeScript PASS y build de producción PASS.
- [x] CI `51897187303` SUCCESS: backend y SQLite PASS, dashboard build PASS, app policial Flutter PASS.
- [x] Importación remota completada en `integration/sospy-unified-import`: 201 archivos nuevos, 1 colisión preservada, 0 rechazados. `main` no fue modificada.
- [!] Colisión pendiente de revisión: `dashboard/emergency-dashboard-master/server/ENVIRONMENT.example`. La versión existente se preservó y no se sobrescribió.
- [!] El build reporta advertencias ESLint preexistentes; se ejecutó con `CI=false` para permitir finalizar el bundle, manteniendo visibles las advertencias. No equivale a lint limpio.
- [!] Auditoría de dependencias sigue con 50 vulnerabilidades: 1 crítica, 23 altas, 17 moderadas y 9 bajas. No aprobar producción ni despliegue.
- [!] Para habilitar la app policial en un entorno institucional real siguen pendientes hostname HTTPS oficial (`POLICE_API_BASE_URL` / `POLICE_API_ALLOWED_HOSTS`), Firebase institucional y configuración nativa de plataforma. No inventar valores.


## Estado vigente tras importación unificada — 2026-12-26
La importación del dashboard/backend y del scaffold de la app policial ya está realizada en `integration/sospy-unified-import`; no confundir las notas históricas anteriores que describen el estado previo a la importación. CI principal `51897187303` SUCCESS: backend tests, TypeScript, dashboard build (con warnings ESLint), Flutter `pub get` y 4 pruebas policiales PASS.

### Bloqueos que siguen vigentes
- **Seguridad de dependencias:** auditoría anterior reportó 50 vulnerabilidades (1 crítica, 23 altas, 17 moderadas, 9 bajas). No están resueltas por el hecho de que el workflow haya terminado SUCCESS.
- **Dashboard:** build termina correctamente con warnings ESLint heredados; no se ha acreditado lint limpio.
- **App policial:** scaffold importado y 4 tests aprobados; falta build nativo/APK y prueba en dispositivo. No declarar app operativa.
- **Configuración institucional:** falta hostname HTTPS confiable/allowlist para el envío seguro de Firebase ID tokens y configuración Firebase policial oficial. No usar cuentas reales ni enviar tokens a hosts arbitrarios.
- **App ciudadana:** falta completar/confirmar configuración multiplataforma oficial y validar build instalable en dispositivo; las pruebas unitarias no prueban el flujo SOS físico completo.
- **Integración de sistema:** falta prueba end-to-end realista y controlada de alerta, recepción, asignación, aceptación, escalamiento, resolución, persistencia y auditoría.
- **Operación:** no hay despliegue institucional autorizado ni prueba piloto; no afirmar disponibilidad para emergencias reales.

### Colisión `server/ENVIRONMENT.example` — resuelta por comparación
- Comparadas la versión de la rama y la del ZIP `SOSPY_PRODUCTO_UNICO_2026-12-24(2).zip`: las 11 variables y valores son iguales. La versión de rama agrega una nota sobre volumen persistente.
- No se reemplazó el archivo ni se alteraron valores. No hay claves de entorno faltantes en esta comparación.


## App policial — bloqueos vigentes y límites verificados (2026-12-26)
- **Build instalable:** faltan estructura nativa Android/iOS completa y `pubspec.lock` propio; README lo declara explícitamente. No se ha validado APK/IPA.
- **Identificadores institucionales:** package ID Android y bundle ID iOS no están confirmados. No generar release con IDs inventados.
- **Firebase institucional:** falta configuración oficial de Firebase para app policial (Auth/FCM y archivos nativos). No fabricar `firebase_options.dart`, `google-services.json` ni `GoogleService-Info.plist`.
- **Destino backend:** falta hostname HTTPS institucional aprobado y allowlist de producción; el cliente correctamente falla cerrado sin esos valores.
- **Contrato backend:** antes de afirmar integración hay que cotejar rutas y eventos usados por la app con implementaciones y permisos reales del backend.
- **iOS background:** el callback actual no implementa seguimiento continuo; no declarar paridad con Android.
- Estos bloqueos no impiden desarrollar y probar lógica independiente en Dart con dependencias inyectadas y datos ficticios. No usar cuentas, tokens, ubicaciones ni emergencias reales en pruebas.


## Cola offline policial — validación pendiente (2026-12-26)
- La implementación y pruebas fueron publicadas en la rama de integración; falta ejecución del runner Flutter para confirmar compatibilidad con la versión SDK/dependencias del repositorio.
- La cola heredada sin UID/servidor se deja intencionalmente sin leer ni reenviar para evitar atribuir acciones antiguas a otra sesión. No se migra automáticamente.
- Las pruebas usan almacenamiento en memoria; no sustituyen pruebas de plugin `flutter_secure_storage` en dispositivos Android/iOS.

- **CI pendiente:** run `51903323073` falló en `scripts/verify-police-scaffold.sh` porque el inventario fijo esperaba 12 archivos. Se corrigió el verificador en el branch de integración (13 archivos incluyendo la nueva suite), pero todavía no hay un run posterior que demuestre PASS de Flutter/tests.


## Límites externos para desarrollo app policial — 2026-12-26
- La lógica interna de sesión, cliente REST, cola offline y ciclo de recursos puede seguir desarrollándose con dependencias inyectables y contratos ya presentes.
- No se puede activar autenticación real ni generar una app policial instalable para uso institucional sin configuración Firebase policial oficial, identificadores Android/iOS aprobados y hostname HTTPS institucional autorizado.
- Estos datos no se inventarán. Su ausencia no justifica detener el desarrollo de componentes independientes ni habilita enviar tokens a servidores no autorizados.


## Sesión policial — estado de implementación — 2026-12-26
- La app ahora centraliza login, cierre de sesión, UID y Firebase ID token mediante `PoliceSession`.
- El acceso sigue condicionado a la provisión de Firebase institucional y al hostname HTTPS autorizado; no se han creado valores de configuración ficticios.
- La reacción automática a cambios de identidad mientras la pantalla operativa está abierta queda en desarrollo; el cambio de agente desde la pantalla de acceso ya cierra la sesión anterior explícitamente.


## Ciclo de sesión policial — validación pendiente (2026-12-26)
- Implementada la invalidación automática de recursos al cambiar/cerrar sesión: Socket.IO, timers, cola offline del UID anterior, datos de pantalla y seguimiento Android.
- El servicio Android comprueba el UID autenticado antes de cada envío; el servicio se detiene si la identidad cambia.
- Aún no se ha ejecutado validación integral en runner ni en dispositivo Android. No declarar probado el comportamiento ante cambios de sesión durante una solicitud HTTP o durante suspensión/reanudación del sistema.

## Ciclo de identidad policial — endurecimiento adicional (2026-12-26)
- Se corrigió el ciclo de vida de la escucha `PoliceSession.changes`: la pantalla operativa la registra al iniciar y la cancela al destruirse.
- Las invalidaciones ahora se encolan secuencialmente. La pantalla no reactiva recursos de una transición que haya quedado obsoleta por un cambio de UID posterior.
- El servicio Android cancela su escucha Firebase cuando termina por cambio de identidad, orden de parada o respuesta 401/403.
- **Validación pendiente:** no se ejecutaron pruebas ni CI en esta iteración. No declarar este endurecimiento como compilado o probado hasta la validación integral.

## Aislamiento de operaciones policiales por identidad — 2026-12-26
- El registro FCM, las cargas REST, la captura/cola GPS y el inicio del seguimiento Android ahora conservan y comprueban el UID de la operación para evitar aplicar respuestas tardías a otro agente.
- La ubicación se encola bajo el UID/servidor capturado al comenzar la captura; si cambia la sesión durante permisos o GPS, la operación se descarta.
- **Validación pendiente:** estos cambios no se han compilado ni ejecutado en CI en esta iteración. Deben cubrirse en la validación integral final.

## Callbacks Socket.IO y estado de seguimiento — 2026-12-26
- Los callbacks de Socket.IO ahora ignoran eventos de sockets sustituidos o cuyo UID ya no coincide con la sesión autenticada.
- La lectura asíncrona del estado del servicio de seguimiento no puede actualizar la pantalla después de un cambio de identidad.
- No se ejecutó compilación ni CI en esta iteración; la validación integral sigue pendiente.

## Reautenticación durante invalidación — 2026-12-26
- Se corrigió la carrera en la que un login nuevo podía llegar mientras la limpieza anterior aún estaba activa: la activación operativa queda en cola y se aplica cuando termina la invalidación.
- No se ejecutaron pruebas ni compilación; el comportamiento sigue pendiente de validación integral.

## Retención de cola offline policial — 2026-12-26
- Se retiró la eliminación automática de la cola del agente durante logout/cambio de identidad: las acciones pendientes no deben desaparecer sin confirmación.
- El almacenamiento continúa particionado por UID y origen HTTPS; otro agente no puede procesar esos registros mediante el ámbito de su propia sesión.
- Falta definir con la institución una política de retención/expiración/depuración de registros pendientes. No se migran acciones entre agentes.
- No se ha validado todavía la persistencia en dispositivos reales ni la idempotencia de los endpoints de producción.

## Notificaciones FCM durante transición de identidad — 2026-12-26
- Los listeners FCM ahora evitan recargar asignaciones o mostrar avisos si no existe una sesión activa o si la pantalla está invalidando la identidad anterior.
- No se ha probado con un proyecto Firebase institucional real; la configuración y entrega FCM siguen dependiendo de credenciales/servidor institucionales autorizados.

## Integridad de cola offline policial — 2026-12-26
- Se reemplazó el comportamiento que interpretaba JSON corrupto o registros de ámbito discordante como una cola vacía. Ahora se bloquea el acceso y se conserva el contenido sin sobrescribirlo.
- La pantalla informa que requiere revisión; no despacha acciones si no pudo leer correctamente la cola.
- Si falla el guardado local de una nueva acción, la aplicación informa que no se envió al servidor.
- Pendiente: procedimiento institucional de recuperación, retención y depuración auditada; pruebas reales del almacenamiento seguro e idempotencia backend.

## Renovación de token Firebase — 2026-12-26
- El servicio de sesión comprueba que el UID autenticado siga siendo el mismo después de obtener el ID token; si cambió, no entrega el token al llamador.
- Pendiente validar con Firebase institucional real y escenarios concurrentes en la etapa integral; no se han ejecutado pruebas en esta iteración.

## Confirmación de acciones policiales — 2026-12-26
- La pantalla distingue entre acción aceptada, pendiente de sincronización, sincronización no confirmada y rechazo del servidor. No declara éxito basándose únicamente en que la cola haya quedado vacía.
- Pendiente validar las respuestas y semántica exactas de los endpoints del backend institucional; no se ejecutaron pruebas en esta iteración.

## Logout de app policial — 2026-12-26
- El botón de logout ya no borra la cola offline ni repite limpieza/navegación por fuera del ciclo central de sesión.
- El contador de pendientes contempla el estado sin sesión para evitar llamar a `requireUid` durante logout.
- Pendiente comprobar la navegación y persistencia en dispositivo real; no se ejecutaron pruebas en esta iteración.

## Identidad visible S.O.S-PY — 2026-12-26
- La app policial y los títulos de notificación Android muestran S.O.S-PY y su identificación institucional 911 · Policía Nacional del Paraguay.
- Esto es una actualización textual de marca, no un logotipo oficial aprobado ni un paquete visual institucional definitivo. La identidad gráfica completa y su validación quedan pendientes.


## S.O.S-PY — límites actuales de búsquedas de identidad e IA (2026-12-26)
- La política nueva de búsqueda autorizada está publicada en la rama de integración, pero su prueba aún no se ejecutó.
- No existe evidencia de una ruta de API que consuma todavía esta política; el módulo no realiza consultas biométricas ni obtiene ubicaciones.
- La institución debe proporcionar los permisos efectivos, el mecanismo verificable de referencia de autorización, los contratos de integración y las fuentes concretas. La referencia de autorización que entrega una solicitud no debe considerarse válida por sí sola: el backend deberá verificarla contra el sistema institucional competente.
- Los conectores de cámaras, audio y telecomunicaciones no están conectados. No activar remotamente cámaras/micrófonos ni realizar escucha continua; el módulo actual rechaza la activación de sensores como efecto de una autorización de búsqueda.
- El enrolamiento facial con prueba de vida y la plantilla vocal siguen siendo requisitos del producto, pero no se consideran implementados por esta política.
- La búsqueda debe ser dirigida a un expediente/sujeto concreto, con permisos, finalidad, vigencia, fuentes autorizadas, auditoría y revisión humana. No habilitar identificación masiva o vigilancia indiscriminada.


## S.O.S-PY — app ciudadana (actualización 2026-12-26)
- El código remoto contiene `lib/firebase_options.dart` y `android/app/google-services.json` asociados al proyecto Firebase `sos-py-final-2027`; esto no prueba conectividad real ni compilación.
- La configuración Firebase iOS no está presente en `ios/Runner`; el Bundle Identifier iOS y el registro de esa plataforma deben confirmarse antes de declarar iOS operativo.
- Se detectó PIN por defecto `1234` y controles de cuatro dígitos. En la rama de integración ya se eliminó el fallback, se rechazan PIN heredados que no tengan seis dígitos y se exige seis dígitos al guardar/confirmar. Se añadió `test/services/security_pin_storage_test.dart`; queda pendiente ejecutar la prueba y validar el flujo en dispositivo.
- La app no se considera lista para emergencias reales hasta validar activación SOS, entrega/confirmación del servidor, ubicación, permisos, persistencia offline, recuperación de sesión y compilación/instalación en dispositivos.

- Corrección realizada en la rama de integración: los archivos `storage_service.dart` y `security_code_screen.dart` contenían fragmentos duplicados/corruptos después del cierre de clase. Se eliminaron esas colas y se verificó por lectura remota que cada archivo termina correctamente. La suite Flutter aún no se ejecutó; validar al cierre del componente.
- Riesgo funcional detectado para la siguiente tarea: `emitReliable` persiste y emite la alerta, pero su retorno actual no demuestra recepción del servidor. La UI debe esperar `emergency_received_ack` antes de mostrar confirmación de entrega o emitir vibración de éxito.


## App ciudadana — estado de validación Android (2026-12-26)

- El run `51922547392` terminó FAILURE: `flutter analyze` y `flutter test` fueron SUCCESS; `Build Android debug APK` falló en Gradle Kotlin DSL por tres APIs obsoletas al usar AGP 9.1.1. No fue un fallo de Dart ni de los tests.
- Se publicó una corrección del toolchain en `integration/sospy-unified-import`: AGP 8.13.2, Gradle 8.14.3, Kotlin 2.2.21. El run `51923174201` está en ejecución; hasta su resultado terminal, el build permanece NO VERIFICADO.
- Bloqueos externos no resolubles desde CI: falta prueba en dispositivo Android físico del atajo Vol+/Vol− con pantalla bloqueada y proceso terminado; falta Bundle Identifier aprobado y `GoogleService-Info.plist` oficial para iOS; falta hostname HTTPS oficial para probar entrega real al backend. No inventar identificadores, hosts ni credenciales.


## Toolchain Android ciudadano — 2026-12-26
- Run `51923174201` terminó FAILURE: analyze y tests PASS; el APK no compiló porque Flutter 3.50.4 exige Gradle 9.3.1 y AGP 9.1.1, mientras el proyecto usa plugins/DSL Android heredados incompatibles con AGP 9.
- Se corrigió la causa de compatibilidad fijando Flutter CI en 3.41.4 (Dart 3.11.1), conservando AGP 8.13.2 / Gradle 8.14.3 / Kotlin 2.2.21 / JDK 17.
- Run `51923551438` está en cola. Hasta que finalice, la compilación APK permanece NO VERIFICADA.


## App ciudadana — listener de estado de emergencia (2026-12-26)
- Se corrigió la retención de la suscripción a `ConnectivityService.statusStream`: ahora queda asociada al State y se cancela en `dispose()`.
- La corrección está publicada en la rama de integración; analyze, tests y APK de este commit aún deben verificarse en CI.
- El run anterior `51923551438` seguía ejecutando el paso de APK cuando se inspeccionó; el nuevo push puede cancelarlo por la política `cancel-in-progress` y generará una validación sobre el commit corregido.


## Bloqueos actuales — actualización 2026-12-26
- **APK Android:** el manifiesto del servicio de fondo fue corregido en commit `374883c0aae3f18cd7239911fd4ef0bb21d489ec`. Run `51925496599` ya aprobó analyze y tests; el build APK seguía en ejecución al momento de esta nota. Bloqueo abierto hasta resultado terminal.
- **Prueba física Android:** no se ha verificado el atajo de volumen con pantalla bloqueada/proceso terminado en un dispositivo real; Android puede mostrar su overlay/indicadores y no se promete funcionamiento silencioso sin prueba.
- **Backend real:** falta hostname HTTPS oficial y despliegue autorizado para validar conexión/ACK de emergencia de extremo a extremo.
- **iOS:** faltan Bundle Identifier aprobado y archivo `GoogleService-Info.plist` oficial; no se generan valores ficticios.
- **Consolidación de ramas:** `integration/sospy-unified-import` quedó 11 commits detrás de `integration/orionpy-unified-import`; PR #3 está abierto. No fusionar ni eliminar ramas hasta revisar la diferencia/historial.
- **Cierre del producto:** el componente ciudadano no está cerrado; y el sistema completo requiere app policial, dashboard/backend integrados, despliegue y pruebas E2E/piloto. No es un bloqueo de código que pueda resolverse inventando credenciales, hardware o autorización institucional.


## APK ciudadano — bloqueo actualizado (2026-12-26)
- Run `51925496599` terminó FAILURE: análisis y tests PASS; APK FAIL por dependencias AndroidX que requieren compileSdk 34 en el módulo `geocoding_android` (API 33).
- Corrección publicada en `integration/orionpy-unified-import`: fijar compileSdk 34 en subproyectos Android desde `android/build.gradle.kts`. Pendiente CI posterior; todavía no hay evidencia de APK instalable.
- La prueba física no puede empezar hasta que CI genere el APK y se comparta el artefacto. Luego deben probarse atajo, pantalla bloqueada/segundo plano, ACK real y vibración posterior a confirmación.


## APK ciudadano — requisito de compilación actualizado (2026-12-26)
- Run `51927541873`: análisis y tests PASS; APK FAIL porque AndroidX Browser 1.9.0, Activity 1.12.4 y Core 1.17.0 requieren compileSdk 36 y la app compilaba contra API 34.
- Corrección publicada: módulo app y subproyectos configurados para compileSdk 36. minSdk y targetSdk no se modificaron. Pendiente nuevo CI.
- El workflow actualmente no carga el APK como artefacto; tras validar el build habrá que añadir esa publicación antes de la instalación física.


## App policial — bloqueos institucionales para el cierre (2026-12-26)
- **Autoridad para resolver emergencias:** el backend actual reserva emergency.resolve a roles del dashboard. El agente móvil autenticado con Firebase y móvil activo no tiene permiso ni ruta REST de resolución. La asignación completed no cambia el expediente a resolved. Se requiere decisión del 911: ¿el agente en el lugar puede resolver o debe solicitar confirmación al operador/supervisor? No conceder permisos por suposición.
- **Identidad Android/iOS:** faltan applicationId/bundle identifier oficiales y registros Firebase institucionales; no generar APK/IPA con identificadores o credenciales inventados.
- **Servidor:** falta hostname HTTPS institucional autorizado para POLICE_API_BASE_URL y POLICE_API_ALLOWED_HOSTS y despliegue aprobado para E2E. No probar contra el 911 real.
\n\n## App policial — hallazgos tras inspección del artefacto CI (2026-12-28)\n\n- **Configuración institucional pendiente:** no se encontraron `google-services.json` ni `GoogleService-Info.plist` en el artefacto. Firebase Auth/FCM están implementados en código, pero no se demostró conexión a un proyecto policial real.\n- **Host HTTPS:** `POLICE_API_BASE_URL` y `POLICE_API_ALLOWED_HOSTS` siguen sin valores institucionales aprobados; el fail-closed bloquea el acceso correctamente.\n- **IDs de aplicación:** Android generado como `py.sospy.sospy_police_response`; iOS Xcode como `py.sospy.sospyPoliceResponse`. Ambos son provisionales y requieren confirmación antes de publicación/Firebase.\n- **iOS:** el artefacto contiene Info.plist con ubicación y remote-notification, pero no contiene entitlements ni configuración APNs; `policeTrackingIosBackground` no implementa seguimiento GPS. No declarar iOS operativo ni equivalente a Android.\n- **Android:** manifiesto inspeccionado declara permisos de ubicación/background, foreground service de ubicación, notificaciones y `exported=false`; APK debug compila. Falta instalación/prueba física, revisión por versiones Android, política de permisos y firma release.\n- **Artefacto:** APK generado por CI es debug de validación (no firmado para distribución institucional); no distribuirlo ni usarlo en operación real.\n- **Estado de avance:** 70 % estimado de desarrollo de software; readiness operativa separada y aún bloqueada por configuración, autorización, firma e integración/pruebas institucionales.\n

## App policial — configuración Firebase ausente y alcance de prueba (2026-12-29)
- El APK de validación anterior compiló, pero el artefacto no incluye `google-services.json` oficial de la app policial. El `main()` anterior inicializaba Firebase antes de `runApp()`, por lo que el arranque podía fallar antes de mostrar interfaz.
- En la rama de integración se corrigió el arranque: ahora presenta pantalla de configuración institucional pendiente y bloquea login/operación cuando Firebase no inicializa. Se añadió test widget; pendiente CI.
- Una vez aprobado el nuevo CI, solo se podrá realizar prueba de apertura y visualización de la pantalla de bloqueo mientras falte Firebase.
- Login, asignaciones, Socket.IO, FCM y GPS contra backend no se pueden probar funcionalmente hasta recibir Firebase policial oficial, host HTTPS autorizado y una cuenta institucional de prueba.


## CI app policial — fallo puntual corregido (2026-12-29)
- Run `52538420151` terminó FAILURE en `flutter analyze`: `Undefined name 'TextField'` en `test/police_server_config_test.dart:48`; por `set -e`, tests, APK y artefacto quedaron omitidos.
- Se corrigió añadiendo el import de `package:flutter/material.dart` en commit `1330b71812b015e6a3475ea02b835db52d9de641`.
- Pendiente un nuevo CI terminal. No hay APK nueva aprobada por este cambio; Firebase policial y host HTTPS institucional siguen siendo bloqueos para login/operación.


## Registro ciudadano y APK E2E de demostración — 2026-12-29

- **Causa técnica probable confirmada en código:** el registro depende de una lectura Firestore previa a crear Firebase Auth. Un rechazo de reglas o fallo de red impide crear la cuenta. Si falla la escritura del perfil después de crear Auth, queda una cuenta Auth sin perfil y el siguiente intento puede chocar con correo ya utilizado.
- **Causa runtime exacta aún no demostrada:** no hay logs del dispositivo/Firebase ni reglas Firestore desplegadas disponibles en el repositorio. No afirmar que una de las dos ramas sea el fallo observado hasta obtener esa evidencia.
- **Login:** la pantalla permite CI, no correo visible; el servicio busca el email en Firestore y recurre a `<CI>@panicbutton.com` si la consulta falla. Esto puede impedir acceso a cuentas registradas con correo distinto al legacy.
- **Recuperación:** `sendCustomPasswordReset` usa `re_placeholder` como fallback y remitente `onboarding@resend.dev`; no se considera lista para recuperación real.
- **Modo demo:** existe un booleano local de simulación, pero no está conectado a Auth/registro ni a la transmisión. No generar APK demo hasta aislar explícitamente Firebase, Socket.IO, FCM y eventos SOS.
- **Reglas Firebase:** no se encontró archivo de reglas Firestore en esta rama. Se requiere consultar las reglas desplegadas desde la consola del proyecto; no inventarlas.
- **Prueba integral:** no hay evidencia aún de un backend HTTPS de pruebas ni de un proyecto Firebase de pruebas separado. Se necesita ese entorno para verificar ciudadano → backend → dashboard → asignación/recepción policial sin tocar 911 real.
- **Estado:** no se modificó código ni se generó APK en esta auditoría. Continuar con una corrección atómica después de obtener la evidencia de reglas/entorno.


### Bloqueo de recepción policial en E2E demo
- El backend ya persiste y difunde el SOS al dashboard, pero la app policial consulta asignaciones por unidad; la emergencia no se asigna automáticamente al móvil al recibirse.
- Para probar recepción policial se requiere crear un agente y una unidad ficticios en la base de datos del entorno demo, autenticarlo con Firebase de pruebas y asignarle el SOS desde el dashboard.
- No hay hostname HTTPS de pruebas aprobado ni Firebase policial de pruebas configurado. La APK policial debe seguir bloqueando conexiones sin allowlist; no se debe desactivar esa protección para facilitar la demo.


## Autenticación demo ciudadana — validación y límites (2026-12-29)

- Implementación publicada en rama `integration/orionpy-unified-import`; CI `52543779049` está en ejecución.
- No se considera validada hasta que analyze, tests y build APK terminen SUCCESS.
- El modo demo aún depende del flag local `isSimulationMode`; esta iteración no añadió todavía un control visible para activarlo desde la app.
- No instalar ni distribuir APK de esta iteración como demo integral: el aislamiento de las acciones SOS/home y la recepción extremo a extremo aún no se han validado.


## Condiciones de entrega demo — identidad y simulación E2E (2026-12-29)

- La selección visible de modo demo se añadió a la app ciudadana; su validación CI está pendiente.
- No entregar todavía APKs ni dashboard como paquete de prueba integral.
- Requisitos pendientes de implementación y validación: captura de cédula/documento, selfie con mapeo facial y prueba de vida, huella de voz asociada al expediente único; flujo E2E simulado y aislado entre app ciudadana, dashboard/backend y app policial.
- No existe en este momento evidencia de que estas funciones biométricas estén implementadas en el flujo demo ni de que el E2E completo funcione.
- La demostración debe usar datos sintéticos y almacenamiento/servidor aislado, sin notificar al 911 ni utilizar cuentas o endpoints institucionales reales.


## Bloqueos vigentes para entregar demo integral — 2026-12-29

- Ciudadana: CI run 52544617470 terminó SUCCESS, incluyendo analyze, tests, build Android debug y publicación del artifact. El artifact todavía no se inspeccionó ni se entrega como APK aprobada. El servicio demo usa almacenamiento local; su mecanismo de derivación de contraseña es específico de demo y no debe reutilizarse en producción.
- Policial: no existe modo demo. Si Firebase institucional no inicializa, main.dart presenta PoliceStartupBlocked; si inicializa, el acceso sigue exigiendo Firebase Auth y host HTTPS autorizado. No crear credenciales ni host ficticios para saltar ese control institucional.
- Dashboard/E2E: no hay evidencia de entorno de simulación conectado que complete ciudadano → Dashboard → unidad policial. No declarar probado.
- Identidad/biometría: cédula, imágenes de documento, selfie, prueba de vida y voz deben representarse con datos ficticios y estados simulados en la demo; no recolectar biometría real. El expediente único completo sigue pendiente.
- Entrega: no entregar APKs como demo integrada hasta que ambas apps y Dashboard superen pruebas E2E aisladas y se inspeccione que no transmiten datos a servicios institucionales.


## Acceso policial demo local — verificación pendiente 2026-12-29

- Código y pantallas ya añadidos en la rama integration/orionpy-unified-import. El arranque inicial no inicializa Firebase; el acceso institucional solo lo hace tras selección explícita.
- El registro restringe códigos a DEMO-* y correos a @demo.invalid para evitar confundir identidades ficticias con agentes reales.
- El modo demo usa almacenamiento local seguro; no invoca FCM, GPS, Socket.IO, PoliceApiClient ni servidor. La pantalla de inicio demo indica que la simulación de asignaciones/estados todavía no está conectada.
- CI run 52552322282: scaffold PASS, Flutter deps PASS, analyze PASS; 35 tests PASS y 1 test preexistente falló porque esperaba el texto anterior de la pantalla de bloqueo institucional. La aserción se actualizó en commit 874adb9784b1679e4c8b02fe62bb3a2f808734af.
- CI run 52552581322: scaffold, dependencias, analyze y tests SUCCESS; build Android debug permanece IN_PROGRESS al último chequeo. No declarar APK compilada ni entregar artefacto hasta resultado terminal. No declarar esta tarea verificada ni generar APK hasta resultado terminal.
- El digest SHA-256 con sal implementado es exclusivo para las cuentas ficticias de demo y no constituye autenticación de producción. Firebase institucional continúa siendo la vía productiva.


## App policial demo — estado de operaciones locales (2026-12-29)
- La APK debug del commit 4d6e9da965e8d2eab11622d54d80cf7e7e935ba3 compiló y el artefacto CI se publicó; es una build de validación, no una APK release para distribución.
- La pantalla policial demo ahora presenta una asignación enteramente ficticia y transiciones locales. Esto no equivale a recibir un despacho del Dashboard.
- La nueva implementación aún debe pasar CI. No entregar el artefacto anterior como prueba de operaciones, porque no contiene esta última iteración.
- La integración compartida continúa bloqueada por falta de backend/host HTTPS de pruebas autorizado y Firebase policial de pruebas. Mantener el modo institucional fail-closed; no inventar host, credenciales ni identidades.


## App policial demo — CI de operaciones locales aprobado (2026-12-29)
- Workflow run 52555218102 terminó SUCCESS para el commit 1ff13e9a5f1cff6f26c2e9ffebf85d34d1b4dfc0.
- Scaffold original, bootstrap Android/iOS en workspace CI, resolución de dependencias, flutter analyze, suite flutter test y build Android debug APK: SUCCESS.
- Artifact publicado: police-native-platforms-review (ID 18159007603), 80.686.803 bytes, SHA-256 3291c21fc966bda49e87efa7f1026c549bfd83508736aaf128ed4ded97025c2e; expiración 2027-01-05.
- Esto valida compilación Android debug y operaciones demo locales cubiertas por tests; no valida Firebase policial, servidor institucional, despacho real, GPS/FCM, iOS compilado ni flujo E2E ciudadano→Dashboard→policía.
- El artefacto es de validación debug, no release firmada ni entregable para operación.


## Prueba de persistencia del despacho ciudadano→policía — 2026-12-29
- Se añadió `dashboard/emergency-dashboard-master/tests/dispatch_persistence.integration.test.js` con base SQLite temporal y datos ficticios: persistencia de SOS, lectura tipo Dashboard, alta/vinculación de unidad, asignación, bandeja policial, ACK auditado, transiciones `en_route` y `on_scene`, rechazo de regresión y lectura final del Dashboard.
- Se añadió el comando `npm run test:dispatch-integration` y se incorporó al workflow `.github/workflows/backend-dependencies.yml`, incluyendo path trigger y `node --check`.
- Primer CI con la nueva prueba: run 52557114476 FAILURE en una aserción de test, no en la base ni en las transiciones. La prueba leyó `event.type`, pero el contrato real de `getEmergencyEvents` devuelve `event.event_type`. Se corrigió la aserción en commit 88ca255f007abb32e7c238e9c79d89c3e3259b7f.
- Segundo CI para la corrección: run 52557316806 en curso al registrar esta nota. No marcar la prueba como verificada hasta que este run confirme SUCCESS.
- Alcance exacto: integración de persistencia SQLite entre operaciones de emergencia, asignación policial y estados. Aún NO prueba HTTP/Socket.IO real, autenticación Firebase real, FCM, ni las pantallas móviles; la E2E de extremo a extremo sigue pendiente.
- Sin despliegue, sin contacto con 911 real, sin cambios en `main`.

- [x] CI final run 52557316806 SUCCESS (commit de la prueba 88ca255f007abb32e7c238e9c79d89c3e3259b7f): `npm ci`, verificación SockJS, Firebase Admin 13.10.0, sintaxis JS, persistencia SQLite cierre/reapertura, nueva prueba de despacho persistente y contrato de mensajes móviles: SUCCESS.
- [x] La aserción corregida usa `event.event_type`, campo real del contrato SQLite. La primera ejecución fallida se conserva como evidencia del defecto de test detectado y corregido.
- [ ] Próximo alcance: prueba de integración HTTP/Socket.IO del servidor real con identidad Firebase de prueba/emulador y aislamiento total; no confundir la prueba SQLite ya aprobada con E2E de red.


## Validación HTTP real del Dashboard — 2026-12-29
- [x] Añadida `tests/dashboard_http_dispatch.integration.test.js`: crea SQLite temporal, inicia `server.js` real en loopback, verifica rechazo HTTP 401 sin sesión, autentica administrador de prueba, asigna una unidad por `POST /api/emergencies/:id/assign-unit` y comprueba la asignación mediante `GET /api/emergencies/:id/units`.
- [x] Añadido comando `npm run test:dashboard-http` y paso dedicado al workflow `.github/workflows/backend-dependencies.yml`.
- [x] GitHub Actions run `52558703064`, commit `d199966b188ef42452880bac1ef411db12dd0c39`: SUCCESS. Instalación reproducible, sintaxis, persistencia SQLite, prueba de despacho persistente, nueva prueba HTTP autenticada, contrato móvil y pasos de auditoría de dependencias: SUCCESS.
- [x] La prueba HTTP usa solo loopback y datos/credenciales ficticios; no contacta Firebase, FCM, dispositivos ni servidor institucional.
- [ ] Sigue pendiente la integración real de red del canal ciudadano Socket.IO `/mobile`, autenticación Firebase de prueba/emulador y canal policial `/police`; no declarar E2E completa. El backend aún no tiene un seam de inyección para el verificador Firebase, por lo que el próximo paso es diseñar una inyección exclusiva de pruebas, fail-closed y sin alterar la verificación productiva.
- [ ] Aún no se ha probado el flujo desde las APK ni la recepción en pantallas móviles.
- Sin cambios en `main`, sin despliegue y sin tráfico al 911 real.

## Autenticación Socket.IO móvil/policial — 2026-12-29
- [x] Extraído `socket_auth.js` con middlewares reutilizables `createMobileSocketAuthMiddleware` y `createPoliceSocketAuthMiddleware`. Las dependencias de verificación Firebase y resolución de unidad se inyectan explícitamente; no se lee ninguna variable de entorno para aceptar tokens de prueba.
- [x] `server.js` usa esos mismos middlewares con `createFirebaseTokenVerifier()` productivo y la consulta SQLite real `db.getPoliceUnitForAgent(uid)`. No hay bypass ni modo test de autenticación en el servidor productivo.
- [x] Añadida `tests/socket_auth.integration.test.js`: levanta un Socket.IO efímero en loopback y prueba aceptación de identidad móvil, rechazo de token móvil ausente/inválido, aceptación de agente con unidad activa y rechazo de unidad `out_of_service`. El verificador ficticio solo vive en el proceso del test.
- [x] Comando `npm run test:socket-auth` y workflow CI actualizado con paths, `node --check` y ejecución del test.
- [x] CI run `52559436580`, commit `4d362964a33269aaeee0c7f1b09d83b773f30b83`: SUCCESS. Instalación, sintaxis, SQLite, despacho persistente, HTTP Dashboard, Socket.IO auth mobile/police, contrato móvil y ambos pasos de auditoría: SUCCESS.
- [ ] Alcance aún limitado a los middlewares reales reutilizados por el servidor; el test usa un Socket.IO aislado, no arranca `server.js` con Firebase Auth Emulator ni simula el envío completo `emergency_activated` por el namespace `/mobile` y recepción de asignación por `/police`.
- [ ] Próximo paso: harness de integración que arranque el servidor real y conecte clientes Socket.IO con identidad de prueba respaldada por Firebase Auth Emulator o un seam de verificación estrictamente inyectado al proceso de pruebas, fail-closed y sin configuración accesible en producción.
- No se conectó Firebase real, FCM, dispositivos ni servidor institucional; no hubo despliegue ni cambios en `main`.

## E2E real del servidor: ciudadano → Dashboard → unidad policial — 2026-12-30
- [x] Añadido `tests/server_socket_e2e.integration.test.js`: inicia el `server.js` real como proceso hijo, en loopback y con SQLite temporal; no sustituye el servidor por mocks.
- [x] La autenticación Firebase de prueba se inyecta únicamente mediante `--require tests/server_firebase_verifier_preload.js` en ese proceso hijo. El preload intercepta la importación del verificador solo desde `server.js`; no hay env flag, endpoint ni bypass activable en producción. Tokens ficticios expiran a una hora para evitar overflow del temporizador de expiración Socket.IO.
- [x] Prueba completa: cliente ciudadano se autentica en `/mobile` y envía `emergency_activated`; el servidor persiste SOS en SQLite y emite `emergency_activated` al Dashboard autenticado; Dashboard asigna unidad por el endpoint HTTP real; agente autenticado en `/police` recibe `police_assignment_created`; agente confirma ACK y actualiza `en_route` y `on_scene` mediante endpoints móviles reales; Dashboard consulta y ve `on_scene`; al detener el servidor se reabre SQLite y se verifican emergencia, asignación y cronología persistidas.
- [x] Corregido bug real en `server.js`: la respuesta de `assignPoliceUnit` contiene `id` de la unidad y `assignmentId` de la asignación. El endpoint priorizaba `assignment.id`, enviando el ID de unidad al sanitizador Socket.IO; ahora prioriza `assignment.assignmentId` y el evento policial pasa la allowlist.
- [x] Añadida aserción del test contra `sanitizePoliceRealtimeEvent` para el payload de asignación y ejecución CI.
- [x] CI run `52691153641`, commit `508fd73b0e7db26a369400faccc641e0c81cb687`: SUCCESS. `npm ci`, versiones, sintaxis, SQLite, despacho persistente, HTTP Dashboard, autenticación Socket.IO, E2E real, contrato móvil y ambas auditorías completaron correctamente.
- [ ] El E2E valida servidor, API, Socket.IO y persistencia con datos/identidades ficticias; no prueba APK en dispositivos, Firebase Auth real, FCM, GPS real, UI del Dashboard en navegador ni despliegue institucional.
- No se usó Firebase productivo, FCM ni 911 real; no se desplegó; `main` no fue modificada.

- Actualización de validación: tras ajustar los callbacks del test para que respeten `Future<void>`/`void`, el commit final de código es `eca2a244f5a6309a15fe3d8ab75dfca1d669aead`. CI `52691979594` está **pending** para ese commit; los runs previos de commits intermedios fueron cancelados por los nuevos pushes y no cuentan como validación.


## Recuperación local demo — 2026-12-30
- El servicio local y sus pruebas ya contienen recuperación de contraseña para cuentas ficticias mediante coincidencia CI+correo.
- Aún no está conectada a la interfaz de login; por tanto, el usuario todavía no puede ejecutarla desde la app.
- La validación CI+correo solo se admite en demo con datos ficticios; no es un mecanismo de verificación de identidad institucional.
- CI Flutter pendiente tras el cambio.


## Dashboard web CI — bloqueo actual (2026-12-30)
- El run `52784933845` instaló dependencias correctamente, pero Jest falló al cargar `react-leaflet` ESM desde el test de acceso. No se ejecutó ningún test ni el build.
- La prueba fue aislada con un mock de `EmergencyDashboard`; queda pendiente CI posterior para confirmar que el ajuste resuelve el fallo.
- El lockfile reconciliado solo está en el artifact `18256045817`; aún no está confirmado en Git.


## Dashboard CI — bloqueo actualizado (2026-12-30)
- `npm ci` ya pasa. El test falló porque jsdom no define `window.matchMedia`, requerido por `ThemeContext`.
- Se añadió mock solo al setup de Jest; pendiente de verificación en el siguiente run. El build aún no se ha ejecutado.


## Dashboard web — actualización 2026-12-30
- Run `52786046100` falló en `ThemeContext.tsx:30` porque el entorno de Jest entregó `window.matchMedia` como no disponible. La suite falló (1 test) y el build no se ejecutó.
- Commit `b0a3d912f5be04f62629bd8bc2dba1eb66eb500c` añade fallback seguro a tema claro cuando `matchMedia` no existe. La corrección está publicada en `integration/orionpy-unified-import`; validación CI aún pendiente.
- El log también registra un intento de Socket.IO contra `localhost:3001` con `ECONNREFUSED`; no fue la aserción que hizo fallar el test, pero debe revisarse si persiste después de resolver el fallo principal.


## Dashboard web — bloqueo actualizado (2026-12-30)
- Run `52787096280` terminó FAILURE en el único test de login: aunque `setupTests.ts` define un mock, la ejecución observó `window.matchMedia(...)` sin objeto de retorno; `ThemeContext.tsx` falló al leer `.matches`. `npm ci` pasó y el lockfile reconciliado se publicó como artifact `18255557360`; el build no se ejecutó.
- Commit `abebe5a2d58bc45df112240215a789b9107f058c` añade protección frente a una función `matchMedia` que retorne `undefined`. Pendiente CI posterior.
- El log también muestra un intento de conexión Socket.IO a `localhost:3001` rechazado durante el test. No fue la aserción principal; si persiste tras corregir el test, aislar el servicio en el test sin desactivar funcionalidad de producción.

## Dashboard web CI — actualización 2026-12-30
- Run `52790570692` terminó FAILURE: `npm ci` y tests SUCCESS; el build falla porque CI trata avisos ESLint como errores.
- Se identificó el primer aviso de la lista: `AnalyticsDashboard.tsx` tenía dependencia omitida `loadAnalyticsData` en un `useEffect`. El efecto ahora depende de `timeRange` y `emergencies`, con excepción localizada para la identidad inestable de la función.
- Commit de corrección: `f2bfb5a820977422bdfa53ce0afec07da89bc172`. La validación del nuevo commit está pendiente; no declarar el build aprobado.
- El log también muestra avisos pendientes en otros componentes. Se corregirán uno por uno, guiados por cada resultado CI; no se harán limpiezas masivas.

## Dashboard web CI — resultado 52792063164 y siguiente corrección
- Run `52792063164` terminó FAILURE: instalación y tests SUCCESS; build FAILURE por advertencias ESLint. El primer aviso reportado fue `AuditLogs.tsx` (`applyFilters` omitida en dependencias del efecto).
- Se corrigió con `useCallback([filters, getAuditLogs])` y el efecto ahora depende de `[applyFilters]`. Commit `dea161f21c481ce9a883847f26d7c279ca965874`.
- Nuevo CI pendiente. Permanecen otros avisos listados en los logs del run; no se consideran corregidos hasta validación incremental.


## Dashboard web CI — estado 2026-12-30 (run 52794776823)
- `npm ci` y tests Jest finalizaron SUCCESS; el build falló porque CI trata advertencias ESLint como errores.
- Primera advertencia pendiente: `BackupManager.tsx`, dependencia `load` ausente en `useEffect`. Corregida en commit `ae619a944efdf3162dce50cb76357e611f047f69` mediante `useCallback([])` y dependencia `[load]`.
- Nuevo CI pendiente. Los avisos posteriores del mismo log no se abordan hasta confirmar el resultado de esta corrección.


## Dashboard web CI — estado 2026-12-30 (run 52795186740)
- `npm ci` y tests Jest terminaron SUCCESS; compilación falló por advertencias ESLint.
- Primera advertencia del siguiente componente: `EmergencyDashboard.tsx` tenía import `EmergencyMap`, estado `selectedEmergency` y callback `handleEmergencySelect` sin uso. Corregido en commit `af1e8dedab53efd26351634b4f8f0f5b13f91359`.
- El mismo log reporta avisos en componentes posteriores; quedan pendientes y no se corrigen hasta validar este cambio incremental.


## Dashboard web CI — bloqueo actualizado (2026-12-30, run 52795512664)
- `npm ci` y tests Jest terminaron SUCCESS; build FAILURE porque CI trata advertencias ESLint como errores.
- Primer archivo reportado: `EmergencyDetailsModal.tsx` (dependencias omitidas en tres efectos y `getStatusColor` sin uso). Corregido en commit `76f445f0f043dd42ce4c220b88ce9152f0620a92`.
- El log también enumera advertencias posteriores en `EmergencyHistory.tsx`, `EmergencyMap.tsx`, `LiveEmergencyDisplay.tsx`, `Login.tsx`, `NotificationBell.tsx` y `Toast.tsx`; quedan pendientes y no se abordan hasta validar esta iteración.
- No marcar Dashboard web como aprobado hasta que tests y build terminen SUCCESS.


## Iteración Dashboard CI — EmergencyHistory (2026-12-30)
- [x] Run `52795987202` terminó FAILURE: `npm ci` y Jest SUCCESS; el build falló por avisos ESLint.
- [x] Primer archivo señalado en el siguiente bloque del log: `EmergencyHistory.tsx`. Se retiraron `getThemeColors` y `getStatusIcon` sin uso; `applyFilters` se estabilizó con `useCallback([allEmergencies, filters])` y el efecto depende de `[applyFilters]`.
- [x] El efecto se ubicó después de la declaración del callback para evitar una referencia temporal antes de inicializarlo.
- [ ] Validar el commit de esta corrección con Dashboard CI; no abordar `EmergencyMap.tsx` ni otros componentes hasta resultado terminal.


## Iteración Dashboard CI — EmergencyMap (2026-12-30)
- [x] Run `52797988157`: `npm ci` y Jest SUCCESS; build FAILURE por avisos ESLint.
- [x] Primer componente del bloque siguiente: `EmergencyMap.tsx`. Se añadió `setLockedClusterId` a dependencias de `MapController`; se eliminó estado local de emergencia que no se consumía, manteniendo `onEmergencySelect`; centro/zoom iniciales pasaron a constantes; se retiraron helpers/imports sin uso; se eliminó dependencia innecesaria de `isDarkMode` del memo de iconos de cluster y se añadió `mapRef` a las dependencias de sincronización.
- [ ] Verificar CI del commit `5c31c15967ea8dbcf7ddc2399be5fa80032d91dd`. La consulta inicial de runs por commit no devolvió una ejecución; comprobar si el workflow se disparó antes de declarar validación.
- [ ] No corregir `LiveEmergencyDisplay.tsx`, `Login.tsx`, `NotificationBell.tsx` ni `Toast.tsx` hasta validar esta iteración.


## Control de ejecución Dashboard CI (2026-12-30)
La ejecución `52798823157` permanecía en `Build Dashboard frontend` más de dos horas; el endpoint de logs devolvió 404, por lo que no se pudo identificar el proceso interno que la mantenía activa. Se ajustó el workflow en `96bb6338753ef80255b4e7f843522ab6617358c7`: concurrencia con cancelación de runs anteriores de la misma rama y timeout de 15 minutos. Pendiente comprobar el efecto en CI; no afirmar que el build está corregido hasta resultado SUCCESS.


## Iteración Dashboard CI — LiveEmergencyDisplay (2026-12-30)
`LiveEmergencyDisplay.tsx`: limpieza mínima de referencias sin uso enviada en `6ce07dc312ee3993c2088fbf0d8b081b9540873a`. El build de CI de este commit está pendiente; no se afirma resuelto hasta resultado SUCCESS.


## Corrección conjunta de bloqueadores ESLint del Dashboard (2026-12-30)
- [x] Revisado el run `52822928908`: `npm ci` y Jest SUCCESS; build FAILURE exclusivamente por ESLint en `LiveEmergencyDisplay.tsx`, `Login.tsx`, `NotificationBell.tsx` y `Toast.tsx`.
- [x] `LiveEmergencyDisplay.tsx`: retirados import/helpers sin uso; el efecto de suscripción ahora declara las dependencias capturadas para evitar cierres obsoletos.
- [x] `Login.tsx`: retirado import `getThemeClasses` sin uso.
- [x] `NotificationBell.tsx`: retirados estado, handler, mapa de etiquetas y helper de estado que no tenían consumidores en la UI.
- [x] `Toast.tsx`: retirado import `SetStateAction` sin uso.
- [ ] Validar instalación, Jest y build de esta corrección en CI. No marcar Dashboard web aprobado hasta SUCCESS.
- [ ] Los avisos de consola de AudioContext y Socket.IO observados durante Jest no hicieron fallar la suite; quedan fuera de este bloqueo de compilación y requieren diagnóstico separado si afectan la prueba funcional.

## Dashboard web CI — validación aprobada (2026-12-30)
- [x] Run `52823401568`, commit `085991d4e5c78c2514324977af2ccdd93f42db9c`: SUCCESS.
- [x] Pasos confirmados: reconciliación de lockfile, instalación `npm ci`, tests Jest, build de producción y conservación del lockfile: SUCCESS.
- [x] Bloqueadores ESLint identificados en `LiveEmergencyDisplay.tsx`, `Login.tsx`, `NotificationBell.tsx` y `Toast.tsx` corregidos; validación del workflow completa.
- [ ] Pendiente: inspección visual/funcional del Dashboard en navegador y validación de integración con las APK; este CI solo certifica instalación, tests y compilación web.
- No se modificó `main` ni se desplegó el Dashboard.

## Dashboard — primera validación en navegador (2026-12-30)
- [x] Auditoría: el test Jest existente sustituye `EmergencyDashboard` por un mock; por sí solo no valida la ejecución real de la interfaz.
- [x] Se configuró Playwright para levantar el servidor HTTP real con SQLite temporal y credenciales exclusivas de prueba, más el frontend React en loopback.
- [x] Añadida prueba de navegador de inicio y cierre de sesión; se limita explícitamente a credenciales ficticias y entorno aislado.
- [x] Añadido el paso de instalación Chromium y ejecución Playwright al workflow Dashboard.
- [ ] CI `52828557479` pendiente; no afirmar que la prueba de navegador pasó hasta revisar su resultado y logs.
- [ ] Recepción de emergencia, mapa y cambios de estado aún no validados en navegador en esta iteración.
- No se modificó `main`, no se desplegó y no se usaron credenciales ni servicios institucionales.

## Dashboard — corrección de ciclo de solicitudes WebSocket (2026-12-30)
- [x] Prueba Playwright confirmó login real: servidor HTTP/SQLite y cuenta de prueba iniciaron correctamente; el Dashboard llegó a Command Center.
- [x] Se corrigió el selector de logout para usar el atributo `title` real del botón.
- [x] Diagnóstico del run `52829221239`: `LiveEmergencyDisplay` registraba repetidamente listeners y volvía a pedir `request_initial_data` porque el efecto dependía de `emergencies` y `selectedEmergency`. El servidor recibió solicitudes repetidas en bucle.
- [x] Corrección en `LiveEmergencyDisplay.tsx`: referencias actualizadas para leer el estado vigente sin re-registrar listeners en cada cambio de emergencia/selección.
- [ ] Validación CI/browser de esta corrección pendiente. No marcar el login/logout Playwright como aprobado hasta que la prueba completa termine SUCCESS.
- [ ] Recepción de emergencia, mapa y cambios de estado siguen pendientes de prueba visual integrada.
- El primer intento de Playwright falló por binding HOST de CRA; se corrigió quitando el HOST explícito y usando localhost. No se usaron servicios institucionales ni se modificó `main`.

## Dashboard — ajuste de dependencias del listener WebSocket (2026-12-30)
- [x] CI `52830262677` detectó que dos ramas del handler aún capturaban directamente `emergencies` y `selectedEmergency`, por lo que ESLint rechazó el efecto al retirar esas dependencias.
- [x] Corregidas las referencias restantes: los handlers leen `emergenciesRef.current` y `selectedEmergencyRef.current`; la dependencia del efecto queda limitada a callbacks estables.
- [ ] Revalidar build y prueba Playwright login/logout en el siguiente CI. La prueba de navegador anterior sí demostró login y llegada a Command Center, pero no completó el cierre de sesión.

## Dashboard — estado de la prueba de navegador (2026-12-30)
- [x] Run `52830630595`: npm ci, tests frontend, build React e instalación Chromium SUCCESS.
- [x] El test de navegador falló por un selector incorrecto: el botón de cierre tiene `title="Cerrar sesión"` y no tiene nombre accesible "Cerrar sesión" porque solo contiene un icono.
- [x] Corregido el click de logout para usar `getByTitle('Cerrar sesión')` (commit `0599c55308ca13fe0cd5cc5faec781d59f31c5b9`).
- [ ] Pendiente CI posterior a la corrección. La autenticación sí alcanzó Command Center, pero el flujo completo login/logout aún no está aprobado.
- [ ] Socket.IO browser smoke mostró `TransportError: websocket error`; la causa no está determinada y debe investigarse tras desbloquear la prueba de auth.
- [ ] Recepción de emergencia, mapa y cambios de estado en navegador; después recorrido integrado con APK ciudadana y APK policial.


## Dashboard — prueba Playwright de recepción en vivo pendiente (2026-12-30)
- La nueva prueba del navegador usa un ciudadano ficticio y el token de prueba limitado del archivo `tests/server_firebase_verifier_preload.js`; el preloader se aplica solo al proceso backend de Playwright.
- Debe confirmarse CI antes de declarar operativa la recepción SOS, el marcador Leaflet o la transición de estado desde el navegador.
- El test de autenticación anterior `52831341433` pasó, pero no cubría recepción de emergencias ni mapa.

## Build Android ciudadano — diagnóstico actualizado 2027-01-01
- Run `53187212280`: análisis y tests pasaron; build falló porque `GeneratedPluginRegistrant.java` no encontraba `FlutterFirebaseFunctionsPlugin`.
- La configuración anterior solo quitaba `android.builtInKotlin=false`; Flutter 3.50 vuelve a insertar el valor legacy cuando la propiedad falta. La app aún aplicaba `kotlin-android`.
- Corrección publicada: retirar `id("kotlin-android")` del módulo app, mantener `kotlin.compilerOptions`, fijar `android.builtInKotlin=true` y `android.newDsl=false`.
- Pendiente CI posterior para confirmar que todos los plugins Android son compatibles con Kotlin integrado. Si aparece un plugin incompatible, se corregirá de forma específica; no se dará por resuelto por documentación solamente.

## Build Android — CameraX incompatible (2027-01-01)
- Run `53188197141`: `flutter analyze` y `flutter test` pasaron; el build falló en `camera_android_camerax-0.6.30` porque aplica `kotlin-android`, rechazado por AGP 9 con Kotlin integrado.
- El plugin CameraX `0.7.2+1` migra a built-in Kotlin; `camera 0.12.2` declara `camera_android_camerax ^0.7.6` y exige Dart ^3.12/Flutter >=3.44, compatibles con Flutter CI 3.50.4.
- Cambio aplicado: `camera: ^0.12.2`; workflow resuelve dependencias sin imponer lockfile viejo y publica el nuevo `pubspec.lock` como artefacto.
- Pendiente CI: comprobar compatibilidad de APIs Dart, resolver cualquier siguiente plugin AGP9 incompatible, confirmar APK y revisar el lockfile antes de incorporarlo.

## Build Android — device_info_plus (2027-01-01)
- Run `53189369701`: `flutter analyze` y `flutter test` pasaron; el APK falló en `device_info_plus-11.5.0` por aplicación del plugin `kotlin-android` bajo AGP 9 con built-in Kotlin.
- `device_info_plus 13.2.0` migró a Kotlin integrado y `13.3.0` conserva soporte; actualizado el proyecto a `device_info_plus: ^13.3.0`.
- Pendiente CI posterior. El workflow genera y publica `pubspec.lock` actualizado como artifact; aún debe fijarse el lockfile resultante en el repositorio.

## Resolución de dependencias — vibration/device_info_plus (2027-01-01)
- Run `53190080690`: `flutter pub get` falló porque `vibration 2.0.1` requería `device_info_plus >=9.0.2 <12.0.0`; el pin 13.3.0 no podía resolverse.
- La versión `vibration 3.3.0` elimina la dependencia transitoria de `device_info_plus` y es compatible con Flutter 3.50/Dart 3.12.
- Actualizado `vibration: ^3.3.0` y retirado `device_info_plus: ^13.3.0` directo. Pendiente CI posterior.

## Retiro completo de modo demostración — 2027-01-01
- El modo demo ya no tiene UI, servicio de autenticación local ni ramas de autenticación/sesión en `AuthService`; se eliminaron también los tests y la política de arranque exclusivos de demo.
- El arranque inicializa Firebase institucional directamente y limpia la preferencia legacy `is_simulation_mode`.
- CI de PR #17 pendiente. No declarar la app verificada hasta completar analyze, tests, APK y publicación del artefacto.
- Persisten validaciones externas independientes: estado real de Firebase Auth/Firestore/Cloud Functions, reglas y despliegue de `sendCustomPasswordReset`, endpoint HTTPS aprobado del backend y credenciales/permisos institucionales.

## Onboarding y triggers — actualización 2027-01-01
- El onboarding ya no incluye slide de simulación ni cambia preferencias demo; el servicio de fondo ya no transforma disparadores físicos/shake en notificaciones simuladas.
- La eliminación fue guiada por `flutter analyze` en run `53188658613`, que detectó seis referencias restantes a la API demo en onboarding y background service.
- Correcciones publicadas en PR #18; falta CI posterior para confirmar que no quedan referencias ni errores.

## Flutter analyze — advertencias tras vibration 3.3.0 (2027-01-01)
- Run `53190263657`: `pub get`, analyze y tests concluyeron en los pasos visibles, pero el gate omitió APK por warnings `dead_code`/`dead_null_aware_expression` en tres usos de `Vibration.hasVibrator() ?? false`.
- Corregidos los tres usos en `background_service.dart` y `home_controller.dart` para comprobar directamente el bool no nullable.
- Pendiente CI posterior para confirmar el gate completo y build APK.

## Build Android — flutter_contacts (2027-01-01)
- Run `53190437839`: `flutter analyze` y `flutter test` pasaron; APK falló en `flutter_contacts-2.0.0` por aplicación de `kotlin-android` bajo AGP 9.
- El maintainer indica que `2.2.0` migró a Kotlin integrado; actualizado el proyecto a `^2.6.4`, compatible con Flutter >=3.44/Dart ^3.12.
- Pendiente CI posterior para validar resolución, APIs y build.

## API de contactos — actualización flutter_contacts (2027-01-01)
- Run `53190874766`: dependencia resolvió; analyze reportó dos errores porque `FlutterContacts.native.showPicker()` ahora retorna `Contact?`, mientras el código antiguo lo trataba como ID y lo pasaba a `FlutterContacts.get(String)`.
- Corregidos `contacts_screen.dart` y `register_screen.dart`: solicitar propiedades en `showPicker()` y consumir el contacto retornado.
- Pendiente CI posterior.

## Contact picker — corrección de sintaxis (2027-01-01)
- Run `53191077042`: analyze detectó errores estructurales tras migrar a `showPicker()` que devuelve `Contact?`; quedó un cierre de bloque extra en cada pantalla.
- Eliminados los cierres duplicados en `contacts_screen.dart` y `register_screen.dart`.
- Pendiente CI nuevo.

## Build Android — home_widget (2027-01-01)
- Run `53191267763`: `flutter analyze` y `flutter test` pasaron; APK falló en `home_widget-0.7.0+1` por aplicación de `kotlin-android` bajo AGP 9.
- El changelog de home_widget indica soporte AGP 9.x desde `0.9.2`; actualizado a `^0.9.4` para evitar el cambio mayor 0.10/0.11.
- Pendiente CI posterior.

## Build Android — package_info_plus (2027-01-01)
- Run `53191876737`: analyze/tests pasaron; build falló en `package_info_plus-9.0.0` por aplicación de KGP bajo AGP 9.
- Actualizado a `package_info_plus: ^10.2.2`, cuya versión 10.2.0 migró a Kotlin integrado y 10.2.2 contiene ajuste adicional para la selección KGP.
- Pendiente CI posterior.

## Build Android — record (2027-01-01)
- Run `53192373026`: `flutter analyze` y `flutter test` pasaron; APK falló en `record_android-1.5.2` por KGP bajo AGP 9.
- `record_android 2.1.2+` migró a built-in Kotlin; actualizado `record` a `^7.2.0`.
- El cambio mayor elimina el servicio interno de grabación en background. El flujo actual detiene la evidencia al detectar `AppLifecycleState.paused` con razón `app_backgrounded`; verificar esta conducta en dispositivo real antes de producción.
- Pendiente CI y validación física de captura de audio.

## Build Android — sensors_plus (2027-01-01)
- Run `53193114494`: analyze/tests pasaron; build falló en `sensors_plus-7.0.0` por aplicación de KGP.
- `sensors_plus 7.1.0` incorporó soporte built-in Kotlin; actualizado a `^7.1.1`.
- Pendiente CI posterior.

## Build Android — shared_preferences_android (2027-01-01)
- Run `53193714379`: analyze/tests pasaron; build falló en `shared_preferences_android-2.4.21` por aplicación de KGP.
- La versión 2.4.24 migró a Kotlin integrado; añadido `dependency_overrides` mínimo `shared_preferences_android: ^2.4.24`.
- Pendiente CI posterior.

## Estado de build ciudadano — 2027-01-01
- Run `53195883885` pasó completamente: dependencias, analyze, tests, APK debug y publicación del artefacto.
- El lockfile se guardó en commit `94b2c2e70caca4620f01e827896b76bdf6b1fd5f`; se verificaron las versiones compatibles con AGP 9.
- Se eliminó el job temporal que escribía el lockfile; el workflow vuelve a ser read-only y exige `flutter pub get --enforce-lockfile`.
- Pendiente un run final con lockfile fijado. La compilación debug no equivale a validación de release ni prueba en dispositivo.
- La autenticación Firebase, Firestore, Cloud Functions, endpoint HTTPS del backend y acceso a instituciones reales deben probarse con credenciales y entorno autorizados; no se simulan ni se declaran operativos sin evidencia.
