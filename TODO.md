

## Tarea activa — DSL Android ciudadana AGP 9
- [x] Run `53184261595`: `pub get`, analyze y 41 tests SUCCESS; APK build FAILURE por errores de compilación Kotlin DSL en `android/app/build.gradle.kts`.
- [x] Migrar configuración Android a `ApplicationExtension` y Kotlin `compilerOptions`; preservar minSdk dinámico de Flutter y firma release existente.
- [ ] Validar en CI: APK debug y publicación del artifact deben terminar SUCCESS; si falla, corregir solo el primer error reproducible.
