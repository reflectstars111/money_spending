import 'package:drift/drift.dart';
import '../database.dart';
import '../tables/monthly_budget_table.dart';

part 'budget_dao.g.dart';

@DriftAccessor(tables: [MonthlyBudgets])
class BudgetDao extends DatabaseAccessor<AppDatabase> with _$BudgetDaoMixin {
  BudgetDao(super.db);

  /// Get budget for a specific year/month.
  Future<MonthlyBudget?> getBudget(String userId, int year, int month) {
    return (select(monthlyBudgets)
          ..where((b) =>
              b.userId.equals(userId) &
              b.deletedAt.isNull() &
              b.year.equals(year) &
              b.month.equals(month)))
        .getSingleOrNull();
  }

  /// Get all budgets for a user.
  Future<List<MonthlyBudget>> getAllBudgets(String userId) {
    return (select(monthlyBudgets)
          ..where((b) => b.userId.equals(userId) & b.deletedAt.isNull())
          ..orderBy([
            (b) => OrderingTerm.desc(b.year),
            (b) => OrderingTerm.desc(b.month),
          ]))
        .get();
  }

  /// Create a new budget (upsert - insert or replace).
  Future<void> upsertBudget({
    required String id,
    required String userId,
    required int year,
    required int month,
    required double totalBudget,
    double savingTarget = 0,
    required double spendingBudget,
    double safetyBalance = 0,
    String? remark,
  }) {
    return into(monthlyBudgets).insert(
      MonthlyBudgetsCompanion(
        id: Value(id),
        userId: Value(userId),
        year: Value(year),
        month: Value(month),
        totalBudget: Value(totalBudget),
        savingTarget: Value(savingTarget),
        spendingBudget: Value(spendingBudget),
        safetyBalance: Value(safetyBalance),
        remark: Value(remark),
        createdAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('pending_create'),
        version: const Value(1),
      ),
      mode: InsertMode.insertOrReplace,
    );
  }

  /// Soft-delete a budget.
  Future<void> softDeleteBudget(String id) {
    return (update(monthlyBudgets)..where((b) => b.id.equals(id))).write(
      MonthlyBudgetsCompanion(
        deletedAt: Value(DateTime.now()),
        syncStatus: const Value('pending_delete'),
      ),
    );
  }
}
