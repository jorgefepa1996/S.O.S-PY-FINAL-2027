# PLAN — S.O.S-PY-FINAL-2027

## Objetivo
Integrar las aplicaciones de S.O.S.PY de forma segura y construir controles independientes en GitHub Actions para Dart, Flutter y Android.

## Estado verificado
- [x] Repositorio público creado: `jorgefepa1996/S.O.S-PY-FINAL-2027`.
- [x] Workflow mínimo de asignación de runner ejecutado con éxito nueve veces.
- [x] ZIP maestro `DOC-20261220-WA0021.zip` verificado: 8.991.621 bytes, 574 entradas, 481 archivos, SHA-256 `e494314b13767517561d65090e03a114146a8fc09c69e2b0c1243f1cbbb86dfc`.
- [x] App ciudadana inventariada: 208 archivos, `pubspec.yaml`, `pubspec.lock`, scaffold Android/iOS y dos archivos de pruebas.
- [x] App policial inventariada: 10 archivos; base incompleta sin scaffold Android/iOS, lockfile ni pruebas.
- [x] Reglas raíz de `.gitignore` reforzadas para excluir variables de entorno, configuración Firebase, service accounts y material de firma/llaves privadas.
- [ ] Importar íntegramente la app ciudadana, preservando los 208 archivos elegibles y sus dos archivos de pruebas.
- [ ] Corregir sólo la ruta Java absoluta de Windows en `android/gradle.properties` durante la importación.
- [ ] Ejecutar validaciones de integridad y confirmar el árbol remoto completo.
- [ ] Incorporar scaffold policial con el script auditado, sin sobrescribir ni inventar configuración institucional.
- [ ] Crear ocho controles CI independientes y visibles; definir sus comandos según herramientas y configuración reales.
- [ ] Resolver configuración Firebase por secretos/configuración legítima y ejecutar análisis, pruebas y build Android debug.

## Hallazgos que condicionan la integración
- Ciudadana: `lib/main.dart` importa `lib/firebase_options.dart`, ausente del ZIP. No generar valores Firebase ficticios.
- Ciudadana: Google Services está aplicado en Gradle, pero no hay `google-services.json`. No incluirlo en el repositorio público.
- Ciudadana: `android/gradle.properties` fija `org.gradle.java.home` a una ruta Windows; debe retirarse para usar el JDK configurado por el runner.
- Ciudadana: firma release depende de `key.properties`; no hay keystore. La primera build debe ser debug, sin firma de producción.
- Policial: scaffold y configuración Firebase/backend institucional pendientes. URL actual `https://TU-SERVIDOR` es un marcador, no un endpoint utilizable.

## Decisiones
- No modificar lógica de negocio durante la importación.
- Mantener nombres y rutas de la fuente maestra: `mobile/panic_button_flutter-master/`.
- Excluir credenciales, datos personales, configuración Firebase específica y llaves de firma.
- No declarar CI verde hasta ejecutar los comandos reales sobre el código importado.
- El ZIP no contiene metadatos Git; no se puede reconstruir su historial de commits.

## Bloqueo operativo actual — 2026-12-22
La integración GitHub disponible en esta sesión permite crear blobs/árboles y actualizar archivos de texto, pero no expone una operación de carga de directorio/archivo binario desde el contenedor. No se pudo transferir el contenido local del ZIP al repositorio: la aplicación ciudadana todavía NO está importada. No se simula la importación ni se marca como completada. Se requiere habilitar una vía de push Git autenticada o una carga de archivos/directorio al repositorio.

## Próxima tarea atómica
Completar la transferencia real de `mobile/panic_button_flutter-master/` al repositorio (208 archivos elegibles), aplicar la única corrección de portabilidad indicada y verificar el árbol remoto contra el inventario local.
