package com.moneyspending.money_spending.notification

import android.app.Notification
import android.app.PendingIntent
import android.content.Intent
import android.os.Build
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import com.moneyspending.money_spending.MainActivity

/**
 * Listens for payment notifications from WeChat, Alipay, and bank apps.
 *
 * Requires user-granted Notification Access permission.
 * Extracts transaction info and sends to Flutter via EventChannel.
 *
 * Spec section 9.4 - Android 通知监听模块
 */
class ExpenseNotificationListenerService : NotificationListenerService() {

    companion object {
        // Target app package names (user-configurable)
        val TARGET_PACKAGES = setOf(
            "com.tencent.mm",           // 微信
            "com.eg.android.AlipayGphone", // 支付宝
        )

        // Additional bank app packages (examples, user can add more)
        val BANK_PACKAGES = setOf(
            "com.chinamworld.bocmbci",  // 中国银行
            "com.icbc",                 // 工商银行
            "com.ccb.longjiLife",       // 建设银行
            "com.android.bankabc",      // 农业银行
            "cmb.pb",                   // 招商银行
            "com.bankcomm.maidanba",    // 交通银行
            "com.cmbc.mbank",           // 民生银行
        )
    }

    override fun onCreate() {
        super.onCreate()
        // Start foreground service for persistence on Chinese ROMs
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val intent = Intent(this, MainActivity::class.java)
            val pendingIntent = PendingIntent.getActivity(
                this, 0, intent,
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
            )
            val notification = Notification.Builder(this, "notification_listener")
                .setContentTitle("自动记账运行中")
                .setContentText("正在监听支付通知")
                .setSmallIcon(android.R.drawable.ic_dialog_info)
                .setContentIntent(pendingIntent)
                .setOngoing(true)
                .build()
            startForeground(1001, notification)
        }
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        super.onNotificationPosted(sbn)
        if (sbn == null) return

        val packageName = sbn.packageName
        if (packageName !in TARGET_PACKAGES && packageName !in BANK_PACKAGES) {
            return
        }

        val notification = sbn.notification ?: return
        val extras = notification.extras
        val title = extras.getString(Notification.EXTRA_TITLE) ?: ""
        val content = extras.getString(Notification.EXTRA_TEXT) ?: ""
        if (title.isBlank() && content.isBlank()) return

        // Parse the notification
        val amount = NotificationParser.extractAmount(title, content) ?: return
        val merchant = NotificationParser.extractMerchant(title, content)
        val (type, confidence) = NotificationClassifier.classify(title, content)

        if (type == "unknown" || confidence < 0.5) return

        // Build structured transaction
        val transaction = mapOf(
            "amount" to amount,
            "merchant" to (merchant ?: ""),
            "time" to sbn.postTime,
            "sourceApp" to getAppName(packageName),
            "sourcePackage" to packageName,
            "transactionType" to type,
            "rawTitle" to title,
            "rawContent" to content,
            "confidence" to confidence,
        )

        // Send to Flutter
        NotificationEventChannel.sendTransaction(transaction)
    }

    override fun onNotificationRemoved(sbn: StatusBarNotification?) {
        // Not needed for our use case
    }

    private fun getAppName(packageName: String): String {
        return when (packageName) {
            "com.tencent.mm" -> "微信"
            "com.eg.android.AlipayGphone" -> "支付宝"
            else -> packageName.substringAfterLast(".")
        }
    }
}
