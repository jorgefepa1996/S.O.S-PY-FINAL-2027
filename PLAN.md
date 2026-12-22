# PLAN — S.O.S-PY-FINAL-2027

## Objetivo inmediato
Restablecer una ejecución verificable de GitHub Actions en el repositorio propiedad de `jorgefepa1996`, y luego validar Flutter/Dart y la compilación Android.

## Estado
- [x] Crear el repositorio público `jorgefepa1996/S.O.S-PY-FINAL-2027`.
- [x] Confirmar propiedad y permisos de administrador de `jorgefepa1996`.
- [x] Revisar los archivos iniciales `README.md` y `.gitignore`; no contienen credenciales.
- [x] Añadir workflow mínimo `.github/workflows/runner-health.yml`.
- [x] Ejecutar el run `51159732509`: resultado `success`.
- [x] Confirmar asignación de runner: `GitHub Actions 1000000000`, etiqueta `ubuntu-latest`; los tres pasos finalizaron correctamente.
- [x] Localizar en la Biblioteca la fuente maestra `DOC-20261220-WA0021.zip`; el informe de recuperación registra 481 archivos y SHA-256 `e494314b13767517561d65090e03a114146a8fc09c69e2b0c1243f1cbbb86dfc`.
- [ ] Inspeccionar el ZIP y su historial; clasificar archivos sensibles y diferencias antes de migrar.
- [ ] Incorporar/verificar el código Flutter y Dart del proyecto.
- [ ] Ejecutar análisis y pruebas Flutter/Dart.
- [ ] Compilar la aplicación Android y corregir cualquier fallo antes de continuar.

## Decisiones
- El repositorio nuevo es la fuente de trabajo: `jorgefepa1996/S.O.S-PY-FINAL-2027`.
- El primer workflow no instala dependencias ni usa secretos: sólo verifica la asignación de un runner GitHub-hosted.
- No se copiará código de repositorios anteriores hasta inspeccionar su contenido e historial y detectar secretos.
- La asignación de runner está comprobada para este job; aún no está validado el pipeline Flutter/Android.
- La rama anterior `integration/source-import-2026-12-19` era una importación parcial de 91 archivos; no debe tratarse como copia completa del ZIP.

## Próxima tarea atómica
Materializar e inspeccionar `DOC-20261220-WA0021.zip`: verificar integridad, inventariar las dos aplicaciones Flutter, revisar secretos/configuraciones y preparar una migración segura sin sobrescribir ni publicar credenciales.
