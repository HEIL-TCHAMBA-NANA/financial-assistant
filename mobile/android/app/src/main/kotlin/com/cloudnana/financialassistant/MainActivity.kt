package com.cloudnana.financialassistant

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.Uri
import android.os.Bundle
import android.view.WindowManager
import androidx.activity.result.ActivityResultLauncher
import androidx.activity.result.contract.ActivityResultContracts
import java.io.File
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Activité principale (ADR-081).
 * - FragmentActivity : exigée par local_auth (BiometricPrompt).
 * - FLAG_SECURE pour toute variante autre que dev : écran masqué dans les
 *   applications récentes, captures et partage d'écran bloqués. Par défaut
 *   sécurisé : seule la variante « .dev » l'autorise.
 * - Extinction de l'écran signalée à Dart, qui verrouille la session.
 * - Sauvegarde et restauration (ADR-085) : le sélecteur de documents du
 *   système (Storage Access Framework) copie un fichier vers ou depuis
 *   l'emplacement choisi par le propriétaire. Aucune permission de stockage,
 *   aucun réseau.
 */
class MainActivity : FlutterFragmentActivity() {
    private var channel: MethodChannel? = null
    private var documents: MethodChannel? = null

    /** Demande en cours : fichier de l'application et réponse à Dart. */
    private var pendingPath: String? = null
    private var pendingResult: MethodChannel.Result? = null

    private lateinit var createDocument: ActivityResultLauncher<String>
    private lateinit var openDocument: ActivityResultLauncher<Array<String>>

    private val screenOffReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            if (intent.action == Intent.ACTION_SCREEN_OFF) {
                channel?.invokeMethod("screenOff", null)
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        if (!packageName.endsWith(".dev")) {
            window.setFlags(
                WindowManager.LayoutParams.FLAG_SECURE,
                WindowManager.LayoutParams.FLAG_SECURE,
            )
        }
        super.onCreate(savedInstanceState)
        createDocument = registerForActivityResult(
            ActivityResultContracts.CreateDocument("application/octet-stream"),
        ) { uri -> finish(uri, toDocument = true) }
        openDocument = registerForActivityResult(
            ActivityResultContracts.OpenDocument(),
        ) { uri -> finish(uri, toDocument = false) }
        // Diffusion système protégée : aucun export nécessaire.
        registerReceiver(screenOffReceiver, IntentFilter(Intent.ACTION_SCREEN_OFF))
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "financial_assistant/security",
        )
        documents = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "financial_assistant/documents",
        ).also { ch ->
            ch.setMethodCallHandler { call, result ->
                val path = call.argument<String>("path")
                if (path == null || pendingResult != null) {
                    result.error("BUSY_OR_INVALID", null, null)
                    return@setMethodCallHandler
                }
                when (call.method) {
                    "save" -> {
                        pendingPath = path
                        pendingResult = result
                        createDocument.launch(call.argument<String>("name") ?: "sauvegarde.fabackup")
                    }
                    "open" -> {
                        pendingPath = path
                        pendingResult = result
                        openDocument.launch(arrayOf("*/*"))
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    /** Copie hors du fil principal, puis réponse à Dart (false : annulé). */
    private fun finish(uri: Uri?, toDocument: Boolean) {
        val result = pendingResult ?: return
        val path = pendingPath
        pendingResult = null
        pendingPath = null
        if (uri == null || path == null) {
            result.success(false)
            return
        }
        Thread {
            val ok = try {
                val file = File(path)
                if (toDocument) {
                    contentResolver.openOutputStream(uri, "wt").use { out ->
                        file.inputStream().use { it.copyTo(out!!) }
                    }
                } else {
                    contentResolver.openInputStream(uri).use { input ->
                        file.outputStream().use { input!!.copyTo(it) }
                    }
                }
                true
            } catch (e: Exception) {
                null
            }
            runOnUiThread {
                if (ok == null) result.error("COPY_FAILED", null, null) else result.success(ok)
            }
        }.start()
    }

    override fun onDestroy() {
        unregisterReceiver(screenOffReceiver)
        channel = null
        documents?.setMethodCallHandler(null)
        documents = null
        super.onDestroy()
    }
}
