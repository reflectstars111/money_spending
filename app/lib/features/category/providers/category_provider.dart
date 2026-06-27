import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database.dart';
import '../../../core/database/daos/category_dao.dart';
import '../../expense/providers/expense_provider.dart';
import '../../auth/auth_provider.dart';

String _userId(Ref ref) => ref.read(currentUserIdProvider);

/// Category DAO provider.
final categoryDaoProvider = Provider<CategoryDao>((ref) {
  final db = ref.watch(databaseProvider);
  return CategoryDao(db);
});

/// Provider for all categories.
final allCategoriesProvider = FutureProvider<List<Category>>((ref) {
  final dao = ref.watch(categoryDaoProvider);
  return dao.getAllCategories(_userId(ref));
});

/// Provider for categories filtered by type.
final categoriesByTypeProvider =
    FutureProvider.family<List<Category>, String>((ref, type) {
  final dao = ref.watch(categoryDaoProvider);
  return dao.getCategoriesByType(_userId(ref), type);
});
