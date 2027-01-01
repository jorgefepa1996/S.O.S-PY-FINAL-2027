

## Iteración Android ciudadana — migración de DSL AGP 9 (2027-01-01)
- [x] Run `53184261595`: dependencias, análisis y 41 tests SUCCESS; build APK FAILURE durante compilación del script Kotlin DSL.
- [x] Causa exacta: `android/app/build.gradle.kts` usa el acceso legacy `android { }` y `kotlinOptions`; con AGP 9.1.1/KGP 2.4.10 las deprecaciones de esa DSL se reportan como errores de compilación.
- [x] Migrado el bloque Android a `ApplicationExtension` y Kotlin JVM target a `compilerOptions`/ `JvmTarget.JVM_17`, conservando `minSdk = flutter.minSdkVersion` y configuración de firma.
- [ ] Ejecutar CI completo y confirmar APK + artifact SUCCESS antes de cerrar PR #14.

## Android CI — FlutterFire plugin registrant (2027-01-01)
- [x] Diagnóstico del run `53184677601`: `pub get`, análisis y 41 tests pasan; APK falla al compilar `GeneratedPluginRegistrant.java` porque no encuentra `FlutterFirebaseFunctionsPlugin`.
- [x] Corregida la configuración Android: retirados `android.builtInKotlin=false` y `android.newDsl=false`, incompatibles con la migración a AGP 9 y los plugins FlutterFire actuales que detectan Kotlin integrado.
- [ ] Ejecutar CI nuevamente y confirmar APK + artefacto descargable antes de cerrar PR #14.

## Toolchain Android — corrección de Kotlin integrado (2027-01-01)
- [x] Run `53187212280`: `pub get`, `flutter analyze` y `flutter test` SUCCESS; APK build FAILURE en `GeneratedPluginRegistrant.java` por clase FlutterFire Functions no encontrada.
- [x] Causa: retirar los flags legacy no activa por sí solo Kotlin integrado; Flutter 3.50 reintroduce `android.builtInKotlin=false` cuando falta la propiedad. El módulo app aún aplicaba `kotlin-android`.
- [x] Migrado `android/app/build.gradle.kts`: retirado `kotlin-android`, conservado `kotlin.compilerOptions`.
- [x] Configurado `android.builtInKotlin=true` y `android.newDsl=false` para mantener compatibilidad del build raíz con `BaseExtension`.
- [ ] Ejecutar CI nuevo y confirmar compilación APK y artefacto; no marcar como resuelto antes del resultado terminal.

## Ciudadano — retiro completo del modo demostración (2027-01-01)
- [x] Eliminado el selector demo/institucional del login.
- [x] Eliminado el servicio de autenticación local demo y sus pruebas.
- [x] Eliminadas las ramas demo de login, registro, sesión, biometría y logout en `AuthService`.
- [x] Arranque ciudadano inicializa Firebase y servicios institucionales directamente; eliminado el selector de política de arranque demo.
- [x] Eliminada la API de modo simulación de `StorageService`; se purga la preferencia legacy al iniciar.
- [x] Registro ciudadano sin banner demo; recuperación de contraseña usa el flujo institucional.
- [ ] CI Flutter sobre PR #17: analyze, tests, APK y artifact pendientes de resultado terminal.
