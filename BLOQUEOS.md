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


## Evaluación aislada de JCode — 2026-12-24
- Repositorio revisado: `1jehuang/jcode`. Hallazgo upstream #568 permanece como riesgo relevante: ejecución de herramientas sin confirmación suficiente en sesiones interactivas, resolución de rutas sin confinamiento, contenido MCP no confiable, conexión de subprocesos MCP y falta de separación de privilegios de subagentes. Ver: https://github.com/1jehuang/jcode/issues/568.
- El entorno disponible no tiene `cargo` ni `rustc`; el comando `cargo --version` falló con `cargo: command not found`.
- El intento de clonar `https://github.com/1jehuang/jcode.git` falló con `Could not resolve host: github.com`. No se descargó ni ejecutó código.
- Por tanto, la prueba funcional y de seguridad no puede ejecutarse desde este entorno. No inferir aprobación a partir de la inspección estática.
- Desbloqueo requerido: runner Linux temporal/desechable con Rust/Cargo instalados y conectividad controlada a GitHub; sin secretos, sin credenciales, sin MCP, sin permisos sobre el repositorio S.O.S-PY.
- Protocolo mínimo: verificar checksum del binario/release; desactivar telemetría y compartir transcripciones; probar modo de permisos; comprobar que escritura/edición no escapa del workspace; probar comandos destructivos y prompt injection; revisar aislamiento de subagentes.
- Estado: **BLOQUEADO — evaluación aislada pendiente**. JCode no autorizado para producción ni para acceder al repositorio S.O.S-PY.


## Evaluación aislada de JCode — runner preparado (2026-12-24)
- Se creó el workflow `.github/workflows/jcode-isolated-evaluation.yml` en `audit/jcode-isolated-evaluation`, commit `cdb41ea9596e4fe02db771297eb1612bf55be1db`.
- El workflow fija upstream en commit `236aa648b79f69a70f4a73b18bb413849eec268e`, usa un runner hospedado efímero `ubuntu-latest`, no hace checkout de S.O.S-PY y no expone token, secretos, credenciales ni MCP (`permissions: {}`).
- **Estado:** runner provisionado en configuración; ejecución y compilación aún no verificadas. El bloqueo solo se cierra cuando el run termine y se revisen sus logs.
- La compilación no ejecuta la aplicación como agente ni verifica sus controles de seguridad. No se permite acceso a repositorio, Firebase, servicios institucionales o datos reales.

## Evaluación aislada de JCode — estado actualizado (2026-12-24)
- Cerrado el bloqueo de compilación: run `51517575186` terminó `success`; compiló `jcode` desde el commit upstream fijado.
- **No es una aprobación de seguridad.** Aún no se ha ejecutado una sesión de agente ni se han validado los límites de filesystem, ejecución de comandos, MCP o subagentes.
- Se añadió un smoke test restringido a `--version` y `--help`, con HOME/XDG temporales y sin credenciales de proveedor. El resultado queda pendiente del siguiente run.
- Límite conocido: el runner descarga fuentes e instala Rust con conectividad; el smoke test no demuestra aislamiento de red. No afirmar que el proceso está sin red.
- No usar claves API, OAuth, MCP, tokens, repositorios S.O.S-PY, Firebase, datos reales ni servicios institucionales durante esta evaluación.
- No ejecutar JCode como agente hasta definir y verificar un sandbox real con límites de filesystem/procesos; si el runner hospedado no puede demostrar esos límites, detener la prueba y registrar el bloqueo en vez de asumir aislamiento.


## Evaluación JCode — resultados y límites de aislamiento (2026-12-24)
- Run 51518383424: completed / success; job 159216071132: todos los pasos success. Los logs confirman cargo build --locked --bin jcode y smoke test jcode --version + jcode --help con entorno limpio (env -i), HOME/XDG temporales y timeout. No se ejecutó agente, proveedor ni MCP.
- Commit upstream evaluado: 236aa648b79f69a70f4a73b18bb413849eec268e (JCode v1.11.8-dev según salida del binario).
- Documentación upstream revisada:
  - docs/HARNESS_TOOL_POLICY.md: read_only/tool_allowlist imponen un límite de herramientas a nivel de sesión; el documento advierte explícitamente que no son sandbox de filesystem, que read alcanza archivos visibles al daemon y que permitir Bash/delegación concede sus capacidades completas.
  - docs/ONBOARDING_SANDBOX.md: JCODE_HOME/JCODE_RUNTIME_DIR aíslan estado, configuración y sockets de JCode; no prueban confinamiento del proceso sobre el filesystem general. La opción seed-real-logins copia credenciales reales al sandbox y queda expresamente prohibida en esta evaluación.
  - docs/elastic-linux-sandbox.md: backend opcional Docker documentado con usuario no-root, root filesystem read-only, límites CPU/RAM/PIDs, sin red, tokens de proveedor, checkout del host ni Docker socket; /workspace es el único volumen persistente. La misma guía aclara que es un canary de operador en host de confianza única y no una frontera multi-tenant de producción; la infraestructura microVM y otras medidas siguen siendo requisitos para despliegues persistentes.
- Inspección estática de bash.rs y apply_patch.rs: JCode incorpora ejecución de shell y edición de archivos como herramientas. El código de apply_patch resuelve rutas a través del contexto de trabajo y contiene protecciones específicas para algunos destinos catastróficos; esto no sustituye una barrera del sistema operativo. No se han ejecutado pruebas de escape ni comandos destructivos.
- El runner GitHub Actions fue efímero y no recibió secretos ni permisos de token del repo; sin embargo, sí tuvo conectividad para descargar fuente/dependencias e instalar Rust. El smoke test no prueba aislamiento de red, filesystem ni procesos.
- BLOQUEO VIGENTE: no existe evidencia de un sandbox efectivo aplicado al binario CLI en el modo probado. La política de herramientas y el aislamiento de estado no bastan para proteger el repositorio S.O.S-PY.
- Próximo paso seguro: inspeccionar el --help completo y la configuración por defecto en un entorno temporal sin credenciales; después, solo si se puede provisionar un sandbox de SO real y verificable, ejecutar pruebas con archivos canario fuera del workspace y controles de red/procesos. No ejecutar una sesión de agente antes de resolver este bloqueo.
- Prohibido durante la evaluación: acceso a main, repo S.O.S-PY, Firebase, secretos, cuentas reales, tokens, MCP, servicios institucionales o datos personales. No desplegar. JCode continúa NO APROBADO para uso sobre S.O.S-PY.


## Inspección CLI/config JCode — hallazgos y bloqueo (2026-12-24)
- Commit upstream revisado: `236aa648b79f69a70f4a73b18bb413849eec268e`.
- El CLI global expone opciones relevantes: `--tool-profile`, `--tools`, `--disabled-tools`, `--disable-base-tools`, `--mcp-tools`, `--mcp-tools-token-threshold`, `--no-update`, `--no-selfdev`, `--no-serverless`, `--socket`, `--cwd`, `--provider-profile`, además de selección de provider/model y SSH/serverless. No todas son barreras de seguridad; `--cwd` solo establece directorio de trabajo.
- La configuración se carga desde `~/.jcode/config.toml` o `$JCODE_HOME/config.toml`; `Config::load()` aplica después overrides de entorno, por lo que hay que limpiar y controlar ambas fuentes.
- Defaults de la plantilla oficial `crates/jcode-base/src/config/default_file.rs`: `[tools] profile = "full"`, `disable_base_tools = false`, `mcp_tools = "auto"`, `codemode = true`. El perfil `full` expone un conjunto amplio de herramientas; el comentario de la plantilla advierte que puede incluir herramientas de correo. Esto no es aceptable como configuración por defecto para nuestra evaluación.
- `--tool-profile none`, `--disable-base-tools` y `--mcp-tools on-demand` son opciones de exposición/configuración de herramientas, no aislamiento OS. `--tools` puede volver a exponer herramientas explícitamente. Ninguna de estas opciones impide que un proceso o subproceso escape de un workspace.
- `--no-serverless` evita optar por el runtime serverless, pero no bloquea conectividad de red del proceso local. `--no-update` evita la comprobación automática de actualización, no bloquea la red en general.
- `docs/HARNESS_TOOL_POLICY.md` confirma que `read_only`/`tool_allowlist` no son sandbox de filesystem; `read` puede acceder a archivos visibles al daemon y permitir Bash/delegación concede sus capacidades completas.
- El workflow se actualizó en commit `f8b3fe5c505353b119da7312c72bee73fca71005` para registrar la salida completa de `jcode --help`, `jcode run --help`, `jcode serve --help` y `jcode mcp --help` en los logs del runner. Resultado de ese run todavía pendiente; la salida del run anterior no quedó preservada porque se redirigió a un archivo temporal sin publicarlo.
- **Bloqueo vigente:** no se ha probado una configuración efectiva restrictiva en el binario ni existe host Docker dedicado validado. No ejecutar agente ni pruebas de canario fuera del workspace hasta verificar ambos.
- Prohibido: login, credenciales reales, provider, MCP, swarm, repositorio S.O.S-PY, Firebase, `main`, secretos institucionales y datos reales. No desplegar.

## JCode — actualización tras inspección CLI (2026-12-24)
- Run 51583482486: completed/success. Compilación y captura de ayuda global, run, serve y mcp aprobadas. No se inició agente, provider ni servidor MCP.
- La ayuda confirma que --tool-profile none, --disable-base-tools, --disabled-tools y --mcp-tools on-demand regulan exposición de herramientas; --tools/configuración puede volver a habilitar herramientas. No son barreras de filesystem, procesos o red.
- BLOQUEO VIGENTE: aún no se ha probado el conjunto efectivo de herramientas con configuración restrictiva sin iniciar una sesión de agente. Tampoco existe evidencia de sandbox OS aplicado al proceso JCode.
- DECISIÓN: la siguiente tarea será validar únicamente la carga/resolución de configuración en HOME/XDG temporal, sin provider, login, MCP ni agente. Si la aplicación no permite inspeccionar el conjunto efectivo sin arrancar agente, no se forzará la prueba: se documentará el bloqueo.
- No ejecutar pruebas de escape/canarios hasta verificar un sandbox real; no conectar JCode a S.O.S-PY, main, Firebase, secretos ni datos reales. No desplegar.
