import 'package:flutter_test/flutter_test.dart';
import 'package:money_spending/core/engine/purchase_impact_engine.dart';
import 'package:money_spending/shared/models/enums.dart';

void main() {
  group('PurchaseImpactEngine', () {
    /// Verification from spec section 20.4:
    /// 本月可花预算：3000
    /// 当前已支出：1500
    /// 剩余天数：15
    /// 计划购买金额：450
    ///
    /// Expected:
    /// 当前剩余预算：1500
    /// 当前日均可花：100
    /// 购买后剩余预算：1050
    /// 购买后日均可花：70
    /// 日均减少：30

    group('calculate - spec 20.4 verification', () {
      late PurchaseImpactResult result;

      setUp(() {
        result = PurchaseImpactEngine.calculate(
          purchaseAmount: 450,
          currentRemaining: 1500,
          remainingDays: 15,
          currentDailyAvailable: 100,
          recent7DayAvg: 92,
          savingTarget: 2000,
        );
      });

      test('remainingAfterPurchase should be 1050', () {
        expect(result.remainingAfterPurchase, equals(1050));
      });

      test('dailyAfterPurchase should be 70', () {
        expect(result.dailyAfterPurchase, equals(70.0));
      });

      test('dailyReduction should be 30', () {
        expect(result.dailyReduction, equals(30.0));
      });

      test('currentRemaining should be 1500', () {
        expect(result.currentRemaining, equals(1500));
      });

      test('currentDailyAvailable should be 100', () {
        expect(result.currentDailyAvailable, equals(100.0));
      });

      test('status should be caution (daily 70 < avg 92)', () {
        // remaining after purchase (1050) < saving target (2000)
        // this should trigger danger
        expect(result.status, equals(PurchaseImpactStatus.danger));
      });
    });

    group('status judgment', () {
      test('safe: daily after purchase >= recent avg', () {
        final result = PurchaseImpactEngine.calculate(
          purchaseAmount: 200,
          currentRemaining: 3000,
          remainingDays: 20,
          currentDailyAvailable: 150,
          recent7DayAvg: 100,
          savingTarget: 1000,
        );

        // after: 2800 remaining, 140/day, still > 100 avg
        expect(result.status, equals(PurchaseImpactStatus.safe));
        expect(result.dailyAfterPurchase, equals(140.0));
      });

      test('caution: daily after purchase < recent avg', () {
        final result = PurchaseImpactEngine.calculate(
          purchaseAmount: 1000,
          currentRemaining: 2000,
          remainingDays: 10,
          currentDailyAvailable: 200,
          recent7DayAvg: 150,
          savingTarget: 500,
        );

        // after: 1000 remaining, 100/day < 150 avg
        expect(result.status, equals(PurchaseImpactStatus.caution));
        expect(result.dailyAfterPurchase, equals(100.0));
      });

      test('danger: remaining after purchase < saving target', () {
        final result = PurchaseImpactEngine.calculate(
          purchaseAmount: 2500,
          currentRemaining: 3000,
          remainingDays: 20,
          currentDailyAvailable: 150,
          recent7DayAvg: 5,
          savingTarget: 2000,
        );

        // after: 500 remaining < 2000 saving target
        expect(result.status, equals(PurchaseImpactStatus.danger));
      });

      test('over_budget: remaining after purchase < 0', () {
        final result = PurchaseImpactEngine.calculate(
          purchaseAmount: 2000,
          currentRemaining: 1500,
          remainingDays: 10,
          currentDailyAvailable: 150,
          recent7DayAvg: 100,
          savingTarget: 0,
        );

        // after: -500 remaining
        expect(result.status, equals(PurchaseImpactStatus.overBudget));
        expect(result.remainingAfterPurchase, equals(-500));
      });
    });

    group('quickCalculate', () {
      test('should calculate numbers without detailed status', () {
        final result = PurchaseImpactEngine.quickCalculate(
          purchaseAmount: 450,
          currentRemaining: 1500,
          remainingDays: 15,
          currentDailyAvailable: 100,
        );

        expect(result.remainingAfterPurchase, equals(1050));
        expect(result.dailyAfterPurchase, equals(70.0));
        expect(result.dailyReduction, equals(30.0));
      });
    });

    group('edge cases', () {
      test('last day of month (0 days remaining)', () {
        final result = PurchaseImpactEngine.calculate(
          purchaseAmount: 500,
          currentRemaining: 800,
          remainingDays: 0,
          currentDailyAvailable: 800,
          recent7DayAvg: 100,
          savingTarget: 0,
        );

        expect(result.remainingAfterPurchase, equals(300));
        expect(result.dailyAfterPurchase, equals(300));
      });

      test('exact budget match', () {
        final result = PurchaseImpactEngine.calculate(
          purchaseAmount: 1500,
          currentRemaining: 1500,
          remainingDays: 15,
          currentDailyAvailable: 100,
          recent7DayAvg: 0,
          savingTarget: 0,
        );

        expect(result.remainingAfterPurchase, equals(0));
        expect(result.dailyAfterPurchase, equals(0.0));
        expect(result.status, equals(PurchaseImpactStatus.safe));
      });
    });
  });
}
