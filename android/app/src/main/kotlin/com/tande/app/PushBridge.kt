package com.tande.app

import android.content.Context
import com.google.firebase.FirebaseApp
import com.google.firebase.messaging.FirebaseMessaging
import io.flutter.plugin.common.MethodChannel

/**
 * Thin bridge between Dart and FCM.
 *
 * Only the token lifecycle and notification taps cross this boundary: while
 * the app is open the UI is driven by Supabase Realtime, and while it is
 * closed the OS shows the notification from the FCM payload. If
 * google-services.json is missing, Firebase never initializes and every
 * method degrades to "no token" instead of crashing.
 */
object PushBridge {
    const val CHANNEL = "tande/push"

    private var channel: MethodChannel? = null
    private var pendingRoute: String? = null
    private var dartReady = false

    fun attach(
        context: Context,
        methodChannel: MethodChannel,
        requestPermission: (MethodChannel.Result) -> Unit,
    ) {
        channel = methodChannel
        methodChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "ready" -> {
                    dartReady = true
                    result.success(takePendingRoute())
                }
                "requestPermission" -> requestPermission(result)
                "getToken" -> token(context, result)
                "deleteToken" -> {
                    if (hasFirebase(context)) {
                        FirebaseMessaging.getInstance().deleteToken()
                    }
                    result.success(null)
                }
                "getInitialRoute" -> result.success(takePendingRoute())
                "clearInitialRoute" -> {
                    pendingRoute = null
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    fun detach() {
        channel?.setMethodCallHandler(null)
        channel = null
        dartReady = false
    }

    private fun hasFirebase(context: Context): Boolean =
        FirebaseApp.getApps(context).isNotEmpty()

    private fun token(context: Context, result: MethodChannel.Result) {
        if (!hasFirebase(context)) {
            result.success(null)
            return
        }
        FirebaseMessaging.getInstance().token.addOnCompleteListener { task ->
            result.success(if (task.isSuccessful) task.result else null)
        }
    }

    private fun takePendingRoute(): String? {
        val route = pendingRoute
        pendingRoute = null
        return route
    }

    /** A notification tap: deliver now, or keep it for the cold start. */
    fun deliver(route: String?) {
        if (route.isNullOrEmpty()) return
        val current = channel
        if (dartReady && current != null) {
            current.invokeMethod("onTap", route)
        } else {
            pendingRoute = route
        }
    }

    fun tokenRefreshed(token: String) {
        channel?.invokeMethod("onToken", token)
    }

    fun messageReceived(data: Map<String, String>) {
        channel?.invokeMethod("onMessage", data)
    }
}
