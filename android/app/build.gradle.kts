import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// 署名鍵はリポジトリに置かない。このパスは各自の環境のもの。
// 無い場合（CI など）は debug 署名にフォールバックし、release ビルドだけが落ちないようにする。
val keystorePropertiesFile = File(
    System.getProperty("user.home"),
    ".config/stow-stack-send/keystore.properties"
)
val keystoreProperties = Properties()
val hasReleaseKey = keystorePropertiesFile.exists()
if (hasReleaseKey) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

android {
    namespace = "work.chromoly.stowstacksend"
    // flutter_local_notifications 23 が API 37 以上を要求する。
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    lint {
        // image_picker_android の lint が AGP 側のバグで落ちる（release の lintVital）。
        // リリースビルドは CI の analyze / test と端末テストで担保する。
        checkReleaseBuilds = false
        abortOnError = false
    }

    compileOptions {
        // flutter_local_notifications が java.time などを使うため desugaring が要る。
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "work.chromoly.stowstacksend"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // versionCode / versionName は pubspec.yaml の `version: 0.1.1+2` から来る。
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                storeFile = File(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (hasReleaseKey) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
