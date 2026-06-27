import '../../core/database/database.dart';

/// Result of auto-categorization.
class CategoryMatch {
  final String? categoryId;
  final double confidence;

  const CategoryMatch({this.categoryId, this.confidence = 0.0});

  bool get isMatched => categoryId != null;
}

/// Auto-categorization rule engine.
///
/// Matches transactions to categories based on keyword rules.
/// Implements spec section 9.6:
/// - Keyword rules (merchant contains "美团" → 餐饮)
/// - Merchant rules
/// - Source app rules
class RuleEngine {
  /// Match a transaction to a category using keyword rules.
  ///
  /// Returns the best matching category id and confidence.
  static CategoryMatch match({
    required String? merchant,
    required String sourceApp,
    required List<CategoryRule> rules,
  }) {
    if (rules.isEmpty) return const CategoryMatch();

    final searchText = '${merchant ?? ''} $sourceApp'.toLowerCase();
    CategoryRule? bestMatch;
    int bestPriority = -1;

    for (final rule in rules) {
      if (!rule.enabled) continue;

      final keyword = rule.keyword.toLowerCase();
      final matchField = rule.matchField ?? 'all';

      bool matches = false;
      if (matchField == 'merchant' && merchant != null) {
        matches = merchant.toLowerCase().contains(keyword);
      } else if (matchField == 'source_app') {
        matches = sourceApp.toLowerCase().contains(keyword);
      } else {
        // 'all' — search everywhere
        matches = searchText.contains(keyword);
      }

      if (matches && rule.priority > bestPriority) {
        bestMatch = rule;
        bestPriority = rule.priority;
      }
    }

    if (bestMatch != null) {
      return CategoryMatch(
        categoryId: bestMatch.categoryId,
        confidence: 0.85,
      );
    }

    return const CategoryMatch();
  }

  /// Get default rules for initial setup.
  static List<CategoryRule> getDefaultRules() {
    // These are just structural; actual rules are stored in DB.
    // System will pre-seed some rules.
    return [];
  }
}
