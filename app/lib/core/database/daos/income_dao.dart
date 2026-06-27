import 'package:drift/drift.dart';
import '../database.dart';
import '../tables/income_table.dart';

part 'income_dao.g.dart';

@DriftAccessor(tables: [Incomes])
class IncomeDao extends DatabaseAccessor<AppDatabase> with _$IncomeDaoMixin {
  IncomeDao(super.db);

  /// Get all incomes for a user, ordered by time descending.
  Future<List<Income>> getAllIncomes(String userId) {
    return (select(incomes)
          ..where((r) => r.userId.equals(userId) & r.deletedAt.isNull())
          ..orderBy([(r) => OrderingTerm.desc(r.incomeTime)]))
        .get();
  }

  /// Get incomes for a specific month.
  Future<List<Income>> getIncomesByMonth(
    String userId,
    int year,
    int month,
  ) {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0, 23, 59, 59);
    return (select(incomes)
          ..where((r) =>
              r.userId.equals(userId) &
              r.deletedAt.isNull() &
              r.incomeTime.isBetweenValues(start, end))
          ..orderBy([(r) => OrderingTerm.desc(r.incomeTime)]))
        .get();
  }

  /// Get a single income by id.
  Future<Income?> getIncomeById(String id) {
    return (select(incomes)..where((r) => r.id.equals(id))).getSingleOrNull();
  }

  /// Create a new income.
  Future<void> createIncome({
    required String id,
    required String userId,
    required double amount,
    required DateTime incomeTime,
    String? categoryId,
    String? accountId,
    String? sourceType,
    String? sourceApp,
    String? payer,
    String? status,
    bool isBudgetIncome = true,
    String? dedupHash,
    String? remark,
  }) {
    return into(incomes).insert(
      IncomesCompanion(
        id: Value(id),
        userId: Value(userId),
        amount: Value(amount),
        incomeTime: Value(incomeTime),
        categoryId: Value(categoryId),
        accountId: Value(accountId),
        sourceType: Value(sourceType ?? 'manual'),
        sourceApp: Value(sourceApp),
        payer: Value(payer),
        status: Value(status ?? 'confirmed'),
        isBudgetIncome: Value(isBudgetIncome),
        dedupHash: Value(dedupHash),
        remark: Value(remark),
        createdAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('pending_create'),
        version: const Value(1),
      ),
    );
  }

  /// Update an existing income.
  Future<bool> updateIncome(IncomesCompanion entry) {
    return update(incomes).replace(entry);
  }

  /// Soft-delete an income.
  Future<void> softDeleteIncome(String id) {
    return (update(incomes)..where((r) => r.id.equals(id))).write(
      IncomesCompanion(
        deletedAt: Value(DateTime.now()),
        syncStatus: const Value('pending_delete'),
      ),
    );
  }

  /// Sum of income amounts for a given month (budgeted only).
  Future<double> sumAmountByMonth(
    String userId,
    int year,
    int month,
  ) {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0, 23, 59, 59);
    final query = (selectOnly(incomes)
      ..addColumns([incomes.amount.sum()])
      ..where(
        incomes.userId.equals(userId) &
            incomes.deletedAt.isNull() &
            incomes.incomeTime.isBetweenValues(start, end) &
            incomes.isBudgetIncome.equals(true),
      ));
    return query.map((row) => row.read(incomes.amount.sum()) ?? 0.0).getSingle();
  }
}
