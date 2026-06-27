import 'package:drift/drift.dart' show OrderingTerm, Expression;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/database.dart';
import '../../features/auth/auth_provider.dart';
import '../../features/expense/providers/expense_provider.dart';

/// Provider for all planned purchases.
final plannedPurchasesProvider = FutureProvider<List<PlannedPurchase>>((ref) {
  final db = ref.watch(databaseProvider);
  final userId = ref.watch(currentUserIdProvider);
  final query = db.select(db.plannedPurchases)
    ..where((p) {
      final userIdEq = p.userId.equals(userId);
      final notDeleted = p.deletedAt.isNull();
      return Expression.and([userIdEq, notDeleted]);
    })
    ..orderBy([(p) => OrderingTerm.asc(p.plannedDate)]);
  return query.get();
});
