

## CI Android — DSL AGP 9 (2027-01-01)
- Run `53184261595`: `pub get`, `flutter analyze` y 41 tests SUCCESS; build APK FAILURE y artifact SKIPPED.
- Causa confirmada en `android/app/build.gradle.kts`: AGP 9.1.1/KGP 2.4.10 rechazan como errores de compilación las APIs legacy `Project.android(Action<BaseAppModuleExtension>)`, `kotlinOptions` y `jvmTarget`.
- Se migró el script a `ApplicationExtension` y Kotlin `compilerOptions` en commit `21e1538d0539c9e49b305b591dfafef6e37b5121`.
- Estado: corrección aplicada, todavía no validada por CI. No fusionar PR #14 ni declarar APK disponible hasta build y artifact SUCCESS.

## Android ciudadano — actualización de diagnóstico (2027-01-01)
- El run `53184677601` confirma `pub get`, `flutter analyze` y `flutter test` correctos; build APK falla porque no encuentra `FlutterFirebaseFunctionsPlugin` durante `compileDebugJavaWithJavac`.
- Causa probable identificada en la configuración del proyecto: `android.builtInKotlin=false` desactivaba la capacidad Kotlin integrada que AGP 9 y FlutterFire actual requieren. Se retiró junto con `android.newDsl=false`.
- Corrección publicada en `fix/citizen-flutter-341-ci`, commit `9a067daf9ddabecd00de6da5c1a4d352907095bf`. CI posterior pendiente; no declarar APK listo hasta validar artefacto.
