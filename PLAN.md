# PLAN — S.O.S-PY-FINAL-2027

## Objetivo
Integrar las aplicaciones de S.O.S.PY de forma segura y construir controles independientes en GitHub Actions para Dart, Flutter y Android.

## Estado verificado
- [x] Repositorio público y workflow mínimo de runner verificado.
- [x] ZIP maestro verificado: 8.991.621 bytes, 574 entradas, 481 archivos; SHA-256 `e494314b13767517561d65090e03a114146a8fc09c69e2b0c1243f1cbbb86dfc`.
- [x] Paquete ciudadano preparado y validado: 208 archivos; SHA-256 `3a2c0ca394bdced3dbe90465cba9e79c9cf2ab81032406f2561521bba9927f66`.
- [x] Workflow `.github/workflows/import-citizen-zip.yml` ejecutado con éxito (run `51169513204`): validó hash, 208 archivos, lockfile, dos tests y ruta Java.
- [x] App ciudadana importada en `mobile/panic_button_flutter-master/`; commit `d5e58e041dc6eb141c3298d6ac7be06f4c5aede1`.
- [x] Verificación remota: `pubspec.yaml`, `pubspec.lock`, `test/shake_detector_test.dart` y `test/services/storage_service_outbox_test.dart` presentes.
- [x] El ZIP de transferencia fue retirado del repositorio por el workflow tras la importación.
- [ ] Ejecutar `flutter analyze`, `flutter test` y build Android debug en CI; Flutter/Dart no están instalados en este entorno.
- [ ] Resolver configuración Firebase legítimamente: faltan `firebase_options.dart` y `google-services.json`.
- [ ] Incorporar scaffold policial auditado.
- [ ] Crear ocho controles CI independientes.

## Hallazgos y decisiones
- No existe `key.properties` ni keystore; no intentar build release firmado.
- No inventar valores Firebase, endpoints, package IDs ni secretos.
- No modificar lógica de negocio durante la importación; excluir credenciales y configuración privada.
- El ZIP no contiene metadatos Git; no se reconstruye historial.
- Se conserva el repositorio `jorgefepa1996/S.O.S-PY-FINAL-2027`.

## Próxima tarea atómica
Revisar el scaffold/configuración Flutter de la app ciudadana y preparar la primera validación real de `flutter analyze` y `flutter test`, documentando y corrigiendo los errores antes de avanzar.
