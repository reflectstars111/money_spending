package com.moneyspending.money_spending

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import com.moneyspending.money_spending.notification.NotificationEventChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        NotificationEventChannel.register(flutterEngine)
    }
}
