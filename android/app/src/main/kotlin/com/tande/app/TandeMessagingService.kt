package com.tande.app

import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage

/**
 * FCM entry points.
 *
 * With the app in the background or closed, Android displays the
 * `notification` payload itself, so [onMessageReceived] is only called in the
 * foreground. In that case the Supabase Realtime subscription already shows
 * the in-app toast; the event is forwarded anyway so a future UI can use it.
 */
class TandeMessagingService : FirebaseMessagingService() {
    override fun onNewToken(token: String) {
        PushBridge.tokenRefreshed(token)
    }

    override fun onMessageReceived(message: RemoteMessage) {
        PushBridge.messageReceived(message.data)
    }
}
