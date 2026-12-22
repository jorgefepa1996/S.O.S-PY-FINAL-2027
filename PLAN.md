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
- [ ] Auditar configuración, dependencias, pruebas y archivos de ambas apps; revisar manualmente configuración Firebase/servicios y reglas de exclusión antes de importar.
- [ ] Preparar una migración controlada de las apps al repositorio nuevo, sin secretos ni datos personales.
- [ ] Ejecutar análisis y pruebas Flutter/Dart en GitHub Actions.
- [ ] Compilar la aplicación Android y corregir cualquier fallo antes de continuar.

## Decisiones
- El repositorio nuevo es la fuente de trabajo: `jorgefepa1996/S.O.S-PY-FINAL-2027`.
- El primer workflow no instala dependencias ni usa secretos: sólo verifica la asignación de un runner GitHub-hosted.
- El ZIP maestro es íntegro y coincide con el SHA-256 registrado.
- La revisión de secretos realizada es heurística, no una auditoría exhaustiva; no se autoriza todavía publicar el contenido completo.
- El ZIP no contiene metadatos `.git`; por tanto, su historial Git no puede verificarse desde este archivo.
- No se copiará código hasta terminar la revisión de configuración, dependencias, pruebas y exclusiones.
- La asignación de runner está comprobada para este job; aún no está validado el pipeline Flutter/Android.

## Próxima tarea atómica
Auditar los manifiestos `pubspec.yaml`, configuración de servicios/Firebase, estructura de pruebas y archivos de exclusión de las dos apps para definir exactamente qué se puede migrar de forma segura.
