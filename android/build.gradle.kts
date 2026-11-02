buildscript {
    repositories {
        google()
        mavenCentral()
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
        maven("https://jitpack.io")
        maven("https://storage.googleapis.com/download.flutter.io")
    }
}

subprojects {
    afterEvaluate {
        extensions.findByName("android")?.let { ext ->
            if (plugins.hasPlugin("com.android.library")) {
                ext.javaClass.getMethod("setCompileSdk", Integer::class.java)
                    .invoke(ext, 37)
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
