import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database.dart';
import '../../../core/database/daos/budget_dao.dart';
import '../../../core/engine/budget_engine.dart';
import '../../expense/providers/expense_provider.dart';
import '../../auth/auth_provider.dart';

String _userId(Ref ref) => ref.read(currentUserIdProvider);

/// Budget DAO provider.
final budgetDaoProvider = Provider<BudgetDao>((ref) {
  final db = ref.watch(databaseProvider);
  return BudgetDao(db);
});

/// Provider for current month budget.
final currentBudgetProvider = FutureProvider<MonthlyBudget?>((ref) {
  final dao = ref.watch(budgetDaoProvider);
  final now = DateTime.now();
  return dao.getBudget(_userId(ref), now.year, now.month);
});

/// Provider for budget summary (computed).
final budgetSummaryProvider = FutureProvider<BudgetSummary?>((ref) async {
  final budget = await ref.watch(currentBudgetProvider.future);
  if (budget == null) return null;

  final spent = await ref.watch(currentMonthExpenseTotalProvider.future);
  final last7Days = await ref.watch(last7DaysExpenseTotalProvider.future);

  return BudgetEngine.buildSummary(
    totalBudget: budget.totalBudget,
    savingTarget: budget.savingTarget,
    spentSoFar: spent,
    last7DaysTotal: last7Days,
  );
});
