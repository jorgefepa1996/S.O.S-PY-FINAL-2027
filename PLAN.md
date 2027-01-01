

## Iteración Android ciudadana — migración de DSL AGP 9 (2027-01-01)
- [x] Run `53184261595`: dependencias, análisis y 41 tests SUCCESS; build APK FAILURE durante compilación del script Kotlin DSL.
- [x] Causa exacta: `android/app/build.gradle.kts` usa el acceso legacy `android { }` y `kotlinOptions`; con AGP 9.1.1/KGP 2.4.10 las deprecaciones de esa DSL se reportan como errores de compilación.
- [x] Migrado el bloque Android a `ApplicationExtension` y Kotlin JVM target a `compilerOptions`/ `JvmTarget.JVM_17`, conservando `minSdk = flutter.minSdkVersion` y configuración de firma.
- [ ] Ejecutar CI completo y confirmar APK + artifact SUCCESS antes de cerrar PR #14.
