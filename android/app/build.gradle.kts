import java.util.Properties

// Release signing: put android/key.properties (never commit it) next to this
// file with storePassword, keyPassword, keyAlias, storeFile. Without it the
// release build is signed with the debug key (fine for testing only).
val keyProps = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Firebase only when the owner has put google-services.json here (never in
// git). Without it the app builds and runs with push + crash reports off.
val hasFirebase = file("google-services.json").exists()
if (hasFirebase) {
    apply(plugin = "com.google.gms.google-services")
    apply(plugin = "com.google.firebase.crashlytics")
}

android {
    namespace = "lk.salora.pos"
    // 37 (not Flutter's 36): flutter_local_notifications 23 needs it. This
    // only changes which Android APIs the code may see; targetSdk stays 36.
    compileSdk = 37
    // Pinned = Flutter 3.47.5 default. CI caches exactly this NDK (.github/workflows/ci.yml).
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications needs java.time on old Androids.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "lk.salora.pos"
        // applicationId is final (company confirmed 2026-12-09): it can never change after the first Play upload.
        minSdk = flutter.minSdkVersion // 24
        // Pinned: Google Play needs API 36 for new apps and updates since 2026-08-31
        // (developer.android.com/google/play/requirements/target-sdk). Raise on purpose, then re-test.
        targetSdk = 36
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keyProps.containsKey("storeFile")) {
            create("release") {
                keyAlias = (keyProps["keyAlias"] as String).trim()
                keyPassword = (keyProps["keyPassword"] as String).trim()
                storeFile = file((keyProps["storeFile"] as String).trim())
                storePassword = (keyProps["storePassword"] as String).trim()
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (keyProps.containsKey("storeFile"))
                signingConfigs.getByName("release")
            else
                signingConfigs.getByName("debug")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
