import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database.dart';
import '../../../core/database/daos/account_dao.dart';
import '../../expense/providers/expense_provider.dart';
import '../../auth/auth_provider.dart';

String _userId(Ref ref) => ref.read(currentUserIdProvider);

/// Account DAO provider.
final accountDaoProvider = Provider<AccountDao>((ref) {
  final db = ref.watch(databaseProvider);
  return AccountDao(db);
});

/// Provider for all accounts.
final accountsProvider = FutureProvider<List<Account>>((ref) {
  final dao = ref.watch(accountDaoProvider);
  return dao.getAllAccounts(_userId(ref));
});
