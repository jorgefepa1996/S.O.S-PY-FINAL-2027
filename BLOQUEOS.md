

## CI Android — DSL AGP 9 (2027-01-01)
- Run `53184261595`: `pub get`, `flutter analyze` y 41 tests SUCCESS; build APK FAILURE y artifact SKIPPED.
- Causa confirmada en `android/app/build.gradle.kts`: AGP 9.1.1/KGP 2.4.10 rechazan como errores de compilación las APIs legacy `Project.android(Action<BaseAppModuleExtension>)`, `kotlinOptions` y `jvmTarget`.
- Se migró el script a `ApplicationExtension` y Kotlin `compilerOptions` en commit `21e1538d0539c9e49b305b591dfafef6e37b5121`.
- Estado: corrección aplicada, todavía no validada por CI. No fusionar PR #14 ni declarar APK disponible hasta build y artifact SUCCESS.
