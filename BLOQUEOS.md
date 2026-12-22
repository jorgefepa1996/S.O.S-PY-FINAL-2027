# BLOQUEOS — S.O.S-PY-FINAL-2027

## GitHub Actions — 2026-12-22
- Repositorio público y propiedad de `jorgefepa1996`: verificado.
- Workflow `.github/workflows/runner-health.yml`: activo.
- Run `51159732509`: `completed / success`.
- Job `158001536424`: `completed / success`.
- Runner asignado: `GitHub Actions 1000000000`, grupo `GitHub Actions`, etiqueta `ubuntu-latest`.
- Los pasos de preparación, reporte de asignación y cierre finalizaron correctamente.

## Estado del bloqueo de runners
No hay un bloqueo de asignación en la prueba mínima realizada. Esto demuestra que un runner GitHub-hosted puede ejecutar jobs en este repositorio. No demuestra aún que el pipeline Flutter/Android compile ni que todos los runners/colas estén disponibles permanentemente.

## Fuente maestra — 2026-12-22
- ZIP `DOC-20261220-WA0021.zip` localizado en la Biblioteca y materializado correctamente.
- SHA-256 verificado: `e494314b13767517561d65090e03a114146a8fc09c69e2b0c1243f1cbbb86dfc`; integridad ZIP: PASS.
- Inventariadas las apps Flutter ciudadana (208 archivos) y policial (10 archivos).
- Revisión heurística inicial: sin archivos de claves/secretos por nombre ni patrones de alta confianza de llaves privadas/tokens en los archivos de texto examinados. Una coincidencia de contraseña fue un falso positivo de una regla de validación de formulario.
- Limitación: esta búsqueda heurística no garantiza ausencia de credenciales. El ZIP no contiene directorios/metadatos `.git`, por lo que no se puede auditar historial Git con esta fuente.

## Pendiente técnico
Antes de importar, auditar configuración Firebase/servicios, dependencias, pruebas y exclusiones. Mantener fuera del repositorio público cualquier clave privada, token, credencial, keystore de firma y dato personal. No afirmar que el pipeline Flutter/Android está validado hasta ejecutarlo en Actions.

 
## Verificación ampliada de Actions — 2026-12-22
- La API de GitHub registra 9 ejecuciones del workflow `.github/workflows/runner-health.yml`; las 9 terminaron `completed / success`.
- Las nueve ejecuciones corresponden al mismo workflow de diagnóstico de runner, no a nueve agentes distintos ni a ocho pipelines Flutter/Dart.
- El workflow contiene un solo job (`Verify GitHub-hosted runner`) sobre `ubuntu-latest` y tres pasos. No instala Flutter/Dart, no ejecuta `flutter analyze`, `dart analyze`, `flutter test` ni compila Android.
- El directorio `.github/workflows` contiene únicamente `runner-health.yml`. La raíz del repositorio todavía no contiene las dos apps; el código permanece en el ZIP maestro y está pendiente de migración segura.
- Conclusión: la asignación básica de runner está resuelta y repetidamente comprobada. No está demostrado que los ocho agentes/controles Flutter-Dart estén configurados o corriendo. Tampoco puede afirmarse que todos los errores estén corregidos: todavía no se ejecutó el conjunto de validaciones sobre el código dentro de este repositorio.

 
## Auditoría de las dos aplicaciones Flutter — 2026-12-22
- App ciudadana `mobile/panic_button_flutter-master`: 208 archivos; tiene `pubspec.yaml`, `pubspec.lock`, scaffold Android/iOS y dos archivos de prueba Dart. No se detectaron archivos de secretos por nombre en esta app.
- Bloqueo de compilación ciudadano: `lib/main.dart` importa `lib/firebase_options.dart`, pero el archivo no existe en la fuente maestra. Android aplica el plugin Google Services y no incluye `google-services.json`. No se puede compilar correctamente hasta decidir/configurar Firebase por ambiente; no inventar IDs ni credenciales.
- Bloqueo de portabilidad ciudadano: `android/gradle.properties` contiene `org.gradle.java.home=C:\\Program Files\\Android\\Android Studio\\jbr`, ruta local Windows incompatible con runner Ubuntu. Debe eliminarse o parametrizarse de forma portable en una tarea de corrección posterior.
- Firma: no se encontró `key.properties` ni keystore. No configurar release firmado. La primera compilación CI debe ser debug sin firma de producción.
- App policial `mobile/police_response_app`: sólo 10 archivos; tiene `pubspec.yaml` y fuentes Dart, pero carece de `pubspec.lock`, pruebas, scaffold Android e iOS. Su README lo declara no ejecutable como proyecto Flutter completo. Hay script `scripts/bootstrap-police-platforms.sh` que genera scaffolds sin sobrescribir plataformas existentes.
- Bloqueo Firebase/backend policial: `Firebase.initializeApp()` necesita configuración nativa institucional ausente; la URL del servidor es el marcador `https://TU-SERVIDOR`. No inventar proyecto Firebase, package ID institucional ni endpoint.
- Archivos sensibles por nombre no encontrados en las dos apps: `.env`, service account, `google-services.json`, `GoogleService-Info.plist`, `key.properties`, `.jks`, `.keystore`. Esta búsqueda no certifica ausencia de secretos ocultos ni permite auditar historial Git, que no existe en el ZIP.
- Próximo paso: importar de forma segura la app ciudadana y conservar la app policial como fuente incompleta documentada hasta ejecutar el bootstrap y resolver configuración institucional. No afirmar aún que alguna de las dos compila.
