# PLAN — S.O.S-PY-FINAL-2027

## Objetivo
Integrar las aplicaciones de S.O.S.PY de forma segura y construir controles independientes en GitHub Actions para Dart, Flutter y Android.

## Estado verificado
- [x] Repositorio público creado: `jorgefepa1996/S.O.S-PY-FINAL-2027`.
- [x] Workflow mínimo de asignación de runner ejecutado con éxito nueve veces.
- [x] ZIP maestro `DOC-20261220-WA0021.zip` verificado: 8.991.621 bytes, 574 entradas, 481 archivos, SHA-256 `e494314b13767517561d65090e03a114146a8fc09c69e2b0c1243f1cbbb86dfc`.
- [x] App ciudadana inventariada: 208 archivos, `pubspec.yaml`, `pubspec.lock`, scaffold Android/iOS y dos archivos de pruebas.
- [x] Paquete de transferencia ciudadano generado y validado: `SOSPY-citizen-app-import.zip`, 1.414.203 bytes, 208 archivos; SHA-256 `3a2c0ca394bdced3dbe90465cba9e79c9cf2ab81032406f2561521bba9927f66`; prueba `unzip -t` PASS.
- [x] El paquete conserva `pubspec.lock` y las dos pruebas; elimina únicamente la asignación absoluta `org.gradle.java.home` de Windows y excluye configuraciones/secretos privados detectados.
- [x] App policial inventariada: 10 archivos; base incompleta sin scaffold Android/iOS, lockfile ni pruebas.
- [x] Reglas raíz de `.gitignore` reforzadas para excluir variables de entorno, configuración Firebase, service accounts y material de firma/llaves privadas.
- [ ] Transferir los 208 archivos de la app ciudadana al repositorio; el ZIP generado todavía no equivale a importación remota.
- [ ] Verificar el árbol remoto completo y preservar los dos tests y el lockfile.
- [ ] Incorporar scaffold policial con el script auditado, sin sobrescribir ni inventar configuración institucional.
- [ ] Crear ocho controles CI independientes y visibles; definir sus comandos según herramientas y configuración reales.
- [ ] Resolver configuración Firebase por secretos/configuración legítima y ejecutar análisis, pruebas y build Android debug.

## Hallazgos que condicionan la integración
- Ciudadana: `lib/main.dart` importa `lib/firebase_options.dart`, ausente del ZIP. No generar valores Firebase ficticios.
- Ciudadana: Google Services está aplicado en Gradle, pero no hay `google-services.json`. No incluirlo en el repositorio público.
- Ciudadana: `android/gradle.properties` fijaba `org.gradle.java.home` a una ruta Windows; la línea fue retirada del paquete para usar el JDK configurado por el runner.
- Ciudadana: firma release depende de `key.properties`; no hay keystore. La primera build debe ser debug, sin firma de producción.
- Policial: scaffold y configuración Firebase/backend institucional pendientes. URL actual `https://TU-SERVIDOR` es un marcador, no un endpoint utilizable.

## Decisiones
- No modificar lógica de negocio durante la importación.
- Mantener nombres y rutas de la fuente maestra: `mobile/panic_button_flutter-master/`.
- Excluir credenciales, datos personales, configuración Firebase específica y llaves de firma.
- No declarar CI verde hasta ejecutar los comandos reales sobre el código importado.
- El ZIP no contiene metadatos Git; no se puede reconstruir su historial de commits.

## Bloqueo operativo actual — 2026-12-22
El paquete ciudadano está generado y su integridad local está verificada. La integración GitHub disponible en esta sesión permite crear blobs/árboles y actualizar archivos de texto, pero no expone una operación para cargar directamente el ZIP binario desde el contenedor. Por eso la aplicación todavía NO está importada en GitHub. Se necesita una carga manual del ZIP o una vía de push Git autenticada. No se simula la importación ni se avanza al scaffold policial antes de verificar el árbol remoto.

## Próxima tarea atómica
Cargar `SOSPY-citizen-app-import.zip` mediante una vía de transferencia disponible y extraer sus 208 archivos en `mobile/panic_button_flutter-master/`; después verificar el inventario remoto, `pubspec.lock`, los dos tests y la corrección Java.
