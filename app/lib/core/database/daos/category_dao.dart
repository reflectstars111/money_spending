import 'package:drift/drift.dart';
import '../database.dart';
import '../tables/category_table.dart';

part 'category_dao.g.dart';

@DriftAccessor(tables: [Categories])
class CategoryDao extends DatabaseAccessor<AppDatabase> with _$CategoryDaoMixin {
  CategoryDao(super.db);

  /// Get all categories (system + user), excluding deleted.
  Future<List<Category>> getAllCategories(String? userId) {
    return (select(categories)
          ..where((c) =>
              c.deletedAt.isNull() &
              (c.userId.isNull() | c.userId.equals(userId ?? '')))
          ..orderBy([(c) => OrderingTerm.asc(c.type), (c) => OrderingTerm.asc(c.name)]))
        .get();
  }

  /// Get categories by type ('expense' or 'income').
  Future<List<Category>> getCategoriesByType(String? userId, String type) {
    return (select(categories)
          ..where((c) =>
              c.deletedAt.isNull() &
              c.type.equals(type) &
              (c.userId.isNull() | c.userId.equals(userId ?? '')))
          ..orderBy([(c) => OrderingTerm.asc(c.name)]))
        .get();
  }

  /// Get a single category by id.
  Future<Category?> getCategoryById(String id) {
    return (select(categories)..where((c) => c.id.equals(id)))
        .getSingleOrNull();
  }

  /// Create a new category.
  Future<void> createCategory({
    required String id,
    required String name,
    required String type,
    String? userId,
    String? parentId,
    String? icon,
    String? color,
    bool isSystem = false,
    bool isBudgeted = true,
  }) {
    return into(categories).insert(
      CategoriesCompanion(
        id: Value(id),
        userId: Value(userId),
        name: Value(name),
        type: Value(type),
        parentId: Value(parentId),
        icon: Value(icon),
        color: Value(color),
        isSystem: Value(isSystem),
        isBudgeted: Value(isBudgeted),
        createdAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('pending_create'),
        version: const Value(1),
      ),
    );
  }

  /// Update a category.
  Future<bool> replaceCategory(CategoriesCompanion entry) {
    return update(categories).replace(entry);
  }

  /// Soft-delete a category (only user-created ones).
  Future<void> softDeleteCategory(String id) {
    return (update(categories)..where((c) => c.id.equals(id) & c.isSystem.equals(false)))
        .write(
      CategoriesCompanion(
        deletedAt: Value(DateTime.now()),
        syncStatus: const Value('pending_delete'),
      ),
    );
  }

  /// Initialize system default categories. Does nothing if already exist.
  Future<void> initSystemCategories(List<Insertable<Category>> defaults) async {
    await batch((batch) {
      for (final cat in defaults) {
        batch.insert(categories, cat, mode: InsertMode.insertOrIgnore);
      }
    });
  }
}
