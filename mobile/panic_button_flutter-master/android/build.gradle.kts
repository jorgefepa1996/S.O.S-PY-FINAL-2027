allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)

    // Parche para librerías antiguas que no especifican namespace (requerido por AGP 8+)
    afterEvaluate {
        if (project.hasProperty("android")) {
            val android = project.extensions.getByName("android")
            if (android is com.android.build.gradle.BaseExtension) {
                // Las dependencias AndroidX usadas por geocoding_android requieren API 34.
                // Esto afecta al SDK de compilación, no al minSdk ni al targetSdk de la app.
                android.compileSdkVersion(34)
                if (android.namespace == null) {
                    val manifestFile = project.file("src/main/AndroidManifest.xml")
                    if (manifestFile.exists()) {
                        val manifestContent = manifestFile.readText()
                        val packageMatch = Regex("package=\"([^\"]+)\"").find(manifestContent)
                        if (packageMatch != null) {
                            android.namespace = packageMatch.groupValues[1]
                        } else {
                            android.namespace = "com.example.panic_button_flutter.${project.name.replace("-", "_")}"
                        }
                    } else {
                        android.namespace = "com.example.panic_button_flutter.${project.name.replace("-", "_")}"
                    }
                }
            }
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
