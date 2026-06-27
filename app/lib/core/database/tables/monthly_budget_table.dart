import 'package:drift/drift.dart';

/// 月度预算表 (spec section 11.6)
///
/// spending_budget = total_budget - saving_target
class MonthlyBudgets extends Table {
  TextColumn get id => text()();
  TextColumn get serverId => text().nullable()();
  TextColumn get userId => text()();

  IntColumn get year => integer()();
  IntColumn get month => integer()();

  RealColumn get totalBudget => real()();
  RealColumn get savingTarget => real().withDefault(const Constant(0))();
  RealColumn get spendingBudget => real()();
  RealColumn get safetyBalance => real().withDefault(const Constant(0))();
  TextColumn get remark => text().nullable()();

  // 同步与版本
  TextColumn get syncStatus => text().withDefault(const Constant('pending_create'))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        'UNIQUE(user_id, year, month)',
      ];
}
