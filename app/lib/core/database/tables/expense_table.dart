import 'package:drift/drift.dart';

/// 支出表 (spec section 11.2)
class Expenses extends Table {
  TextColumn get id => text()();
  TextColumn get serverId => text().nullable()();
  TextColumn get userId => text()();

  // 金额与时间
  RealColumn get amount => real()();
  TextColumn get currency => text().withLength(max: 10).withDefault(const Constant('CNY'))();
  DateTimeColumn get expenseTime => dateTime()();

  // 分类与账户
  TextColumn get categoryId => text().nullable()();
  TextColumn get accountId => text().nullable()();
  TextColumn get merchant => text().withLength(max: 255).nullable()();

  // 支付方式
  TextColumn get paymentMethod => text().withLength(max: 50).nullable()();

  // 来源信息
  TextColumn get sourceType => text().withLength(max: 50).nullable()();
  TextColumn get sourceApp => text().withLength(max: 100).nullable()();
  TextColumn get rawSummary => text().nullable()();
  RealColumn get confidence => real().nullable()();

  // 状态
  TextColumn get status => text().withLength(max: 50).withDefault(const Constant('confirmed'))();
  BoolColumn get isBudgeted => boolean().withDefault(const Constant(true))();
  BoolColumn get isReimbursable => boolean().withDefault(const Constant(false))();
  TextColumn get reimbursementStatus => text().withLength(max: 50).nullable()();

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
