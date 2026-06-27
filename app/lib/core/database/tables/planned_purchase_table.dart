import 'package:drift/drift.dart';

/// 计划购买表 (spec section 11.7)
class PlannedPurchases extends Table {
  TextColumn get id => text()();
  TextColumn get serverId => text().nullable()();
  TextColumn get userId => text()();

  TextColumn get name => text().withLength(max: 255)();
  RealColumn get amount => real()();
  DateTimeColumn get plannedDate => dateTime().nullable()();
  TextColumn get categoryId => text().nullable()();

  TextColumn get priority => text().withLength(max: 50).nullable()();
  TextColumn get necessityLevel => text().withLength(max: 50).nullable()();
  TextColumn get paymentType => text().withLength(max: 50).nullable()();

  IntColumn get installmentMonths => integer().withDefault(const Constant(1))();
  RealColumn get monthlyPayment => real().withDefault(const Constant(0))();
  RealColumn get downPayment => real().withDefault(const Constant(0))();

  TextColumn get status => text().withLength(max: 50).withDefault(const Constant('planned'))();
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
