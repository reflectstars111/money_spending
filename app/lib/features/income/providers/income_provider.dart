import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database.dart';
import '../../../core/database/daos/income_dao.dart';
import '../../expense/providers/expense_provider.dart';
import '../../auth/auth_provider.dart';

String _userId(Ref ref) => ref.read(currentUserIdProvider);

/// Income DAO provider.
final incomeDaoProvider = Provider<IncomeDao>((ref) {
  final db = ref.watch(databaseProvider);
  return IncomeDao(db);
});

/// Provider for all incomes.
final allIncomesProvider = FutureProvider<List<Income>>((ref) {
  final dao = ref.watch(incomeDaoProvider);
  return dao.getAllIncomes(_userId(ref));
});

/// Provider for current month incomes.
final currentMonthIncomesProvider = FutureProvider<List<Income>>((ref) {
  final dao = ref.watch(incomeDaoProvider);
  final now = DateTime.now();
  return dao.getIncomesByMonth(_userId(ref), now.year, now.month);
});

/// Provider for current month income total.
final currentMonthIncomeTotalProvider = FutureProvider<double>((ref) {
  final dao = ref.watch(incomeDaoProvider);
  final now = DateTime.now();
  return dao.sumAmountByMonth(_userId(ref), now.year, now.month);
});
