package com.tande.app

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pendingPermission: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createNotificationChannel()
        // Cold start from a notification tap (the intent carries `route`).
        // Only on a fresh launch: a rotation recreates the activity with the
        // same intent, and the route was already consumed.
        if (savedInstanceState == null) {
            PushBridge.deliver(intent?.getStringExtra("route"))
            intent?.removeExtra("route")
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PushBridge.CHANNEL,
        )
        PushBridge.attach(this, channel) { result ->
            requestNotificationPermission(result)
        }
    }

    private fun requestNotificationPermission(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            result.success(true)
            return
        }
        // Ask once per install. Re-prompting on every resume is hostile; if
        // the user enables notifications later in Settings, the check above
        // catches it on the next launch.
        val prefs = getSharedPreferences(PUSH_PREFS, MODE_PRIVATE)
        if (prefs.getBoolean(PUSH_ASKED, false)) {
            result.success(false)
            return
        }
        // A resume while the dialog is open must not start a second request
        // (and leak the first Dart future): the in-flight one will answer.
        if (pendingPermission != null) {
            result.success(false)
            return
        }
        pendingPermission = result
        requestPermissions(
            arrayOf(Manifest.permission.POST_NOTIFICATIONS),
            NOTIFICATION_PERMISSION_REQUEST,
        )
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != NOTIFICATION_PERMISSION_REQUEST) return
        // Recorded only after the answer: a process death mid-dialog must not
        // mark the prompt as already shown.
        getSharedPreferences(PUSH_PREFS, MODE_PRIVATE)
            .edit()
            .putBoolean(PUSH_ASKED, true)
            .apply()
        pendingPermission?.success(
            grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED,
        )
        pendingPermission = null
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        PushBridge.deliver(intent.getStringExtra("route"))
        intent.removeExtra("route")
    }

    override fun onDestroy() {
        if (isFinishing) PushBridge.detach()
        super.onDestroy()
    }

    private fun createNotificationChannel() {
        val manager = getSystemService(NotificationManager::class.java) ?: return
        val channel = NotificationChannel(
            "inscriptions",
            getString(R.string.notification_channel_inscriptions),
            NotificationManager.IMPORTANCE_DEFAULT,
        ).apply {
            description = getString(R.string.notification_channel_inscriptions_description)
        }
        manager.createNotificationChannel(channel)
    }

    private companion object {
        const val NOTIFICATION_PERMISSION_REQUEST = 4301
        const val PUSH_PREFS = "tande_push"
        const val PUSH_ASKED = "notification_permission_asked"
    }
}
