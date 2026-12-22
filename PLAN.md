# PLAN — S.O.S-PY-FINAL-2027

## Objetivo inmediato
Restablecer una ejecución verificable de GitHub Actions en el repositorio propiedad de `jorgefepa1996`, y luego validar Flutter/Dart y la compilación Android.

## Estado
- [x] Crear el repositorio público `jorgefepa1996/S.O.S-PY-FINAL-2027`.
- [x] Confirmar propiedad y permisos de administrador de `jorgefepa1996`.
- [x] Revisar los archivos iniciales `README.md` y `.gitignore`; no contienen credenciales.
- [x] Añadir workflow mínimo `.github/workflows/runner-health.yml`.
- [x] Ejecutar el run `51159732509`: resultado `success`.
- [x] Confirmar asignación de runner: jobs exitosos en `ubuntu-latest`; la API registra nueve ejecuciones del workflow `runner-health.yml`, todas `completed/success` (nueve runs del mismo smoke test, no nueve agentes ni ocho pipelines Flutter/Dart).
- [x] Localizar y materializar la fuente maestra `DOC-20261220-WA0021.zip` desde la Biblioteca.
- [x] Verificar el ZIP: 8.991.621 bytes, 574 entradas, 481 archivos, `testzip=PASS` y SHA-256 `e494314b13767517561d65090e03a114146a8fc09c69e2b0c1243f1cbbb86dfc` (coincide con el informe previo).
- [x] Inventariar ambas aplicaciones Flutter: ciudadana `mobile/panic_button_flutter-master` (208 archivos) y policial `mobile/police_response_app` (10 archivos).
- [x] Ejecutar revisión heurística inicial de archivos/nombres sensibles: no aparecieron archivos típicos de claves/secretos ni coincidencias de alta confianza en patrones de tokens/llaves privadas; una coincidencia de contraseña fue un falso positivo de validación de formulario en `UserManagement.tsx`.
- [x] Auditar manifiestos, dependencias, pruebas, configuración Android/Firebase y exclusiones de ambas apps; documentar los bloqueos encontrados.
- [ ] Preparar una migración controlada de las apps al repositorio nuevo, sin secretos ni datos personales; separar la app ciudadana ejecutable de la base policial incompleta.
- [ ] Ejecutar análisis y pruebas Flutter/Dart en GitHub Actions.
- [ ] Compilar la aplicación Android y corregir cualquier fallo antes de continuar.

## Hallazgos de auditoría Flutter/Dart (2026-12-22)
- App ciudadana: 208 archivos, `pubspec.yaml` y `pubspec.lock` presentes, dos archivos de prueba Dart, `analysis_options.yaml` y scaffold Android/iOS existentes.
- App ciudadana: `lib/main.dart` importa `lib/firebase_options.dart`, pero ese archivo no existe en el ZIP. `android/app/build.gradle.kts` aplica Google Services sin que haya `google-services.json`. No se puede afirmar que compile tal como está.
- App ciudadana: `android/gradle.properties` fija `org.gradle.java.home` a una ruta absoluta de Windows (`C:\\Program Files\\Android\\Android Studio\\jbr`), no portable a runner Ubuntu.
- App ciudadana: la configuración de firma release depende de `key.properties`; no se encontró keystore ni propiedades de firma. El pipeline inicial debe limitarse a build debug sin secretos.
- App policial: 10 archivos, contiene `pubspec.yaml` y código `lib/`, pero no `pubspec.lock`, carpeta `test/` ni scaffold `android/`/`ios/`. README y `PLATFORM_BOOTSTRAP_STATUS.md` advierten que no es aún un proyecto Flutter ejecutable completo. Existe `scripts/bootstrap-police-platforms.sh`, que genera scaffolds Android/iOS sin sobrescribirlos.
- App policial: `Firebase.initializeApp()` requiere configuración nativa institucional que no está incluida. La URL del backend es un marcador `https://TU-SERVIDOR`.
- Revisión de nombres: no se encontraron archivos `.env`, service accounts, `google-services.json`, `GoogleService-Info.plist`, keystores ni `key.properties` en estas dos apps. Esto no sustituye un escaneo exhaustivo del contenido/historial.

## Decisiones
- El repositorio nuevo es la fuente de trabajo: `jorgefepa1996/S.O.S-PY-FINAL-2027`.
- El primer workflow no instala dependencias ni usa secretos: sólo verifica la asignación de un runner GitHub-hosted.
- El ZIP maestro es íntegro y coincide con el SHA-256 registrado.
- La revisión de secretos realizada es heurística, no una auditoría exhaustiva; no se autoriza todavía publicar el contenido completo.
- El ZIP no contiene metadatos `.git`; por tanto, su historial Git no puede verificarse desde este archivo.
- La auditoría inicial ya está completada; no se migrarán credenciales. La app ciudadana puede prepararse para CI debug tras corregir su configuración portable/Firebase; la app policial requiere scaffold y configuración institucional antes de compilar.
- La asignación de runner está comprobada para este job; aún no está validado el pipeline Flutter/Android.

## Próxima tarea atómica
Preparar la importación segura de la app ciudadana y aislar la base policial incompleta, conservando sus notas de bootstrap y sin inventar configuración Firebase institucional.
