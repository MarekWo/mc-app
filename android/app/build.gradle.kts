import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing lives outside the repository: a properties file with
// storeFile, keyAlias and (optionally) storeType. Passwords come from the
// environment (MC_APP_STORE_PASSWORD, MC_APP_KEY_PASSWORD), set for one build
// by tool/build_release.ps1, which asks for them; never write them into a file
// in this repository. Path: $MC_APP_SIGNING, else ~/.mc-app/signing.properties.
val signing = Properties().apply {
    val path = System.getenv("MC_APP_SIGNING")
        ?: "${System.getProperty("user.home")}/.mc-app/signing.properties"
    val f = file(path)
    if (f.isFile) f.inputStream().use { load(it) }
}
val storePasswordEnv: String? = System.getenv("MC_APP_STORE_PASSWORD")
val hasReleaseSigning = signing.getProperty("storeFile") != null && !storePasswordEnv.isNullOrEmpty()
if (signing.getProperty("storeFile") != null && !hasReleaseSigning) {
    logger.warn("mc-app: signing file found but MC_APP_STORE_PASSWORD is not set: " +
        "release builds are signed with the DEBUG key. Use tool/build_release.ps1.")
}

android {
    namespace = "it.wojtaszek.mcapp"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    buildFeatures {
        resValues = true
    }

    // Lint of a release build crashes under JDK 17 inside a plugin's sources
    // (List.removeLast, a JDK 21 method, in lint's own parser). flutter analyze
    // and the tests are the checks of this project.
    lint {
        checkReleaseBuilds = false
    }

    compileOptions {
        // flutter_local_notifications needs java.time on old Android versions
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Android 7+ (ADR-005 question 4)
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        // From pubspec.yaml (version: <name>+<code>). Play needs a code above
        // the wrapper's last one (6). Do not use --split-per-abi for a build
        // that goes to a phone: Flutter adds 1000 * ABI to the code, and the
        // Play build could then no longer install over it.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // dev: installs next to the published wrapper. prod: the application id of
    // the published wrapper (ADR-005 option A), so a Play update replaces it.
    flavorDimensions += "track"
    productFlavors {
        create("dev") {
            dimension = "track"
            applicationId = "it.wojtaszek.mcapp.dev"
            resValue("string", "app_name", "mc-app dev")
        }
        create("prod") {
            dimension = "track"
            applicationId = "it.wojtaszek.mc.wrapper"
            resValue("string", "app_name", "mc-app")
        }
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                storeFile = file(signing.getProperty("storeFile"))
                keyAlias = signing.getProperty("keyAlias")
                storePassword = storePasswordEnv
                keyPassword = System.getenv("MC_APP_KEY_PASSWORD") ?: storePasswordEnv
                signing.getProperty("storeType")?.let { storeType = it }
            }
        }
    }

    buildTypes {
        release {
            // Without the signing file and passwords (CI, a fresh checkout) a
            // release build is signed with the debug key: fine for testing,
            // refused by Play.
            signingConfig = if (hasReleaseSigning) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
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
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
