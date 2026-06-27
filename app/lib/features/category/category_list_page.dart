import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../shared/widgets/empty_state.dart';
import 'providers/category_provider.dart';

class CategoryListPage extends ConsumerWidget {
  const CategoryListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(allCategoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('分类管理'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/categories/add'),
          ),
        ],
      ),
      body: categoriesAsync.when(
        data: (categories) {
          if (categories.isEmpty) {
            return const EmptyState(title: '还没有分类');
          }

          final expenseCategories =
              categories.where((c) => c.type == 'expense').toList();
          final incomeCategories =
              categories.where((c) => c.type == 'income').toList();

          return ListView(
            children: [
              _sectionHeader('支出分类', expenseCategories.length),
              ...expenseCategories.map((c) => _categoryTile(context, c)),
              const Divider(),
              _sectionHeader('收入分类', incomeCategories.length),
              ...incomeCategories.map((c) => _categoryTile(context, c)),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('加载失败: $err')),
      ),
    );
  }

  Widget _sectionHeader(String title, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        '$title ($count)',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _categoryTile(BuildContext context, dynamic category) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor:
            Color(int.parse(category.color ?? 'FFBDBDBD')),
        radius: 18,
      ),
      title: Text(category.name),
      trailing: category.isSystem
          ? const Text('系统', style: TextStyle(color: Colors.grey, fontSize: 12))
          : IconButton(
              icon: const Icon(Icons.edit, size: 18),
              onPressed: () =>
                  context.push('/categories/${category.id}/edit'),
            ),
    );
  }
}
