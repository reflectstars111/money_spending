import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/engine/purchase_impact_engine.dart';
import '../../budget/providers/budget_provider.dart';

/// Purchase impact result provider.
final purchaseImpactProvider =
    FutureProvider.family<PurchaseImpactResult?, double>((ref, amount) async {
  final summary = await ref.watch(budgetSummaryProvider.future);
  if (summary == null) return null;

  return PurchaseImpactEngine.calculate(
    purchaseAmount: amount,
    currentRemaining: summary.remaining,
    remainingDays: summary.remainingDays,
    currentDailyAvailable: summary.dailyAvailable,
    recent7DayAvg: summary.recent7DayAvg,
    savingTarget: summary.savingTarget,
  );
});
