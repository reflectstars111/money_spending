import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/category/providers/category_provider.dart';

/// A bottom sheet picker for selecting a category.
class CategoryPicker extends ConsumerWidget {
  final String type; // 'expense' or 'income'
  final String? selectedId;
  final ValueChanged<String> onSelected;

  const CategoryPicker({
    super.key,
    required this.type,
    this.selectedId,
    required this.onSelected,
  });

  static Future<String?> show(
    BuildContext context, {
    required String type,
    String? selectedId,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _CategoryPickerSheet(
        type: type,
        selectedId: selectedId,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesByTypeProvider(type));

    return categoriesAsync.when(
      data: (categories) {
        final selected = categories.where((c) => c.id == selectedId).firstOrNull;
        return ListTile(
          leading: Icon(
            Icons.category,
            color: selected != null
                ? Color(int.parse(selected.color ?? 'FFBDBDBD'))
                : null,
          ),
          title: Text(selected?.name ?? '选择分类'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            final result = await CategoryPicker.show(
              context,
              type: type,
              selectedId: selectedId,
            );
            if (result != null) {
              onSelected(result);
            }
          },
        );
      },
      loading: () => const ListTile(
        leading: Icon(Icons.category),
        title: Text('加载中...'),
      ),
      error: (_, __) => const ListTile(
        leading: Icon(Icons.category),
        title: Text('加载失败'),
      ),
    );
  }
}

class _CategoryPickerSheet extends ConsumerWidget {
  final String type;
  final String? selectedId;

  const _CategoryPickerSheet({required this.type, this.selectedId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesByTypeProvider(type));

    return Container(
      padding: const EdgeInsets.only(top: 16),
      height: 400,
      child: Column(
        children: [
          Text(
            type == 'expense' ? '选择支出分类' : '选择收入分类',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const Divider(),
          Expanded(
            child: categoriesAsync.when(
              data: (categories) => ListView.builder(
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  final isSelected = cat.id == selectedId;
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          Color(int.parse(cat.color ?? 'FFBDBDBD')),
                      radius: 16,
                    ),
                    title: Text(cat.name),
                    trailing:
                        isSelected ? const Icon(Icons.check, color: Colors.green) : null,
                    onTap: () => Navigator.pop(context, cat.id),
                  );
                },
              ),
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (_, __) =>
                  const Center(child: Text('加载分类失败')),
            ),
          ),
        ],
      ),
    );
  }
}
