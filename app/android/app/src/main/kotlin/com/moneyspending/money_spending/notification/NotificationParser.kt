package com.moneyspending.money_spending.notification

import java.util.regex.Pattern

/**
 * Parses notification text to extract amount, merchant, and time.
 *
 * Handles Chinese payment notification formats from:
 * - 微信支付 (WeChat Pay)
 * - 支付宝 (Alipay)
 * - 银行 App (Bank Apps)
 * - 信用卡 App (Credit Card Apps)
 */
object NotificationParser {

    // Amount patterns: ¥100.00, 100.00元, 100元, CNY 100.00, -100.00
    private val AMOUNT_PATTERNS = listOf(
        Pattern.compile("¥\\s*(\\d+(?:\\.\\d{1,2})?)"),
        Pattern.compile("￥\\s*(\\d+(?:\\.\\d{1,2})?)"),
        Pattern.compile("(\\d+(?:\\.\\d{1,2})?)\\s*元"),
        Pattern.compile("CNY\\s*(\\d+(?:\\.\\d{1,2})?)"),
        Pattern.compile("-(\\d+(?:\\.\\d{1,2})?)"),
        Pattern.compile("支出\\s*(\\d+(?:\\.\\d{1,2})?)"),
        Pattern.compile("付款\\s*(\\d+(?:\\.\\d{1,2})?)"),
        Pattern.compile("消费\\s*(\\d+(?:\\.\\d{1,2})?)"),
        Pattern.compile("收入\\s*(\\d+(?:\\.\\d{1,2})?)"),
        Pattern.compile("到账\\s*(\\d+(?:\\.\\d{1,2})?)"),
    )

    // Merchant extraction patterns
    private val MERCHANT_PATTERNS = listOf(
        Pattern.compile("商户[：:]\\s*(.+)"),
        Pattern.compile("收款方[：:]\\s*(.+)"),
        Pattern.compile("(.+?)\\s+成功付款"),
        Pattern.compile("(.+?)\\s+支付成功"),
        Pattern.compile("(.+?)-消费"),
    )

    /**
     * Extract amount from notification text.
     * Returns the first matched amount in yuan, or null.
     */
    fun extractAmount(title: String, content: String): Double? {
        val fullText = "$title $content"
        for (pattern in AMOUNT_PATTERNS) {
            val matcher = pattern.matcher(fullText)
            if (matcher.find()) {
                val amountStr = matcher.group(1) ?: continue
                return amountStr.toDoubleOrNull()
            }
        }
        return null
    }

    /**
     * Extract merchant name from notification text.
     */
    fun extractMerchant(title: String, content: String): String? {
        val fullText = "$title $content"
        for (pattern in MERCHANT_PATTERNS) {
            val matcher = pattern.matcher(fullText)
            if (matcher.find()) {
                return matcher.group(1)?.trim()?.take(50)
            }
        }
        // Fallback: use the notification title as merchant
        if (title.isNotBlank() && title.length < 40) {
            return title.trim()
        }
        return null
    }
}
