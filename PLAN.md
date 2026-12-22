# PLAN — S.O.S-PY-FINAL-2027

## Objetivo
Integrar las aplicaciones de S.O.S.PY de forma segura y construir controles independientes en GitHub Actions para Dart, Flutter y Android.

## Estado verificado
- [x] Repositorio público y workflow mínimo de runner verificado en nueve ejecuciones exitosas.
- [x] ZIP maestro verificado: 8.991.621 bytes, 574 entradas, 481 archivos; SHA-256 `e494314b13767517561d65090e03a114146a8fc09c69e2b0c1243f1cbbb86dfc`.
- [x] App ciudadana preparada: `SOSPY-citizen-app-import.zip`, 208 archivos, 1.414.203 bytes; SHA-256 `3a2c0ca394bdced3dbe90465cba9e79c9cf2ab81032406f2561521bba9927f66`.
- [x] Reapertura, prueba ZIP y extracción temporal PASS: 208 archivos; `pubspec.yaml`, `pubspec.lock`, ambos tests Dart y `android/gradle.properties` presentes; ruta Java absoluta de Windows ausente.
- [x] `.gitignore` raíz reforzado para excluir secretos y conservar lockfiles.
- [ ] Publicar los 208 archivos bajo `mobile/panic_button_flutter-master/` y verificar el árbol remoto.
- [ ] Incorporar scaffold policial auditado.
- [ ] Crear ocho controles CI independientes.
- [ ] Resolver Firebase legítimamente y ejecutar análisis, pruebas y build Android debug.

## Hallazgos y decisiones
- `lib/main.dart` importa `lib/firebase_options.dart`, ausente; Android aplica Google Services pero falta `google-services.json`.
- No hay `key.properties` ni keystore; la primera build será debug, sin firma release.
- No inventar valores Firebase, endpoints, package IDs ni secretos.
- No modificar lógica de negocio durante la importación; excluir credenciales y configuración privada.
- El ZIP no contiene metadatos Git; no se reconstruye historial.

## Bloqueo operativo — 2026-12-22
Se verificó la alternativa de publicar por bloques. GitHub expone creación de blobs base64, árboles y commits, pero las herramientas GitHub están aisladas del sistema de archivos del contenedor donde está el ZIP extraído. No hay puente para transferir los bytes de los 208 archivos a esas llamadas. Además, el contenedor no resuelve `github.com` por DNS y no tiene credenciales Git configuradas. Dividir el ZIP en bloques no elimina estas limitaciones. La app ciudadana todavía NO está importada en GitHub; no se simula una carga parcial.

## Próxima tarea atómica
Habilitar un canal real de transferencia binaria/push autenticado entre el entorno de archivos y GitHub (por ejemplo, una sesión de navegador con carga de archivos o un cliente Git con autenticación ya autorizada). Después publicar los 208 archivos y verificar el árbol remoto antes de avanzar al scaffold policial.
