package com.moneyspending.money_spending.notification

import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import android.os.Handler
import android.os.Looper

/**
 * EventChannel bridge: sends detected transactions from Android to Flutter.
 *
 * Flutter listens on channel "com.moneyspending/notification_transaction".
 * Each event is a Map<String, Any?> representing a parsed transaction.
 */
object NotificationEventChannel : EventChannel.StreamHandler {
    private const val CHANNEL = "com.moneyspending/notification_transaction"

    private var eventSink: EventChannel.EventSink? = null
    private val mainHandler = Handler(Looper.getMainLooper())

    fun register(flutterEngine: FlutterEngine) {
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setStreamHandler(this)
    }

    /**
     * Send a parsed transaction to Flutter.
     * Thread-safe: posts to main thread if called from background.
     */
    fun sendTransaction(data: Map<String, Any?>) {
        mainHandler.post {
            eventSink?.success(data)
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
    }
}
