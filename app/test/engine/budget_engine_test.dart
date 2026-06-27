import 'package:flutter_test/flutter_test.dart';
import 'package:money_spending/core/engine/budget_engine.dart';
import 'package:money_spending/shared/models/enums.dart';

void main() {
  group('BudgetEngine', () {
    group('getSpendingBudget', () {
      test('should subtract savingTarget from totalBudget', () {
        expect(BudgetEngine.getSpendingBudget(5000, 2000), equals(3000));
      });

      test('should return 0 when savingTarget exceeds totalBudget', () {
        expect(BudgetEngine.getSpendingBudget(2000, 5000), equals(0));
      });

      test('should return totalBudget when savingTarget is 0', () {
        expect(BudgetEngine.getSpendingBudget(5000, 0), equals(5000));
      });
    });

    group('getRemainingBudget', () {
      test('should subtract spent from spending budget', () {
        expect(BudgetEngine.getRemainingBudget(3000, 1500), equals(1500));
      });

      test('should return negative when overspent', () {
        expect(BudgetEngine.getRemainingBudget(3000, 3500), equals(-500));
      });

      test('verification from spec 20.4', () {
        // 本月可花预算：3000，当前已支出：1500
        final remaining = BudgetEngine.getRemainingBudget(3000, 1500);
        expect(remaining, equals(1500));
      });
    });

    group('getDailyAvailable', () {
      test('should calculate daily available correctly', () {
        // spec example: 1500 / 15 = 100
        expect(BudgetEngine.getDailyAvailable(1500, 15), equals(100.0));
      });

      test('verification from spec 20.4', () {
        // 当前剩余预算：1500，剩余天数：15 → 日均可花：100
        final daily = BudgetEngine.getDailyAvailable(1500, 15);
        expect(daily, equals(100.0));
      });

      test('should return remaining when 0 days left', () {
        expect(BudgetEngine.getDailyAvailable(500, 0), equals(500));
      });

      test('should handle negative remaining', () {
        final daily = BudgetEngine.getDailyAvailable(-300, 15);
        expect(daily, equals(-20.0));
      });
    });

    group('getRecent7DayAvg', () {
      test('should calculate 7-day average', () {
        // spec example: 最近7天平均每天支出 92
        expect(BudgetEngine.getRecent7DayAvg(644), equals(92.0));
      });
    });

    group('getBudgetStatus', () {
      test('should return healthy when daily >= recent avg', () {
        expect(
          BudgetEngine.getBudgetStatus(
            remaining: 1500,
            dailyAvailable: 100,
            recent7DayAvg: 92,
            savingProgress: 0.5,
          ),
          equals(BudgetStatus.healthy),
        );
      });

      test('should return tight when daily < recent avg', () {
        expect(
          BudgetEngine.getBudgetStatus(
            remaining: 500,
            dailyAvailable: 33,
            recent7DayAvg: 92,
            savingProgress: 0.6,
          ),
          equals(BudgetStatus.tight),
        );
      });

      test('should return danger when saving target at risk', () {
        expect(
          BudgetEngine.getBudgetStatus(
            remaining: 500,
            dailyAvailable: 30,
            recent7DayAvg: 40,
            savingProgress: 0.2,
          ),
          equals(BudgetStatus.danger),
        );
      });

      test('should return overBudget when remaining is negative', () {
        expect(
          BudgetEngine.getBudgetStatus(
            remaining: -100,
            dailyAvailable: -10,
            recent7DayAvg: 50,
            savingProgress: 0,
          ),
          equals(BudgetStatus.overBudget),
        );
      });
    });

    group('buildSummary', () {
      test('should build complete summary correctly (spec 20.4 data)', () {
        final summary = BudgetEngine.buildSummary(
          totalBudget: 5000,
          savingTarget: 2000,
          spentSoFar: 1500,
          last7DaysTotal: 644, // ~92/day
        );

        expect(summary.spendingBudget, equals(3000));
        expect(summary.spentSoFar, equals(1500));
        expect(summary.remaining, equals(1500));
        expect(summary.dailyAvailable, greaterThan(0));
      });

      test('should handle no saving target', () {
        final summary = BudgetEngine.buildSummary(
          totalBudget: 4000,
          savingTarget: 0,
          spentSoFar: 2000,
          last7DaysTotal: 700,
        );

        expect(summary.spendingBudget, equals(4000));
        expect(summary.remaining, equals(2000));
        expect(summary.savingTarget, equals(0));
        expect(summary.savingProgress, equals(1.0));
      });
    });
  });
}
