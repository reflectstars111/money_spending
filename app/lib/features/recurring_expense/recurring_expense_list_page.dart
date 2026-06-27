import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/utils/currency_utils.dart';
import '../../shared/theme/app_colors.dart';
import '../../shared/widgets/empty_state.dart';
import 'recurring_expense_provider.dart';

/// List of recurring/fixed monthly expenses.
class RecurringExpenseListPage extends ConsumerWidget {
  const RecurringExpenseListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recurringAsync = ref.watch(recurringExpensesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('固定支出'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/recurring/add'),
          ),
        ],
      ),
      body: recurringAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.repeat,
              title: '还没有固定支出',
              subtitle: '添加房租、水电、订阅等每月固定支出',
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = items[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      item.enabled ? AppColors.healthy.withValues(alpha: 0.1) : Colors.grey[200],
                  child: Icon(
                    Icons.repeat,
                    color: item.enabled ? AppColors.healthy : Colors.grey,
                    size: 22,
                  ),
                ),
                title: Text(item.name,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: item.enabled ? null : Colors.grey,
                    )),
                subtitle: Text(
                  '${_frequencyText(item.frequency)} | 每月 ${item.dueDay ?? "?"} 号',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: Text(
                  CurrencyUtils.formatCompact(item.amount),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: item.enabled ? AppColors.textPrimary : Colors.grey,
                  ),
                ),
                onTap: () => context.push('/recurring/${item.id}/edit'),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('加载失败')),
      ),
    );
  }

  String _frequencyText(String freq) {
    switch (freq) {
      case 'monthly':
        return '每月';
      case 'weekly':
        return '每周';
      case 'daily':
        return '每天';
      case 'quarterly':
        return '每季';
      case 'yearly':
        return '每年';
      default:
        return freq;
    }
  }
}
