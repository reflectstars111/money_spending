import 'package:money_spending/shared/models/enums.dart';

/// Result of purchase impact calculation.
class PurchaseImpactResult {
  /// 当前剩余预算
  final double currentRemaining;

  /// 当前日均可花
  final double currentDailyAvailable;

  /// 购买后剩余预算
  final double remainingAfterPurchase;

  /// 购买后日均可花
  final double dailyAfterPurchase;

  /// 日均可花减少金额
  final double dailyReduction;

  /// 购买影响状态
  final PurchaseImpactStatus status;

  /// 文字说明
  final String message;

  const PurchaseImpactResult({
    required this.currentRemaining,
    required this.currentDailyAvailable,
    required this.remainingAfterPurchase,
    required this.dailyAfterPurchase,
    required this.dailyReduction,
    required this.status,
    required this.message,
  });
}

/// Purchase impact calculation engine.
///
/// Implements the core formulas from spec section 9.9:
///   购买后剩余预算 = 当前剩余预算 - 商品价格
///   购买后日均可花 = 购买后剩余预算 / 本月剩余天数
///   日均可花减少金额 = 当前日均可花 - 购买后日均可花
///
/// Status judgment rules (from spec section 9.9):
///   1. safe: 购买后剩余 > 0 AND 买后日均可花 >= 最低日常开销
///   2. caution: 购买后剩余 > 0 BUT 买后日均可花 < 最近7天平均日支出
///   3. danger: 购买后剩余 > 0 BUT 影响存钱目标
///   4. over_budget: 购买后剩余 < 0
class PurchaseImpactEngine {
  /// Calculate the impact of a planned purchase on the monthly budget.
  static PurchaseImpactResult calculate({
    required double purchaseAmount,
    required double currentRemaining,
    required int remainingDays,
    required double currentDailyAvailable,
    required double recent7DayAvg,
    required double savingTarget,
  }) {
    // Core calculations
    final remainingAfterPurchase = currentRemaining - purchaseAmount;
    final dailyAfterPurchase = remainingDays > 0
        ? remainingAfterPurchase / remainingDays
        : remainingAfterPurchase;
    final dailyReduction = currentDailyAvailable - dailyAfterPurchase;

    // Status judgment
    final PurchaseImpactStatus status;
    final String message;

    if (remainingAfterPurchase < 0) {
      status = PurchaseImpactStatus.overBudget;
      message = '购买后本月预算将超支 ${(-remainingAfterPurchase).toStringAsFixed(2)} 元。'
          '建议推迟购买或调整预算。';
    } else if (savingTarget > 0 && remainingAfterPurchase < savingTarget) {
      status = PurchaseImpactStatus.danger;
      message = '购买后剩余预算将不足以完成存钱目标。\n'
          '建议推迟购买，或减少其他类别支出。';
    } else if (dailyAfterPurchase < recent7DayAvg) {
      status = PurchaseImpactStatus.caution;
      final reductionMsg = dailyReduction > 0
          ? '接下来每天可花金额将从 ${currentDailyAvailable.toStringAsFixed(0)} 元下降到 ${dailyAfterPurchase.toStringAsFixed(0)} 元。'
          : '';
      message = '${reductionMsg}你最近 7 天平均每天支出 ${recent7DayAvg.toStringAsFixed(0)} 元，'
          '购买后预算会偏紧。建议谨慎购买。';
    } else {
      status = PurchaseImpactStatus.safe;
      message = '购买后每天可花 ${dailyAfterPurchase.toStringAsFixed(0)} 元，预算健康，可以购买。';
    }

    return PurchaseImpactResult(
      currentRemaining: currentRemaining,
      currentDailyAvailable: currentDailyAvailable,
      remainingAfterPurchase: remainingAfterPurchase,
      dailyAfterPurchase: dailyAfterPurchase,
      dailyReduction: dailyReduction,
      status: status,
      message: message,
    );
  }

  /// Quick check: just calculate numbers without status judgment.
  static PurchaseImpactResult quickCalculate({
    required double purchaseAmount,
    required double currentRemaining,
    required int remainingDays,
    required double currentDailyAvailable,
  }) {
    final remainingAfterPurchase = currentRemaining - purchaseAmount;
    final dailyAfterPurchase = remainingDays > 0
        ? remainingAfterPurchase / remainingDays
        : remainingAfterPurchase;
    final dailyReduction = currentDailyAvailable - dailyAfterPurchase;

    return PurchaseImpactResult(
      currentRemaining: currentRemaining,
      currentDailyAvailable: currentDailyAvailable,
      remainingAfterPurchase: remainingAfterPurchase,
      dailyAfterPurchase: dailyAfterPurchase,
      dailyReduction: dailyReduction,
      status: remainingAfterPurchase >= 0
          ? PurchaseImpactStatus.safe
          : PurchaseImpactStatus.overBudget,
      message: '',
    );
  }
}
