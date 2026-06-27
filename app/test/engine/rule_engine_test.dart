import 'package:flutter_test/flutter_test.dart';
import 'package:money_spending/core/engine/rule_engine.dart';
import 'package:money_spending/core/database/database.dart';

void main() {
  group('RuleEngine', () {
    late List<CategoryRule> rules;

    setUp(() {
      rules = [
        CategoryRule(
          id: '1',
          keyword: '美团',
          matchField: 'merchant',
          categoryId: 'cat_food',
          priority: 10,
          enabled: true,
          syncStatus: 'synced',
          version: 1,
        ),
        CategoryRule(
          id: '2',
          keyword: '饿了么',
          matchField: 'merchant',
          categoryId: 'cat_food',
          priority: 10,
          enabled: true,
          syncStatus: 'synced',
          version: 1,
        ),
        CategoryRule(
          id: '3',
          keyword: '滴滴',
          matchField: 'merchant',
          categoryId: 'cat_transport',
          priority: 10,
          enabled: true,
          syncStatus: 'synced',
          version: 1,
        ),
        CategoryRule(
          id: '4',
          keyword: '加油站',
          matchField: 'merchant',
          categoryId: 'cat_transport',
          priority: 5,
          enabled: true,
          syncStatus: 'synced',
          version: 1,
        ),
        CategoryRule(
          id: '5',
          keyword: 'apple',
          matchField: 'all',
          categoryId: 'cat_digital',
          priority: 8,
          enabled: true,
          syncStatus: 'synced',
          version: 1,
        ),
        CategoryRule(
          id: '6',
          keyword: 'disabled_keyword',
          matchField: 'all',
          categoryId: 'cat_other',
          priority: 1,
          enabled: false,
          syncStatus: 'synced',
          version: 1,
        ),
      ];
    });

    test('美团 → 餐饮', () {
      final result = RuleEngine.match(
        merchant: '美团外卖',
        sourceApp: '微信',
        rules: rules,
      );
      expect(result.categoryId, equals('cat_food'));
      expect(result.confidence, greaterThan(0));
    });

    test('饿了么 → 餐饮', () {
      final result = RuleEngine.match(
        merchant: '饿了么外卖配送',
        sourceApp: '支付宝',
        rules: rules,
      );
      expect(result.categoryId, equals('cat_food'));
    });

    test('滴滴出行 → 交通', () {
      final result = RuleEngine.match(
        merchant: '滴滴出行',
        sourceApp: '微信',
        rules: rules,
      );
      expect(result.categoryId, equals('cat_transport'));
    });

    test('no match should return empty', () {
      final result = RuleEngine.match(
        merchant: '不知名商户',
        sourceApp: 'unknown.app',
        rules: rules,
      );
      expect(result.isMatched, isFalse);
      expect(result.categoryId, isNull);
    });

    test('disabled rule should not match', () {
      final result = RuleEngine.match(
        merchant: 'disabled_keyword',
        sourceApp: 'test',
        rules: rules,
      );
      expect(result.isMatched, isFalse);
    });

    test('empty rules → no match', () {
      final result = RuleEngine.match(
        merchant: '美团',
        sourceApp: '微信',
        rules: [],
      );
      expect(result.isMatched, isFalse);
    });

    test('higher priority rule wins', () {
      // Add a higher priority rule for "滴滴" with different category
      final extendedRules = [
        ...rules,
        CategoryRule(
          id: '7',
          keyword: '滴滴',
          matchField: 'all',
          categoryId: 'cat_premium',
          priority: 20,
          enabled: true,
          syncStatus: 'synced',
          version: 1,
        ),
      ];
      final result = RuleEngine.match(
        merchant: '滴滴出行',
        sourceApp: '微信',
        rules: extendedRules,
      );
      expect(result.categoryId, equals('cat_premium'));
    });
  });
}
