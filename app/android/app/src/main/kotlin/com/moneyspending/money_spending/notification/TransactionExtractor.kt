package com.moneyspending.money_spending.notification

/**
 * Structured transaction data extracted from a payment notification.
 */
data class ExtractedTransaction(
    val amount: Double,
    val merchant: String?,
    val time: Long, // epoch millis
    val sourceApp: String,
    val sourcePackage: String,
    val transactionType: String, // "expense", "income", "refund", "transfer"
    val rawTitle: String,
    val rawContent: String,
    val confidence: Double // 0.0 to 1.0
)
