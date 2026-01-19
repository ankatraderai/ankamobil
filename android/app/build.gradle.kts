plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

android {
    namespace = "com.wankar.kuricrypto"
    compileSdk = 36
    ndkVersion = "28.2.13676358"
    buildToolsVersion = "34.0.0"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.wankar.kuricrypto"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")

    // Firebase BoM - Manages Firebase dependency versions
    implementation(platform("com.google.firebase:firebase-bom:34.6.0"))

    // Firebase Analytics (optional but recommended)
    implementation("com.google.firebase:firebase-analytics")

    // Firebase Cloud Messaging - Required for push notifications
    implementation("com.google.firebase:firebase-messaging")

    // Force androidx.concurrent.futures dependency to resolve compatibility issues
    implementation("androidx.concurrent:concurrent-futures:1.1.0")
    implementation("androidx.concurrent:concurrent-futures-ktx:1.1.0")
    implementation("androidx.core:core:1.13.1")
}

configurations.all {
    resolutionStrategy {
        // Force single Tink version across all dependencies to avoid duplicate classes
        force("com.google.crypto.tink:tink-android:1.9.0")

        // Replace all tink-java requests with tink-android
        eachDependency {
            if (requested.group == "com.google.crypto.tink") {
                if (requested.name == "tink") {
                    useTarget("com.google.crypto.tink:tink-android:1.9.0")
                    because("Replace tink-java with tink-android to avoid duplicate classes")
                }
            }
        }
    }
}