package it.wojtaszek.mcapp

import android.app.NotificationManager
import android.content.Context
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WRAPPER_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "read" -> result.success(readWrapper())
                    "clearSecrets" -> {
                        clearWrapperSecrets()
                        result.success(null)
                    }
                    "deleteOldChannels" -> {
                        deleteWrapperChannels()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /**
     * What the mc-webui WebView app (the previous app under this application
     * id, ADR-005 point 4) saved: the current server address, the recent
     * addresses and the reverse-proxy logins per host. Empty in a build with
     * another application id, or when that app never ran here.
     */
    private fun readWrapper(): Map<String, Any?> {
        val prefs = getSharedPreferences(WRAPPER_PREFS, Context.MODE_PRIVATE)
        val history = mutableListOf<String>()
        prefs.getString(KEY_HISTORY, null)?.let { raw ->
            try {
                val a = JSONArray(raw)
                for (i in 0 until a.length()) {
                    val s = a.optString(i, "")
                    if (s.isNotEmpty()) history.add(s)
                }
            } catch (e: Exception) {
                // a broken list is not worth a crash
            }
        }
        val users = mutableMapOf<String, String>()
        val passwords = mutableMapOf<String, String>()
        for ((k, v) in prefs.all) {
            if (v !is String) continue
            when {
                k.startsWith(KEY_AUTH_USER) -> users[k.removePrefix(KEY_AUTH_USER)] = v
                k.startsWith(KEY_AUTH_PASSWORD) -> passwords[k.removePrefix(KEY_AUTH_PASSWORD)] = v
            }
        }
        return mapOf(
            "url" to prefs.getString(KEY_URL, null),
            "history" to history,
            "users" to users,
            "passwords" to passwords,
        )
    }

    /** The old app kept proxy passwords in plain preferences: drop them. */
    private fun clearWrapperSecrets() {
        val prefs = getSharedPreferences(WRAPPER_PREFS, Context.MODE_PRIVATE)
        val edit = prefs.edit()
        for (k in prefs.all.keys) {
            if (k.startsWith(KEY_AUTH_PASSWORD)) edit.remove(k)
        }
        edit.apply()
    }

    /** Notification channels of the old app, left over after the update. */
    private fun deleteWrapperChannels() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val nm = getSystemService(NotificationManager::class.java) ?: return
        for (id in OLD_CHANNELS) nm.deleteNotificationChannel(id)
    }

    companion object {
        private const val WRAPPER_CHANNEL = "mc_app/wrapper"
        // Keys of mc-webui android/src MainActivity (branch dev).
        private const val WRAPPER_PREFS = "MC_PREFS"
        private const val KEY_URL = "SERVER_URL"
        private const val KEY_HISTORY = "SERVER_HISTORY"
        private const val KEY_AUTH_USER = "AUTH_USER_"
        private const val KEY_AUTH_PASSWORD = "AUTH_PASSWORD_"
        private val OLD_CHANNELS = listOf("mc_webui_activity", "mc_webui_background")
    }
}
