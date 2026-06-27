package com.moneyspending.money_spending.notification

/**
 * Classifies a notification as expense, income, refund, or internal transfer.
 *
 * Uses keyword matching rules from spec section 9.4:
 * - Contains "付款"/"消费"/"扣款"/"支付成功" → expense
 * - Contains "到账"/"收款"/"工资"/"转入" → income
 * - Contains "退款"/"退回" → refund
 * - Contains "信用卡还款"/"本人账户互转" → internal transfer
 */
object NotificationClassifier {

    private data class TypeRule(
        val type: String,
        val keywords: List<String>,
        val confidence: Double,
    )

    private val RULES = listOf(
        TypeRule("expense", listOf(
            "付款", "消费", "扣款", "支付成功", "支出", "缴费",
            "购买", "订单", "交易成功", "快捷支付", "已消费",
        ), 0.9),
        TypeRule("income", listOf(
            "到账", "收款", "工资", "转入", "入账", "收入",
            "奖金", "报销", "退款到账", "已到账",
        ), 0.9),
        TypeRule("refund", listOf(
            "退款", "退回", "返还", "退票",
        ), 0.85),
        TypeRule("transfer", listOf(
            "信用卡还款", "还款成功", "本人账户互转",
            "转账", "内部转账",
        ), 0.8),
    )

    /**
     * Classify the notification text.
     * Returns Pair(type, confidence) where type is "expense"/"income"/"refund"/"transfer"/"unknown".
     */
    fun classify(title: String, content: String): Pair<String, Double> {
        val fullText = "$title $content"

        var bestType = "unknown"
        var bestConfidence = 0.0

        for (rule in RULES) {
            val matchedCount = rule.keywords.count { fullText.contains(it) }
            if (matchedCount > 0) {
                // More keyword matches → higher confidence
                val adjustedConfidence = rule.confidence + (matchedCount - 1) * 0.03
                if (adjustedConfidence > bestConfidence) {
                    bestConfidence = adjustedConfidence.coerceAtMost(1.0)
                    bestType = rule.type
                }
            }
        }

        return Pair(bestType, bestConfidence)
    }
}
