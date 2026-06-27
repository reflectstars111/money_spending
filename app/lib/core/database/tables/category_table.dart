import 'package:drift/drift.dart';

/// 分类表 (spec section 11.4)
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get serverId => text().nullable()();
  TextColumn get userId => text().nullable()();

  TextColumn get name => text().withLength(max: 100)();
  TextColumn get type => text().withLength(max: 50)(); // 'expense' or 'income'
  TextColumn get parentId => text().nullable()();
  TextColumn get icon => text().withLength(max: 100).nullable()();
  TextColumn get color => text().withLength(max: 50).nullable()();
  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();
  BoolColumn get isBudgeted => boolean().withDefault(const Constant(true))();

  // 同步与版本
  TextColumn get syncStatus => text().withDefault(const Constant('pending_create'))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
