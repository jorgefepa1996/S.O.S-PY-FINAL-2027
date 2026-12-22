# BLOQUEOS — S.O.S-PY-FINAL-2027

## Importación de app ciudadana — 2026-12-22
- Paquete exacto: 208 archivos, 1.414.203 bytes; SHA-256 `3a2c0ca394bdced3dbe90465cba9e79c9cf2ab81032406f2561521bba9927f66`.
- Workflow `.github/workflows/import-citizen-zip.yml`: run `51169513204`, estado `completed/success`; los pasos de verificación/extracción y commit terminaron correctamente.
- Commit de importación: `d5e58e041dc6eb141c3298d6ac7be06f4c5aede1`.
- Verificados en la rama principal: `pubspec.yaml`, `pubspec.lock`, `test/shake_detector_test.dart` y `test/services/storage_service_outbox_test.dart`.
- El ZIP temporal fue retirado del repositorio tras la importación.
- La ejecución exitosa valida la transferencia e inventario del paquete; no equivale a pruebas Flutter ni build Android.

## Bloqueos técnicos de la app ciudadana
- `lib/main.dart` importa `lib/firebase_options.dart`, ausente.
- Android aplica Google Services, pero falta `google-services.json`.
- La ruta Java absoluta de Windows fue eliminada del paquete.
- No existe `key.properties` ni keystore; no intentar build release firmado.
- Pendiente ejecutar `flutter analyze`, `flutter test` y build Android debug en runner con Flutter instalado.

## Preparación de seguridad
- `.gitignore` raíz excluye secretos y configuraciones Firebase específicas, y conserva lockfiles.
- La búsqueda heurística no encontró archivos de secretos habituales en el paquete; no garantiza ausencia absoluta ni inspecciona historial Git.
- El repositorio es público: no subir secretos ni datos personales.

## Estado de la app policial
- `mobile/police_response_app`: 10 archivos, sin `pubspec.lock`, pruebas ni scaffold Android/iOS.
- `scripts/bootstrap-police-platforms.sh` genera plataformas sin sobrescribir carpetas existentes.
- Firebase institucional y endpoint backend no están configurados. `https://TU-SERVIDOR` es un marcador.
- No inventar project ID, package ID, endpoint, secretos ni credenciales.
