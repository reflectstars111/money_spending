import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/utils/currency_utils.dart';
import '../../shared/theme/app_colors.dart';
import '../../shared/widgets/empty_state.dart';
import 'planned_purchase_provider.dart';

/// List of planned future purchases with status management.
class PlannedPurchaseListPage extends ConsumerWidget {
  const PlannedPurchaseListPage({super.key});

  Color _statusColor(String status) {
    switch (status) {
      case 'planned':
        return Colors.blue;
      case 'approved':
        return AppColors.healthy;
      case 'purchased':
        return AppColors.textSecondary;
      case 'cancelled':
        return AppColors.danger;
      case 'postponed':
        return AppColors.tight;
      default:
        return Colors.grey;
    }
  }

  String _statusText(String status) {
    switch (status) {
      case 'planned':
        return '计划中';
      case 'approved':
        return '已批准';
      case 'purchased':
        return '已购买';
      case 'cancelled':
        return '已取消';
      case 'postponed':
        return '已推迟';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final purchasesAsync = ref.watch(plannedPurchasesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('计划购买'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/planned/add'),
          ),
        ],
      ),
      body: purchasesAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.shopping_cart_outlined,
              title: '还没有计划购买',
              subtitle: '添加想买的商品，看它会不会影响预算',
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = items[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: _statusColor(item.status ?? 'planned')
                      .withValues(alpha: 0.15),
                  child: Icon(Icons.shopping_cart,
                      color: _statusColor(item.status ?? 'planned'), size: 22),
                ),
                title: Text(item.name,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: _statusColor(item.status ?? 'planned')
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _statusText(item.status ?? 'planned'),
                        style: TextStyle(
                          fontSize: 10,
                          color: _statusColor(item.status ?? 'planned'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (item.plannedDate != null)
                      Text(
                        item.plannedDate!.toString().substring(0, 10),
                        style: const TextStyle(fontSize: 12),
                      ),
                  ],
                ),
                trailing: Text(
                  CurrencyUtils.formatCompact(item.amount),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
                onTap: () => context.push('/planned/${item.id}/edit'),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('加载失败')),
      ),
    );
  }
}
