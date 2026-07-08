package com.example.joyflow

import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import io.flutter.plugin.common.MethodChannel

class NotificationListener : NotificationListenerService() {

    companion object {
        var channel: MethodChannel? = null
    }

    override fun onNotificationPosted(sbn: StatusBarNotification) {
        val packageName = sbn.packageName
        val extras = sbn.notification.extras

        val title = extras.getCharSequence("android.title")?.toString() ?: ""
        val text = extras.getCharSequence("android.text")?.toString() ?: ""

        if (title.isEmpty() && text.isEmpty()) return

        val data = mapOf(
            "packageName" to packageName,
            "title" to title,
            "text" to text,
            "timestamp" to sbn.postTime
        )

        channel?.invokeMethod("onNotificationReceived", data)
    }

    override fun onNotificationRemoved(sbn: StatusBarNotification) {
    }
}