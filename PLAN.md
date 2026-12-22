# PLAN — S.O.S-PY-FINAL-2027

## Objetivo
Integrar las aplicaciones de S.O.S.PY de forma segura y construir controles independientes en GitHub Actions para Dart, Flutter y Android.

## Estado verificado
- [x] Repositorio público y workflow mínimo de runner verificado en nueve ejecuciones exitosas.
- [x] ZIP maestro verificado: 8.991.621 bytes, 574 entradas, 481 archivos; SHA-256 `e494314b13767517561d65090e03a114146a8fc09c69e2b0c1243f1cbbb86dfc`.
- [x] App ciudadana preparada: `SOSPY-citizen-app-import.zip`, 208 archivos, 1.414.203 bytes; SHA-256 `3a2c0ca394bdced3dbe90465cba9e79c9cf2ab81032406f2561521bba9927f66`.
- [x] Reapertura, prueba ZIP y extracción temporal PASS: 208 archivos; `pubspec.yaml`, `pubspec.lock`, ambos tests Dart y `android/gradle.properties` presentes; ruta Java absoluta de Windows ausente.
- [x] `.gitignore` raíz reforzado para excluir secretos y conservar lockfiles.
- [x] Workflow `.github/workflows/import-citizen-zip.yml` publicado: verifica SHA-256, cuenta 208 archivos, comprueba lockfile/tests y ausencia de la ruta Java Windows; después extrae y publica en la ruta de la app ciudadana.
- [ ] Subir `SOSPY-citizen-app-import.zip` a la raíz del repositorio mediante GitHub web; esperar y verificar el workflow de importación.
- [ ] Verificar el árbol remoto completo y preservar los dos tests y el lockfile.
- [ ] Incorporar scaffold policial auditado.
- [ ] Crear ocho controles CI independientes.
- [ ] Resolver Firebase legítimamente y ejecutar análisis, pruebas y build Android debug.

## Hallazgos y decisiones
- `lib/main.dart` importa `lib/firebase_options.dart`, ausente; Android aplica Google Services pero falta `google-services.json`.
- No hay `key.properties` ni keystore; la primera build será debug, sin firma release.
- No inventar valores Firebase, endpoints, package IDs ni secretos.
- No modificar lógica de negocio durante la importación; excluir credenciales y configuración privada.
- El ZIP no contiene metadatos Git; no se reconstruye historial.
- No crear otro repositorio: se conserva `jorgefepa1996/S.O.S-PY-FINAL-2027`.

## Validación pendiente
El workflow ya está publicado, pero todavía no se ha ejecutado: se activa únicamente cuando el ZIP exacto se suba a la raíz de `main`. Si el permiso de escritura de `GITHUB_TOKEN` está restringido por la configuración del repositorio, el run lo mostrará y habrá que ajustar ese permiso.

## Próxima tarea atómica
Subir el ZIP preparado a la raíz del repositorio y verificar que el workflow termine correctamente y que los 208 archivos queden publicados bajo `mobile/panic_button_flutter-master/`.
