/// Default category data for initialization.
class DefaultCategories {
  DefaultCategories._();

  /// Default expense categories (from spec section 9.5).
  // ignore: library_private_types_in_public_api
  static const List<_DefaultCategory> expenses = [
    _DefaultCategory(name: '餐饮', icon: 'restaurant', color: 'FFFF6B6B'),
    _DefaultCategory(name: '交通', icon: 'directions_car', color: 'FF4ECDC4'),
    _DefaultCategory(name: '购物', icon: 'shopping_bag', color: 'FFFF8A65'),
    _DefaultCategory(name: '居住', icon: 'home', color: 'FFA1887F'),
    _DefaultCategory(name: '水电网', icon: 'bolt', color: 'FF4FC3F7'),
    _DefaultCategory(name: '通讯', icon: 'phone', color: 'FF9575CD'),
    _DefaultCategory(name: '医疗', icon: 'local_hospital', color: 'FFE57373'),
    _DefaultCategory(name: '教育', icon: 'school', color: 'FF64B5F6'),
    _DefaultCategory(name: '娱乐', icon: 'movie', color: 'FFFFB74D'),
    _DefaultCategory(name: '旅游', icon: 'flight', color: 'FF4DD0E1'),
    _DefaultCategory(name: '育儿', icon: 'child_care', color: 'FFF48FB1'),
    _DefaultCategory(name: '宠物', icon: 'pets', color: 'FFA5D6A7'),
    _DefaultCategory(name: '保险', icon: 'security', color: 'FF90A4AE'),
    _DefaultCategory(name: '订阅服务', icon: 'subscriptions', color: 'FFCE93D8'),
    _DefaultCategory(name: '其他', icon: 'more_horiz', color: 'FFBDBDBD'),
  ];

  /// Default income categories (from spec section 9.5).
  // ignore: library_private_types_in_public_api
  static const List<_DefaultCategory> incomes = [
    _DefaultCategory(name: '工资', icon: 'work', color: 'FF66BB6A'),
    _DefaultCategory(name: '奖金', icon: 'stars', color: 'FF43A047'),
    _DefaultCategory(name: '副业', icon: 'computer', color: 'FF26A69A'),
    _DefaultCategory(name: '报销', icon: 'receipt_long', color: 'FF42A5F5'),
    _DefaultCategory(name: '退款', icon: 'undo', color: 'FFFFA726'),
    _DefaultCategory(name: '投资收益', icon: 'trending_up', color: 'FFAB47BC'),
    _DefaultCategory(name: '利息', icon: 'savings', color: 'FF26C6DA'),
    _DefaultCategory(name: '其他', icon: 'more_horiz', color: 'FFBDBDBD'),
  ];

  /// Names of expense categories that should not be counted in budgets.
  static const Set<String> nonBudgetedExpenseCategories = {};

  /// Names of income categories that should not be counted as budget income.
  static const Set<String> nonBudgetIncomeCategories = {
    '退款',
    '报销',
  };
}

class _DefaultCategory {
  final String name;
  final String icon;
  final String color;

  const _DefaultCategory({
    required this.name,
    required this.icon,
    required this.color,
  });
}
