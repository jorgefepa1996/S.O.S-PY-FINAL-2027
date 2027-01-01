

## Iteración Android ciudadana — migración de DSL AGP 9 (2027-01-01)
- [x] Run `53184261595`: dependencias, análisis y 41 tests SUCCESS; build APK FAILURE durante compilación del script Kotlin DSL.
- [x] Causa exacta: `android/app/build.gradle.kts` usa el acceso legacy `android { }` y `kotlinOptions`; con AGP 9.1.1/KGP 2.4.10 las deprecaciones de esa DSL se reportan como errores de compilación.
- [x] Migrado el bloque Android a `ApplicationExtension` y Kotlin JVM target a `compilerOptions`/ `JvmTarget.JVM_17`, conservando `minSdk = flutter.minSdkVersion` y configuración de firma.
- [ ] Ejecutar CI completo y confirmar APK + artifact SUCCESS antes de cerrar PR #14.

## Android CI — FlutterFire plugin registrant (2027-01-01)
- [x] Diagnóstico del run `53184677601`: `pub get`, análisis y 41 tests pasan; APK falla al compilar `GeneratedPluginRegistrant.java` porque no encuentra `FlutterFirebaseFunctionsPlugin`.
- [x] Corregida la configuración Android: retirados `android.builtInKotlin=false` y `android.newDsl=false`, incompatibles con la migración a AGP 9 y los plugins FlutterFire actuales que detectan Kotlin integrado.
- [ ] Ejecutar CI nuevamente y confirmar APK + artefacto descargable antes de cerrar PR #14.
