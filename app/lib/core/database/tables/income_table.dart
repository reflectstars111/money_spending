import 'package:drift/drift.dart';

/// 收入表 (spec section 11.3)
class Incomes extends Table {
  TextColumn get id => text()();
  TextColumn get serverId => text().nullable()();
  TextColumn get userId => text()();

  // 金额与时间
  RealColumn get amount => real()();
  TextColumn get currency => text().withLength(max: 10).withDefault(const Constant('CNY'))();
  DateTimeColumn get incomeTime => dateTime()();

  // 分类与账户
  TextColumn get categoryId => text().nullable()();
  TextColumn get accountId => text().nullable()();
  TextColumn get sourceType => text().withLength(max: 50).nullable()();
  TextColumn get sourceApp => text().withLength(max: 100).nullable()();
  TextColumn get payer => text().withLength(max: 255).nullable()();

  // 状态
  TextColumn get status => text().withLength(max: 50).withDefault(const Constant('confirmed'))();
  BoolColumn get isBudgetIncome => boolean().withDefault(const Constant(true))();

  // 去重
  TextColumn get dedupHash => text().withLength(max: 128).nullable()();
  TextColumn get remark => text().nullable()();

  // 同步与版本
  TextColumn get syncStatus => text().withDefault(const Constant('pending_create'))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
