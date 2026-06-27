import 'package:drift/drift.dart';
import '../database.dart';
import '../tables/account_table.dart';

part 'account_dao.g.dart';

@DriftAccessor(tables: [Accounts])
class AccountDao extends DatabaseAccessor<AppDatabase> with _$AccountDaoMixin {
  AccountDao(super.db);

  /// Get all enabled accounts for a user.
  Future<List<Account>> getAllAccounts(String userId) {
    return (select(accounts)
          ..where((a) =>
              a.userId.equals(userId) &
              a.deletedAt.isNull() &
              a.enabled.equals(true))
          ..orderBy([(a) => OrderingTerm.asc(a.name)]))
        .get();
  }

  /// Get a single account by id.
  Future<Account?> getAccountById(String id) {
    return (select(accounts)..where((a) => a.id.equals(id)))
        .getSingleOrNull();
  }

  /// Create a new account.
  Future<void> createAccount({
    required String id,
    required String userId,
    required String name,
    String? type,
    String? institution,
    double? balance,
    String currency = 'CNY',
    bool enabled = true,
  }) {
    return into(accounts).insert(
      AccountsCompanion(
        id: Value(id),
        userId: Value(userId),
        name: Value(name),
        type: Value(type),
        institution: Value(institution),
        balance: Value(balance),
        currency: Value(currency),
        enabled: Value(enabled),
        createdAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('pending_create'),
        version: const Value(1),
      ),
    );
  }

  /// Update an account.
  Future<bool> replaceAccount(AccountsCompanion entry) {
    return update(accounts).replace(entry);
  }

  /// Soft-delete an account.
  Future<void> softDeleteAccount(String id) {
    return (update(accounts)..where((a) => a.id.equals(id))).write(
      AccountsCompanion(
        deletedAt: Value(DateTime.now()),
        syncStatus: const Value('pending_delete'),
        enabled: const Value(false),
      ),
    );
  }
}
