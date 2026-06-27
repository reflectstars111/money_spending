import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'dart:io';

import '../constants/default_categories.dart';
import 'tables/expense_table.dart';
import 'tables/income_table.dart';
import 'tables/category_table.dart';
import 'tables/account_table.dart';
import 'tables/monthly_budget_table.dart';
import 'tables/planned_purchase_table.dart';
import 'tables/recurring_expense_table.dart';
import 'tables/category_rule_table.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    Expenses,
    Incomes,
    Categories,
    Accounts,
    MonthlyBudgets,
    PlannedPurchases,
    RecurringExpenses,
    CategoryRules,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Initialize default categories. Call once after creating the database.
  Future<void> initDefaultCategories() async {
    for (final cat in DefaultCategories.expenses) {
      await customStatement(
        'INSERT OR IGNORE INTO categories (id, name, type, icon, color, is_system, '
        'is_budgeted, sync_status, version, created_at, updated_at) '
        'VALUES (?, ?, ?, ?, ?, 1, 1, \'synced\', 1, ?, ?)',
        [
          'sys_exp_${cat.name}',
          cat.name,
          'expense',
          cat.icon,
          cat.color,
          DateTime.now().toIso8601String(),
          DateTime.now().toIso8601String(),
        ],
      );
    }

    for (final cat in DefaultCategories.incomes) {
      await customStatement(
        'INSERT OR IGNORE INTO categories (id, name, type, icon, color, is_system, '
        'is_budgeted, sync_status, version, created_at, updated_at) '
        'VALUES (?, ?, ?, ?, ?, 1, 1, \'synced\', 1, ?, ?)',
        [
          'sys_inc_${cat.name}',
          cat.name,
          'income',
          cat.icon,
          cat.color,
          DateTime.now().toIso8601String(),
          DateTime.now().toIso8601String(),
        ],
      );
    }
  }

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {},
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'money_spending.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
