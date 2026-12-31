import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Signatur der Release-Fassung: `android/key.properties` (nicht eingecheckt).
// Ohne diese Datei gilt der Debug-Schlüssel des Rechners. Für den Store reicht
// das nicht, zum Ausprobieren schon.
val keystoreFile = rootProject.file("key.properties")
val keystore = Properties().apply {
    if (keystoreFile.exists()) keystoreFile.inputStream().use { load(it) }
}

android {
    namespace = "de.sman42.gc_wizard"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildFeatures {
        resValues = true
    }

    flavorDimensions += "channel"
    productFlavors {
        create("normal") {
            dimension = "channel"
            applicationId = "de.sman42.gc_wizard"
            resValue("string", "app_name", "GC Wizard")
        }
        create("gold") {
            dimension = "channel"
            applicationId = "de.sman42.gc_wizard_gold"
            resValue("string", "app_name", "GC Wizard Gold")
        }
        create("nightly") {
            dimension = "channel"
            applicationId = "de.sman42.gc_wizard_nightly"
            resValue("string", "app_name", "GC Wizard Nightly")
        }
    }

    signingConfigs {
        if (keystoreFile.exists()) {
            register("release") {
                keyAlias = keystore.getProperty("keyAlias")
                keyPassword = keystore.getProperty("keyPassword")
                storeFile = file(keystore.getProperty("storeFile"))
                storePassword = keystore.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
