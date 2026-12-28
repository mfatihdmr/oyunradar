import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

// Upload keystore comes from android/keystore.properties (git-ignored). Paths in
// it resolve against android/app, e.g. storeFile=../keystores/oyunradar.jks
val keystoreProperties = Properties().apply {
    val file = rootProject.file("keystore.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

android {
    namespace = "com.fademstudio.oyunradar"
    compileSdk = 36
    // Shared by every plugin; a mismatch makes Gradle pick the lower one and fail.
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications requires desugaring for java.time on
        // API < 26 devices.
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.fademstudio.oyunradar"
        // AdMob's SDK requires API 23; Flutter's default of 21 is too low.
        minSdk = flutter.minSdkVersion
        // Google Play requires API 36 for new apps from 31 August 2026.
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // Passed to the manifest, so the AdMob app id lives in one place.
        // Build with: -PADMOB_APP_ID=ca-app-pub-XXXX~YYYY (plus the same value
        // as --dart-define=ADMOB_APP_ID, which the Dart side reads).
        manifestPlaceholders["admobAppId"] =
            (project.findProperty("ADMOB_APP_ID") as String?)
                ?: "ca-app-pub-3940256099942544~3347511713"
    }

    signingConfigs {
        create("release") {
            storeFile = keystoreProperties.getProperty("storeFile")?.let(::file)
            storePassword = keystoreProperties.getProperty("storePassword")
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            // R8 shrinks and obfuscates the AAB; plugins ship consumer keep
            // rules, so the defaults are enough. proguard-rules.pro is empty
            // but kept for app-specific rules if a plugin ever needs one.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

val productionAdmobAppId = Regex("^ca-app-pub-[0-9]{16}~[0-9]{10}$")
tasks.matching {
    it.name.contains("Release") &&
        (it.name.startsWith("assemble") || it.name.startsWith("bundle"))
}.configureEach {
    doFirst {
        val admobAppId = project.findProperty("ADMOB_APP_ID") as String?
        check(admobAppId != null && productionAdmobAppId.matches(admobAppId) &&
            !admobAppId.startsWith("ca-app-pub-3940256099942544")) {
            "Release builds require a production -PADMOB_APP_ID=ca-app-pub-XXXX~YYYY."
        }
        val storePath = keystoreProperties.getProperty("storeFile")
        check(!storePath.isNullOrBlank() && file(storePath).isFile) {
            "Release builds require android/keystore.properties with an existing storeFile."
        }
        for (key in listOf("storePassword", "keyAlias", "keyPassword")) {
            check(!keystoreProperties.getProperty(key).isNullOrBlank()) {
                "Release builds require $key in android/keystore.properties."
            }
        }
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}

flutter {
    source = "../.."
}
