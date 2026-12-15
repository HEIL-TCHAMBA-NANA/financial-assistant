// MNT-007 (V0.2.2) : versions corrigées imposées dans l'outillage de
// compilation, à la place des exceptions de sécurité (BUILD_VULNERABILITIES).
// - BouncyCastle : bcprov 1.79 (Unified Test Platform) et 1.81 (AGP 8.13.1
//   déclaré par le buildscript de local_auth_android) → 1.87.
// - Netty : 4.1.93 et 4.1.110 (Unified Test Platform, jamais exécutée) →
//   4.1.142.Final.
// Aucun de ces composants n'est distribué dans l'APK (scan bloquant).
val patchedBouncyCastle = "1.87"
val patchedNetty = "4.1.142.Final"

fun ResolutionStrategy.usePatchedBuildTools() {
    eachDependency {
        if (requested.group == "org.bouncycastle" && requested.name.endsWith("-jdk18on")) {
            useVersion(patchedBouncyCastle)
            because("MNT-007 : GHSA-574f-3g2m-x479, GHSA-9pwp-9qqc-pr26")
        }
        if (requested.group == "io.netty" && requested.version?.startsWith("4.1.") == true) {
            useVersion(patchedNetty)
            because("MNT-007 : GHSA-c4c3-7fpv-j4q5")
        }
    }
}

allprojects {
    buildscript.configurations.configureEach { resolutionStrategy.usePatchedBuildTools() }
    configurations.configureEach { resolutionStrategy.usePatchedBuildTools() }
    // Les configurations détachées créées par AGP échappent aux règles
    // ci-dessus ; une règle de métadonnées s'y applique aussi.
    dependencies.components.withModule("com.android.tools:sdk-common") {
        allVariants {
            withDependencies {
                filter { it.group == "org.bouncycastle" && it.name.endsWith("-jdk18on") }
                    .forEach { it.version { require(patchedBouncyCastle) } }
            }
        }
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
