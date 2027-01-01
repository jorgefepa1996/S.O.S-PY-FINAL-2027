

## Tarea activa — DSL Android ciudadana AGP 9
- [x] Run `53184261595`: `pub get`, analyze y 41 tests SUCCESS; APK build FAILURE por errores de compilación Kotlin DSL en `android/app/build.gradle.kts`.
- [x] Migrar configuración Android a `ApplicationExtension` y Kotlin `compilerOptions`; preservar minSdk dinámico de Flutter y firma release existente.
- [ ] Validar en CI: APK debug y publicación del artifact deben terminar SUCCESS; si falla, corregir solo el primer error reproducible.

## Android ciudadano — corregir registración FlutterFire
- [x] Identificar el fallo exacto de compilación del plugin `cloud_functions` en `GeneratedPluginRegistrant.java`.
- [x] Habilitar Kotlin integrado y nueva DSL de AGP 9 eliminando los flags de desactivación heredados.
- [ ] Confirmar build APK y publicación de artefacto en CI.

## Ciudadano Android — migración AGP 9 / Kotlin integrado
- [x] Identificado que Flutter 3.50 reinyecta modo Kotlin legacy si `android.builtInKotlin` no está definido.
- [x] Retirado el plugin KGP del módulo de aplicación y habilitado Kotlin integrado.
- [ ] Confirmar CI: analyze, tests, APK y upload artifact.

## Ciudadano — modo institucional exclusivo
- [x] Retirar UI, servicio local demo y ramas demo de autenticación.
- [x] Forzar Firebase Auth/Firestore y servicios reales desde el arranque.
- [x] Borrar preferencia de simulación heredada y cubrir migración con test.
- [ ] Confirmar CI completo de PR #17 y corregir cualquier fallo.
- [ ] Validar Auth/Firestore/Cloud Functions reales y el endpoint backend autorizado.
