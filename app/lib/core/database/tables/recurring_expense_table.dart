import 'package:drift/drift.dart';

/// 固定支出表 (spec section 11.8)
class RecurringExpenses extends Table {
  TextColumn get id => text()();
  TextColumn get serverId => text().nullable()();
  TextColumn get userId => text()();

  TextColumn get name => text().withLength(max: 100)();
  RealColumn get amount => real()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get accountId => text().nullable()();
  IntColumn get dueDay => integer().nullable()();
  TextColumn get frequency => text().withLength(max: 50).withDefault(const Constant('monthly'))();
  BoolColumn get autoCreate => boolean().withDefault(const Constant(false))();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();

  // 同步与版本
  TextColumn get syncStatus => text().withDefault(const Constant('pending_create'))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
