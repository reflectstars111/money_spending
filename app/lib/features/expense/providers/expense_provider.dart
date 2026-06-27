import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database.dart';
import '../../../core/database/daos/expense_dao.dart';
import '../../auth/auth_provider.dart';

/// Database provider.
final databaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

/// Expense DAO provider.
final expenseDaoProvider = Provider<ExpenseDao>((ref) {
  final db = ref.watch(databaseProvider);
  return ExpenseDao(db);
});

/// Helper to get current user id string.
String _userId(Ref ref) => ref.read(currentUserIdProvider);

/// Provider for all expenses.
final allExpensesProvider = FutureProvider<List<Expense>>((ref) {
  final dao = ref.watch(expenseDaoProvider);
  return dao.getAllExpenses(_userId(ref));
});

/// Provider for current month expenses.
final currentMonthExpensesProvider = FutureProvider<List<Expense>>((ref) {
  final dao = ref.watch(expenseDaoProvider);
  final now = DateTime.now();
  return dao.getExpensesByMonth(_userId(ref), now.year, now.month);
});

/// Provider for current month expense total.
final currentMonthExpenseTotalProvider = FutureProvider<double>((ref) {
  final dao = ref.watch(expenseDaoProvider);
  final now = DateTime.now();
  return dao.sumAmountByMonth(_userId(ref), now.year, now.month);
});

/// Provider for last 7 days expense total.
final last7DaysExpenseTotalProvider = FutureProvider<double>((ref) {
  final dao = ref.watch(expenseDaoProvider);
  return dao.sumAmountLast7Days(_userId(ref));
});
