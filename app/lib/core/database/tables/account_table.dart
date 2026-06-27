import 'package:drift/drift.dart';

/// 账户表 (spec section 11.5)
class Accounts extends Table {
  TextColumn get id => text()();
  TextColumn get serverId => text().nullable()();
  TextColumn get userId => text()();

  TextColumn get name => text().withLength(max: 100)();
  TextColumn get type => text().withLength(max: 50).nullable()();
  TextColumn get institution => text().withLength(max: 100).nullable()();
  RealColumn get balance => real().nullable()();
  TextColumn get currency => text().withLength(max: 10).withDefault(const Constant('CNY'))();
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
