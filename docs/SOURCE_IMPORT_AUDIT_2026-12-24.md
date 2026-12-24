# Auditoría de fuentes integradas S.O.S-PY — 2026-12-24

## Fuentes recuperadas y verificadas

Se recuperaron desde la Biblioteca y se validó la integridad ZIP de las siguientes fuentes:

| Archivo | Tamaño | SHA-256 | Entradas |
|---|---:|---|---:|
| SOSPY_INTEGRADO_CONTINUIDAD_2026-12-21_V4_REAUDITADO.zip | 9,001,438 bytes | 0fbac6ebd709b295c38eec3480c9f9def1551b025c9a9c82b7d3dcf3f4913895 | 579 |
| emergency-dashboard-master.zip | 7,956,460 bytes | 2ef04c24499c82c93cbe777b3b2c81984c8bde204b9e7a8902754c7496c03cf4 | 138 |
| panic_button_flutter-master.zip | 1,508,489 bytes | 321bef363328dd346e78c6b03fd933692ea2f98108f7311918a92c9b45c96f76 | 282 |
| SOSPY-citizen-app-import.zip (v3) | 1,414,203 bytes | 3a2c0ca394bdced3dbe90465cba9e79c9cf2ab81032406f2561521bba9927f66 | 208 |

El ZIP integrado V4 re-auditado contiene 486 archivos (más entradas de directorio). El test de integridad ZIP no reportó archivos corruptos.

## Inventario real de componentes en V4

| Componente | Archivos | Evidencia de código |
|---|---:|---|
| Dashboard / centro de monitoreo | 198 | 35 archivos en src, 31 en tests, 30 en docs; frontend React/TypeScript, servidor Node, Socket.IO, gestión de incidentes, despacho, evidencias y persistencia |
| App ciudadana Flutter | 208 | 47 archivos Dart; proyecto Android/iOS y otras plataformas, servicios de autenticación, SOS, GPS, FCM, evidencia, conectividad y pantallas |
| App policial | 10 | 3 archivos Dart, pubspec, documentación y fragmentos XML; es un scaffold incompleto, NO un proyecto Android/iOS compilable |
| S.O.S.PY AI | Integrada en dashboard | Asistente React y políticas de contexto, fuentes, audio y permisos; no hay microservicio/modelo IA independiente ni proveedor institucional configurado |
| Backend / SQLite | Incluido en dashboard | server.js, database.js, políticas, migraciones y pruebas Node/SQLite |

No hay carpeta/servicio de IA autónomo en esta fuente. La IA está implementada parcialmente como asistente/políticas del dashboard y requiere configuración/validación del proveedor y del flujo operativo.

## Validación ejecutada localmente sobre V4

Comando: `bash scripts/verify-sospy.sh`.

Resultado reproducido el 2026-12-24:
- Sintaxis Node del backend: PASS.
- 19 scripts de pruebas Node: PASS.
- 11 scripts de pruebas SQLite/Python: PASS.
- TypeScript/React build: SKIP porque no se instalaron dependencias del dashboard en este entorno.
- Flutter analyze/build: SKIP porque Flutter SDK no está disponible en este entorno.

Los PASS se refieren al código del ZIP V4; no prueban todavía el contenido publicado en este repositorio ni el build de Android/iOS, Firebase/OpenAI reales, HTTP/E2E institucional ni dispositivos.

## Estado de publicación actual

Repositorio objetivo de esta iteración: `jorgefepa1996/S.O.S-PY-FINAL-2027`, base `main` en `1df8e14fe84f63092dd26e230efa36758833a5f1`.

Inventario de `main` consultado:
- 221 archivos.
- App ciudadana: 204 archivos.
- Dashboard: solo 3 archivos (package.json, package-lock.json y server/ENVIRONMENT.example).
- App policial: 0 archivos.
- Servidor raíz: 0 archivos.
- Hay 38 rutas con nombres relacionados con IA, pero no sustituyen el dashboard/backend ausente.

Por tanto, la fuente integrada V4 NO está publicada íntegramente en el repositorio objetivo. El hecho de que esté en la Biblioteca/ZIP no significa que esté integrada en GitHub.

## Bloqueos de integración identificados

1. El script `scripts/publish-to-github.sh` del ZIP está fijado al repositorio antiguo `Ferreira1823/S.O.S.-PY-FINAL` y rama `integration/source-import-2026-12-19`; no debe ejecutarse sin adaptar y revisar el destino.
2. La app policial contiene solamente un scaffold (10 archivos) y su propio README declara que faltan los proyectos nativos Android/iOS, wrapper Gradle, MainActivity, Xcode project y lockfile.
3. El build del dashboard y el análisis/build Flutter todavía no se reprodujeron sobre V4; faltan dependencias/SDK en el entorno local.
4. No hay un servicio IA separado; falta definir/validar proveedor, modelo, secretos y conexión real.
5. La integración al repositorio objetivo requiere comparar las rutas existentes, preservar las versiones actuales de ciudadanía y package manifests, excluir secretos/DB locales y publicar el conjunto de fuentes saneado en una rama de integración. No se permite sobrescribir archivos coincidentes sin diff semántico.

## Regla de medición

No asignar 0% a un componente solo porque falte en `main` si el ZIP fuente contiene implementación. Informar por separado: desarrollo en fuente, pruebas reproducidas, publicación en GitHub, integración entre componentes y validación operativa. No asignar 100% por presencia de archivos ni por pruebas unitarias aisladas.
