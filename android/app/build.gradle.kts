plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing comes from environment variables (see README): the keystore
// and its passwords never enter the repository. Without them, release builds
// are signed with the debug key so `flutter run --release` still works.
val releaseKeystore: String? = System.getenv("BABYMELODIES_KEYSTORE")

android {
    // Same identifier as the published Xamarin and MAUI versions.
    namespace = "com.mircoso.babymelodies"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.mircoso.babymelodies"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (releaseKeystore != null) {
            create("release") {
                storeFile = file(releaseKeystore)
                storePassword = System.getenv("BABYMELODIES_KEYSTORE_PASS")
                keyAlias = System.getenv("BABYMELODIES_KEY_ALIAS")
                keyPassword = System.getenv("BABYMELODIES_KEY_PASS")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (releaseKeystore != null) "release" else "debug")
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
