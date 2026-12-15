// Enregistre chaque composant Maven réellement résolu pendant une
// compilation (ADR-087, MNT-007) : classpath des settings et des plugins,
// outillage AGP et Kotlin, configurations détachées, y compris dans les
// compilations incluses (SDK Flutter). Sortie au format gradle.lockfile,
// lue par OSV-Scanner. Chemin donné par la variable FA_RESOLVED_OUT
// (visible aussi des compilations incluses, contrairement à -P).
import java.nio.file.Files
import java.nio.file.Paths
import java.nio.file.StandardOpenOption

val out = System.getenv("FA_RESOLVED_OUT") ?: error("FA_RESOLVED_OUT manquant")

gradle.addListener(object : DependencyResolutionListener {
    override fun beforeResolve(dependencies: ResolvableDependencies) {}

    override fun afterResolve(dependencies: ResolvableDependencies) {
        val lines = dependencies.resolutionResult.allComponents
            .mapNotNull { it.id as? org.gradle.api.artifacts.component.ModuleComponentIdentifier }
            .map { "${it.group}:${it.module}:${it.version}=resolved\n" }
        if (lines.isEmpty()) return
        Files.write(
            Paths.get(out),
            lines.joinToString("").toByteArray(),
            StandardOpenOption.CREATE,
            StandardOpenOption.APPEND,
        )
    }
})
