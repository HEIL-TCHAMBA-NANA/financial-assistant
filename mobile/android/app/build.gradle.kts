import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Clé de signature release (US-145) : android/key.properties, hors dépôt.
val keyProperties = Properties()
val keyPropertiesFile: File = rootProject.file("key.properties")
val hasReleaseKey = keyPropertiesFile.exists()
if (hasReleaseKey) {
    keyPropertiesFile.inputStream().use { stream -> keyProperties.load(stream) }
}

android {
    namespace = "com.cloudnana.financialassistant"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.cloudnana.financialassistant"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Variantes (ADR-081) : bacs à sable Android distincts, donc bases, clés
    // Keystore et réglages séparés. Une installation dev ne peut ni écraser
    // ni ouvrir les données de production.
    flavorDimensions += "environment"
    productFlavors {
        create("dev") {
            dimension = "environment"
            applicationIdSuffix = ".dev"
            manifestPlaceholders["appLabel"] = "Financial Assistant DEV"
        }
        create("prod") {
            dimension = "environment"
            manifestPlaceholders["appLabel"] = "Financial Assistant"
        }
    }

    // Signature release (US-145, docs/security/RELEASE_SIGNING.md) : la clé
    // de production est créée par le propriétaire, hors dépôt. Sans
    // android/key.properties, l'APK release est signé avec la clé de debug :
    // il ne doit alors servir qu'aux tests, jamais avec des données réelles.
    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (hasReleaseKey) "release" else "debug")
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

// Verrouillage des dépendances distribuées dans l'APK release (ADR-071) :
// toute dérive par rapport à app/gradle.lockfile fait échouer la résolution.
// Régénérer après une mise à jour de Flutter, d'AGP ou d'un greffon :
//   ./gradlew :app:dependencies --configuration prodReleaseRuntimeClasspath --write-locks
//   ./gradlew :app:dependencies --configuration devReleaseRuntimeClasspath --write-locks
configurations.matching {
    it.name == "devReleaseRuntimeClasspath" || it.name == "prodReleaseRuntimeClasspath"
}.configureEach {
    resolutionStrategy.activateDependencyLocking()
}
