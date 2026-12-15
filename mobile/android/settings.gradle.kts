pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

// MNT-007 (V0.2.2) : AGP, chargé par le bloc plugins ci-dessous, exécute
// BouncyCastle pour signer l'APK. Versions corrigées imposées (bcprov 1.80.2
// → 1.87). Voir aussi build.gradle.kts et BUILD_VULNERABILITIES.
buildscript {
    configurations.configureEach {
        resolutionStrategy.eachDependency {
            if (requested.group == "org.bouncycastle" && requested.name.endsWith("-jdk18on")) {
                useVersion("1.87")
                because("MNT-007 : GHSA-9pwp-9qqc-pr26, GHSA-574f-3g2m-x479")
            }
            if (requested.group == "io.netty" && requested.version?.startsWith("4.1.") == true) {
                useVersion("4.1.142.Final")
                because("MNT-007 : GHSA-c4c3-7fpv-j4q5")
            }
        }
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "9.1.0" apply false
    id("org.jetbrains.kotlin.android") version "2.4.0" apply false
}

include(":app")
