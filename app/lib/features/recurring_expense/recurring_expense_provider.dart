import 'package:drift/drift.dart' show OrderingTerm, Expression;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/database.dart';
import '../../features/auth/auth_provider.dart';
import '../../features/expense/providers/expense_provider.dart';

/// Provider for all recurring expenses of current user.
final recurringExpensesProvider = FutureProvider<List<RecurringExpense>>((ref) {
  final db = ref.watch(databaseProvider);
  final userId = ref.watch(currentUserIdProvider);
  final query = db.select(db.recurringExpenses)
    ..where((r) {
      final userIdEq = r.userId.equals(userId);
      final notDeleted = r.deletedAt.isNull();
      return Expression.and([userIdEq, notDeleted]);
    })
    ..orderBy([(r) => OrderingTerm.asc(r.name)]);
  return query.get();
});
