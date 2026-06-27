import 'package:drift/drift.dart';
import '../database.dart';
import '../tables/planned_purchase_table.dart';

part 'planned_purchase_dao.g.dart';

@DriftAccessor(tables: [PlannedPurchases])
class PlannedPurchaseDao extends DatabaseAccessor<AppDatabase>
    with _$PlannedPurchaseDaoMixin {
  PlannedPurchaseDao(super.db);

  /// Get all planned purchases for a user, ordered by planned date.
  Future<List<PlannedPurchase>> getAll(String userId) {
    return (select(plannedPurchases)
          ..where((p) => p.userId.equals(userId) & p.deletedAt.isNull())
          ..orderBy([(p) => OrderingTerm.asc(p.plannedDate)]))
        .get();
  }

  /// Get planned purchases by status.
  Future<List<PlannedPurchase>> getByStatus(
    String userId,
    String status,
  ) {
    return (select(plannedPurchases)
          ..where((p) =>
              p.userId.equals(userId) &
              p.deletedAt.isNull() &
              p.status.equals(status))
          ..orderBy([(p) => OrderingTerm.asc(p.plannedDate)]))
        .get();
  }

  /// Get a single planned purchase by id.
  Future<PlannedPurchase?> getPurchaseById(String id) {
    return (select(plannedPurchases)..where((p) => p.id.equals(id)))
        .getSingleOrNull();
  }

  /// Create a new planned purchase.
  Future<void> createPurchase({
    required String id,
    required String userId,
    required String name,
    required double amount,
    DateTime? plannedDate,
    String? categoryId,
    String? priority,
    String? necessityLevel,
    String? paymentType,
    int installmentMonths = 1,
    double monthlyPayment = 0,
    double downPayment = 0,
    String status = 'planned',
    String? remark,
  }) {
    return into(plannedPurchases).insert(
      PlannedPurchasesCompanion(
        id: Value(id),
        userId: Value(userId),
        name: Value(name),
        amount: Value(amount),
        plannedDate: Value(plannedDate),
        categoryId: Value(categoryId),
        priority: Value(priority),
        necessityLevel: Value(necessityLevel),
        paymentType: Value(paymentType),
        installmentMonths: Value(installmentMonths),
        monthlyPayment: Value(monthlyPayment),
        downPayment: Value(downPayment),
        status: Value(status),
        remark: Value(remark),
        createdAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('pending_create'),
        version: const Value(1),
      ),
    );
  }

  /// Update a planned purchase.
  Future<int> replacePurchase(PlannedPurchasesCompanion entry) {
    return into(plannedPurchases).insertOnConflictUpdate(entry);
  }

  /// Soft-delete.
  Future<void> softDeletePurchase(String id) {
    return (update(plannedPurchases)..where((p) => p.id.equals(id))).write(
      PlannedPurchasesCompanion(
        deletedAt: Value(DateTime.now()),
        syncStatus: const Value('pending_delete'),
      ),
    );
  }
}
