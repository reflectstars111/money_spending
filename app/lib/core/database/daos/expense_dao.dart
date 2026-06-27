import 'package:drift/drift.dart';
import '../database.dart';
import '../tables/expense_table.dart';

part 'expense_dao.g.dart';

@DriftAccessor(tables: [Expenses])
class ExpenseDao extends DatabaseAccessor<AppDatabase> with _$ExpenseDaoMixin {
  ExpenseDao(super.db);

  /// Get all expenses for a user, ordered by time descending.
  Future<List<Expense>> getAllExpenses(String userId) {
    return (select(expenses)
          ..where((e) => e.userId.equals(userId) & e.deletedAt.isNull())
          ..orderBy([(e) => OrderingTerm.desc(e.expenseTime)]))
        .get();
  }

  /// Get expenses for a specific month.
  Future<List<Expense>> getExpensesByMonth(
    String userId,
    int year,
    int month,
  ) {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0, 23, 59, 59);
    return (select(expenses)
          ..where((e) =>
              e.userId.equals(userId) &
              e.deletedAt.isNull() &
              e.expenseTime.isBetweenValues(start, end))
          ..orderBy([(e) => OrderingTerm.desc(e.expenseTime)]))
        .get();
  }

  /// Get expenses filtered by category.
  Future<List<Expense>> getExpensesByCategory(
    String userId,
    String categoryId,
  ) {
    return (select(expenses)
          ..where((e) =>
              e.userId.equals(userId) &
              e.deletedAt.isNull() &
              e.categoryId.equals(categoryId))
          ..orderBy([(e) => OrderingTerm.desc(e.expenseTime)]))
        .get();
  }

  /// Get a single expense by id.
  Future<Expense?> getExpenseById(String id) {
    return (select(expenses)..where((e) => e.id.equals(id)))
        .getSingleOrNull();
  }

  /// Create a new expense. Returns void (caller already has the id).
  Future<void> createExpense({
    required String id,
    required String userId,
    required double amount,
    required DateTime expenseTime,
    String? categoryId,
    String? accountId,
    String? merchant,
    String? sourceType,
    String? sourceApp,
    String? rawSummary,
    double? confidence,
    String? status,
    bool isBudgeted = true,
    bool isReimbursable = false,
    String? reimbursementStatus,
    String? dedupHash,
    String? remark,
  }) {
    return into(expenses).insert(
      ExpensesCompanion(
        id: Value(id),
        userId: Value(userId),
        amount: Value(amount),
        expenseTime: Value(expenseTime),
        categoryId: Value(categoryId),
        accountId: Value(accountId),
        merchant: Value(merchant),
        sourceType: Value(sourceType ?? 'manual'),
        sourceApp: Value(sourceApp),
        rawSummary: Value(rawSummary),
        confidence: Value(confidence),
        status: Value(status ?? 'confirmed'),
        isBudgeted: Value(isBudgeted),
        isReimbursable: Value(isReimbursable),
        reimbursementStatus: Value(reimbursementStatus),
        dedupHash: Value(dedupHash),
        remark: Value(remark),
        createdAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('pending_create'),
        version: const Value(1),
      ),
    );
  }

  /// Update an existing expense.
  Future<bool> updateExpense(ExpensesCompanion entry) {
    return update(expenses).replace(entry);
  }

  /// Soft-delete an expense.
  Future<void> softDeleteExpense(String id) {
    return (update(expenses)..where((e) => e.id.equals(id))).write(
      ExpensesCompanion(
        deletedAt: Value(DateTime.now()),
        syncStatus: const Value('pending_delete'),
      ),
    );
  }

  /// Sum of expense amounts for a given month.
  Future<double> sumAmountByMonth(
    String userId,
    int year,
    int month,
  ) {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0, 23, 59, 59);

    final query = (selectOnly(expenses)
      ..addColumns([expenses.amount.sum()])
      ..where(
        expenses.userId.equals(userId) &
            expenses.deletedAt.isNull() &
            expenses.expenseTime.isBetweenValues(start, end) &
            expenses.isBudgeted.equals(true),
      ));
    return query.map((row) => row.read(expenses.amount.sum()) ?? 0.0).getSingle();
  }

  /// Sum of expenses in the last 7 days (for daily average).
  Future<double> sumAmountLast7Days(String userId) {
    final now = DateTime.now();
    final sevenDaysAgo = now.subtract(const Duration(days: 7));
    final query = (selectOnly(expenses)
      ..addColumns([expenses.amount.sum()])
      ..where(
        expenses.userId.equals(userId) &
            expenses.deletedAt.isNull() &
            expenses.expenseTime.isBiggerOrEqualValue(sevenDaysAgo) &
            expenses.isBudgeted.equals(true),
      ));
    return query.map((row) => row.read(expenses.amount.sum()) ?? 0.0).getSingle();
  }

  /// Get expenses with a specific sync status (for sync engine).
  Future<List<Expense>> getUnsynced(String userId) {
    return (select(expenses)
          ..where((e) =>
              e.userId.equals(userId) &
              e.syncStatus.isNotIn(['synced', 'failed'])))
        .get();
  }

  /// Get expenses by dedup hash (for dedup check).
  Future<List<Expense>> getByDedupHash(String hash) {
    return (select(expenses)
          ..where((e) => e.dedupHash.equals(hash) & e.deletedAt.isNull()))
        .get();
  }
}
