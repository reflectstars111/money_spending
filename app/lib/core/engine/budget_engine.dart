import 'package:money_spending/core/utils/date_utils.dart';
import 'package:money_spending/shared/models/enums.dart';

/// Result of budget calculation.
class BudgetSummary {
  final double totalBudget;
  final double savingTarget;
  final double spendingBudget;
  final double spentSoFar;
  final double remaining;
  final int remainingDays;
  final double dailyAvailable;
  final double recent7DayAvg;
  final double savingProgress; // 0.0 to 1.0
  final BudgetStatus status;

  const BudgetSummary({
    required this.totalBudget,
    required this.savingTarget,
    required this.spendingBudget,
    required this.spentSoFar,
    required this.remaining,
    required this.remainingDays,
    required this.dailyAvailable,
    required this.recent7DayAvg,
    required this.savingProgress,
    required this.status,
  });

  /// Whether the saving target can still be met.
  bool get canMeetSavingTarget => remaining >= 0;

  /// How much more can be saved beyond the target (if positive).
  double get extraSavingPotential =>
      remaining > 0 ? remaining : 0.0;
}

/// Budget calculation engine.
///
/// Implements the core formulas from spec sections 9.7 and 9.8:
///   spending_budget = total_budget - saving_target
///   remaining = spending_budget - spent_so_far
///   daily_available = remaining / remaining_days
class BudgetEngine {
  /// Calculate spending budget (可花预算).
  ///
  /// **Formula:** total_budget - saving_target
  ///
  /// Returns 0 if total_budget < saving_target (invalid config).
  static double getSpendingBudget(double totalBudget, double savingTarget) {
    if (totalBudget < savingTarget) return 0;
    return totalBudget - savingTarget;
  }

  /// Calculate remaining budget (当前剩余预算).
  ///
  /// **Formula:** spending_budget - spent_so_far
  static double getRemainingBudget(double spendingBudget, double spentSoFar) {
    return spendingBudget - spentSoFar;
  }

  /// Calculate remaining days in the current month.
  ///
  /// Uses today's date by default, or the provided [date].
  static int getRemainingDays(int year, int month) {
    return AppDateUtils.getRemainingDaysInMonth(DateTime.now());
  }

  /// Calculate how much can be spent per day for the rest of the month.
  ///
  /// **Formula:** remaining_budget / remaining_days
  ///
  /// Returns remaining_budget if remaining_days is 0 (last day of month).
  static double getDailyAvailable(double remaining, int remainingDays) {
    if (remainingDays <= 0) return remaining;
    return remaining / remainingDays;
  }

  /// Calculate recent 7-day average daily spending.
  ///
  /// **Formula:** sum_last_7_days / 7
  static double getRecent7DayAvg(double last7DaysTotal) {
    return last7DaysTotal / 7;
  }

  /// Determine the overall budget status.
  ///
  /// Rules (from spec section 10.2):
  /// - **healthy**: remaining > 0 AND daily_available >= recent_7day_avg
  /// - **tight**: remaining > 0 AND daily_available < recent_7day_avg
  /// - **danger**: remaining > 0 BUT saving_target is unreachable
  /// - **overBudget**: remaining < 0
  static BudgetStatus getBudgetStatus({
    required double remaining,
    required double dailyAvailable,
    required double recent7DayAvg,
    required double savingProgress,
  }) {
    if (remaining < 0) return BudgetStatus.overBudget;
    if (savingProgress < 0.5 && dailyAvailable < recent7DayAvg) {
      return BudgetStatus.danger;
    }
    if (dailyAvailable < recent7DayAvg) return BudgetStatus.tight;
    return BudgetStatus.healthy;
  }

  /// Build a complete budget summary.
  static BudgetSummary buildSummary({
    required double totalBudget,
    required double savingTarget,
    required double spentSoFar,
    required double last7DaysTotal,
    int? year,
    int? month,
  }) {
    final now = DateTime.now();
    final spendingBudget = getSpendingBudget(totalBudget, savingTarget);
    final remaining = getRemainingBudget(spendingBudget, spentSoFar);
    final remainingDays = AppDateUtils.getRemainingDaysInMonth(now);
    final dailyAvailable = getDailyAvailable(remaining, remainingDays);
    final recent7DayAvg = getRecent7DayAvg(last7DaysTotal);
    final savingProgress =
        savingTarget > 0 ? (totalBudget - spendingBudget - spentSoFar).clamp(0.0, 1.0) : 1.0;
    final status = getBudgetStatus(
      remaining: remaining,
      dailyAvailable: dailyAvailable,
      recent7DayAvg: recent7DayAvg,
      savingProgress: savingProgress,
    );

    return BudgetSummary(
      totalBudget: totalBudget,
      savingTarget: savingTarget,
      spendingBudget: spendingBudget,
      spentSoFar: spentSoFar,
      remaining: remaining,
      remainingDays: remainingDays,
      dailyAvailable: dailyAvailable,
      recent7DayAvg: recent7DayAvg,
      savingProgress: savingProgress,
      status: status,
    );
  }
}
