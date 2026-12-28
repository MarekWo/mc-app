package it.wojtaszek.mcapp

import android.Manifest
import android.app.LocaleManager
import android.app.NotificationManager
import android.content.ClipData
import android.content.ClipDescription
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Build
import android.os.CancellationSignal
import android.os.Handler
import android.os.LocaleList
import android.os.Looper
import android.os.PersistableBundle
import android.os.SystemClock
import android.view.WindowManager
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
        val location = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LOCATION_CHANNEL)
        locationChannel = location
        location.setMethodCallHandler { call, result ->
            when (call.method) {
                "current" -> currentLocation(result)
                "watch" -> watchLocation(call.argument<Boolean>("ask") == true, result)
                "unwatch" -> {
                    watchWanted = false
                    stopWatching()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SCREEN_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    // No screenshots, no recording, no picture in Recents.
                    "secure" -> {
                        if (call.arguments == true) window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        else window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        result.success(null)
                    }
                    "copySecret" -> {
                        copySecret(call.arguments as? String ?: "")
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        linkChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LINK_CHANNEL).also {
            it.setMethodCallHandler { call, result ->
                when (call.method) {
                    // The link the app was started with (cold start), once.
                    "initial" -> {
                        result.success(initialLink)
                        initialLink = null
                    }
                    else -> result.notImplemented()
                }
            }
        }
        initialLink = meshcoreLink(intent)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LANGUAGE_CHANNEL)
            .setMethodCallHandler { call, result ->
                // Android 13+ per-app language; before it: no such setting (null).
                if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
                    result.success(null)
                    return@setMethodCallHandler
                }
                val lm = getSystemService(LocaleManager::class.java)
                if (lm == null) {
                    result.success(null)
                    return@setMethodCallHandler
                }
                when (call.method) {
                    // "" none (the phone's), else language tags, comma-separated.
                    "get" -> result.success(lm.applicationLocales.toLanguageTags())
                    "set" -> {
                        val tag = call.arguments as? String ?: ""
                        lm.applicationLocales =
                            if (tag.isEmpty()) LocaleList.getEmptyLocaleList() else LocaleList.forLanguageTags(tag)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /** Android 13+ does not show what is copied this way. */
    private fun copySecret(text: String) {
        val clip = ClipData.newPlainText("", text)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            clip.description.extras = PersistableBundle().apply { putBoolean(ClipDescription.EXTRA_IS_SENSITIVE, true) }
        }
        getSystemService(ClipboardManager::class.java)?.setPrimaryClip(clip)
    }

    // ---- meshcore:// links (contacts shared from other apps or the camera)

    private var linkChannel: MethodChannel? = null
    private var initialLink: String? = null

    private fun meshcoreLink(i: Intent?): String? {
        if (i?.action != Intent.ACTION_VIEW) return null
        // Reopened from Recents after the process died: the same intent comes
        // again; the link was handled then.
        if (i.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return null
        val data = i.dataString ?: return null
        return if (data.startsWith("meshcore:", ignoreCase = true)) data else null
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val link = meshcoreLink(intent) ?: return
        linkChannel?.invokeMethod("link", link)
    }

    // ---- phone position (LocationManager, no Google Play services)

    private var locationChannel: MethodChannel? = null

    /** Who waits for the answer to the permission question. */
    private val pendingLocation = mutableListOf<() -> Unit>()

    private fun hasLocationPermission(): Boolean =
        checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED ||
            checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED

    private fun currentLocation(result: MethodChannel.Result) {
        askLocation {
            if (hasLocationPermission()) readLocation(result) else result.success(mapOf("error" to "denied"))
        }
    }

    /** Runs [then] after the user's answer; at once when there is nothing to ask. */
    private fun askLocation(then: () -> Unit) {
        if (hasLocationPermission()) {
            then()
            return
        }
        pendingLocation.add(then)
        if (pendingLocation.size > 1) return
        requestPermissions(
            arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION),
            LOCATION_REQUEST,
        )
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != LOCATION_REQUEST) return
        val waiting = pendingLocation.toList()
        pendingLocation.clear()
        waiting.forEach { it() }
    }

    // The own place on a map: every new position while Dart watches (a map in
    // front). GPS and network both; the network's is left out for a while
    // after one of the GPS, or the marker would jump between the two.

    private var watchWanted = false
    private var watcher: LocationListener? = null
    private var lastGps = 0L

    private fun watchLocation(ask: Boolean, result: MethodChannel.Result) {
        watchWanted = true
        val go = { result.success(watchWanted && hasLocationPermission() && startWatching()) }
        if (ask) askLocation(go) else go()
    }

    @Suppress("MissingPermission", "DEPRECATION")
    private fun startWatching(): Boolean {
        stopWatching()
        val lm = getSystemService(Context.LOCATION_SERVICE) as? LocationManager ?: return false
        // Every method overridden: see readLocation.
        val l = object : LocationListener {
            override fun onLocationChanged(location: Location) {
                if (watcher !== this) return
                val now = SystemClock.elapsedRealtime()
                if (location.provider == LocationManager.GPS_PROVIDER) lastGps = now
                else if (lastGps != 0L && now - lastGps < 20_000) return
                sendPosition(location)
            }
            override fun onProviderEnabled(p: String) {}
            override fun onProviderDisabled(p: String) {}
            @Deprecated("API < 29")
            override fun onStatusChanged(p: String?, status: Int, extras: android.os.Bundle?) {}
        }
        watcher = l
        lastGps = 0L
        // A provider that is off now reports once it is switched on.
        val on = listOf(LocationManager.GPS_PROVIDER, LocationManager.NETWORK_PROVIDER).filter {
            runCatching { lm.requestLocationUpdates(it, 2_000L, 5f, l, Looper.getMainLooper()) }.isSuccess
        }
        on.mapNotNull { runCatching { lm.getLastKnownLocation(it) }.getOrNull() }
            .filter { System.currentTimeMillis() - it.time < 120_000 }
            .maxByOrNull { it.time }
            ?.let { sendPosition(it) }
        if (on.isEmpty()) stopWatching()
        return on.isNotEmpty()
    }

    private fun sendPosition(l: Location) {
        locationChannel?.invokeMethod("position", mapOf("lat" to l.latitude, "lon" to l.longitude))
    }

    private fun stopWatching() {
        val l = watcher ?: return
        watcher = null
        val lm = getSystemService(Context.LOCATION_SERVICE) as? LocationManager
        runCatching { lm?.removeUpdates(l) }
    }

    override fun onDestroy() {
        watchWanted = false
        stopWatching()
        super.onDestroy()
    }

    @Suppress("MissingPermission", "DEPRECATION")
    private fun readLocation(result: MethodChannel.Result) {
        val lm = getSystemService(Context.LOCATION_SERVICE) as? LocationManager
        if (lm == null) {
            result.success(mapOf("error" to "unavailable"))
            return
        }
        val providers = listOf(LocationManager.GPS_PROVIDER, LocationManager.NETWORK_PROVIDER)
            .filter { runCatching { lm.isProviderEnabled(it) }.getOrDefault(false) }
        // A fix of the last two minutes is good enough to centre a map.
        val recent = providers.mapNotNull { runCatching { lm.getLastKnownLocation(it) }.getOrNull() }
            .filter { System.currentTimeMillis() - it.time < 120_000 }
            .maxByOrNull { it.time }
        if (recent != null) {
            result.success(mapOf("lat" to recent.latitude, "lon" to recent.longitude))
            return
        }
        val provider = providers.firstOrNull()
        if (provider == null) {
            result.success(mapOf("error" to "unavailable"))
            return
        }
        var done = false
        val handler = Handler(Looper.getMainLooper())
        var listener: LocationListener? = null
        fun finish(loc: Location?) {
            if (done) return
            done = true
            listener?.let { runCatching { lm.removeUpdates(it) } }
            if (loc == null) {
                result.success(mapOf("error" to "unavailable"))
            } else {
                result.success(mapOf("lat" to loc.latitude, "lon" to loc.longitude))
            }
        }
        val cancel = CancellationSignal()
        handler.postDelayed({
            cancel.cancel()
            // Nothing new in time: an older fix is better than none.
            finish(providers.mapNotNull { runCatching { lm.getLastKnownLocation(it) }.getOrNull() }.maxByOrNull { it.time })
        }, 20_000)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            lm.getCurrentLocation(provider, cancel, mainExecutor) { finish(it) }
        } else {
            // Every method overridden: before API 30 the other three are
            // abstract, and a lambda would crash when the provider toggles.
            val l = object : LocationListener {
                override fun onLocationChanged(location: Location) = finish(location)
                override fun onProviderEnabled(p: String) {}
                override fun onProviderDisabled(p: String) {}
                @Deprecated("API < 29")
                override fun onStatusChanged(p: String?, status: Int, extras: android.os.Bundle?) {}
            }
            listener = l
            lm.requestSingleUpdate(provider, l, Looper.getMainLooper())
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
        private const val LOCATION_CHANNEL = "mc_app/location"
        private const val LINK_CHANNEL = "mc_app/links"
        private const val LANGUAGE_CHANNEL = "mc_app/language"
        private const val SCREEN_CHANNEL = "mc_app/screen"
        private const val LOCATION_REQUEST = 4401
        // Keys of mc-webui android/src MainActivity (branch dev).
        private const val WRAPPER_PREFS = "MC_PREFS"
        private const val KEY_URL = "SERVER_URL"
        private const val KEY_HISTORY = "SERVER_HISTORY"
        private const val KEY_AUTH_USER = "AUTH_USER_"
        private const val KEY_AUTH_PASSWORD = "AUTH_PASSWORD_"
        private val OLD_CHANNELS = listOf("mc_webui_activity", "mc_webui_background")
    }
}
