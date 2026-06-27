package com.moneyspending.money_spending.notification

import android.content.Context
import android.content.Intent
import android.provider.Settings
import android.content.ComponentName
import androidx.core.app.NotificationManagerCompat
import android.os.Build

/**
 * Helps check and guide the user to enable Notification Access permission.
 * Used by Flutter via MethodChannel to provide permission status and guidance.
 */
object PermissionHelper {

    private const val PERMISSION_CHANNEL = "com.moneyspending/notification_permission"

    /**
     * Check if the notification listener service is enabled.
     */
    fun isNotificationListenerEnabled(context: Context): Boolean {
        val enabledListeners = Settings.Secure.getString(
            context.contentResolver,
            "enabled_notification_listeners"
        ) ?: return false

        val serviceName = ComponentName(
            context,
            ExpenseNotificationListenerService::class.java
        ).flattenToString()

        return enabledListeners.contains(serviceName)
    }

    /**
     * Open system notification access settings.
     */
    fun openNotificationAccessSettings(context: Context) {
        val intent = Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        context.startActivity(intent)
    }
}
