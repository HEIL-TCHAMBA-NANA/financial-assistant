package com.cloudnana.financialassistant

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Bundle
import android.view.WindowManager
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
 */
class MainActivity : FlutterFragmentActivity() {
    private var channel: MethodChannel? = null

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
        // Diffusion système protégée : aucun export nécessaire.
        registerReceiver(screenOffReceiver, IntentFilter(Intent.ACTION_SCREEN_OFF))
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "financial_assistant/security",
        )
    }

    override fun onDestroy() {
        unregisterReceiver(screenOffReceiver)
        channel = null
        super.onDestroy()
    }
}
