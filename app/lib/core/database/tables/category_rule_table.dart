import 'package:drift/drift.dart';

/// 自动分类规则表 (spec section 11.9)
class CategoryRules extends Table {
  TextColumn get id => text()();
  TextColumn get serverId => text().nullable()();
  TextColumn get userId => text().nullable()();

  TextColumn get keyword => text().withLength(max: 255)();
  TextColumn get matchField => text().withLength(max: 50).nullable()();
  TextColumn get categoryId => text()();
  TextColumn get sourceApp => text().withLength(max: 100).nullable()();
  IntColumn get priority => integer().withDefault(const Constant(0))();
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
