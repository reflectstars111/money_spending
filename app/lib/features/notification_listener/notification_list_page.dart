import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/database/database.dart';
import '../../core/utils/currency_utils.dart';
import '../../features/auth/auth_provider.dart';
import '../../shared/theme/app_colors.dart';
import '../../shared/widgets/empty_state.dart';
import '../expense/providers/expense_provider.dart';

/// Page showing auto-detected transactions pending user confirmation.
///
/// Spec section 9.4: users can review, confirm, ignore, or modify
/// auto-detected transactions.
class NotificationListPage extends ConsumerStatefulWidget {
  const NotificationListPage({super.key});

  @override
  ConsumerState<NotificationListPage> createState() =>
      _NotificationListPageState();
}

class _NotificationListPageState extends ConsumerState<NotificationListPage> {
  Future<List<Expense>> _loadPending() async {
    final dao = ref.read(expenseDaoProvider);
    final all = await dao.getAllExpenses(ref.read(currentUserIdProvider));
    return all.where((e) =>
        e.sourceType == 'notification' &&
        (e.status == 'pending' || e.status == 'duplicate')).toList();
  }

  @override
  Widget build(BuildContext context) {
    final pendingFuture = _loadPending();

    return Scaffold(
      appBar: AppBar(
        title: const Text('待确认记录'),
        actions: [
          TextButton(
            onPressed: () => context.push('/notification-permission'),
            child: const Text('设置',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: FutureBuilder<List<Expense>>(
        future: pendingFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.notifications_none,
              title: '没有待确认记录',
              subtitle: '自动识别的支付通知会显示在这里',
            );
          }

          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = items[index];
              return _NotificationTile(item: item);
            },
          );
        },
      ),
    );
  }
}

class _NotificationTile extends ConsumerWidget {
  final Expense item;

  const _NotificationTile({required this.item});

  Color _statusColor() {
    switch (item.status) {
      case 'pending':
        return AppColors.tight;
      case 'duplicate':
        return AppColors.danger;
      case 'confirmed':
        return AppColors.healthy;
      default:
        return AppColors.textSecondary;
    }
  }

  String _statusText() {
    switch (item.status) {
      case 'pending':
        return '待确认';
      case 'duplicate':
        return '疑似重复';
      case 'confirmed':
        return '已确认';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.merchant ?? '未知商户',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 15),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '来源: ${item.sourceApp ?? "通知"}',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Text(
                  CurrencyUtils.format(item.amount),
                  style: const TextStyle(
                    color: AppColors.expense,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            if (item.rawSummary != null) ...[
              const SizedBox(height: 8),
              Text(
                item.rawSummary!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _statusColor().withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _statusText(),
                    style: TextStyle(
                        color: _statusColor(), fontSize: 11),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  icon: const Icon(Icons.close, size: 16),
                  label: const Text('忽略'),
                  style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary),
                  onPressed: () async {
                    final dao = ref.read(expenseDaoProvider);
                    await dao.updateExpense(
                      ExpensesCompanion(
                        id: Value(item.id),
                        status: const Value('ignored'),
                        updatedAt: Value(DateTime.now()),
                      ),
                    );
                    ref.invalidate(allExpensesProvider);
                  },
                ),
                TextButton.icon(
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('确认'),
                  style: TextButton.styleFrom(
                      foregroundColor: AppColors.healthy),
                  onPressed: () async {
                    final dao = ref.read(expenseDaoProvider);
                    await dao.updateExpense(
                      ExpensesCompanion(
                        id: Value(item.id),
                        status: const Value('confirmed'),
                        updatedAt: Value(DateTime.now()),
                      ),
                    );
                    ref.invalidate(allExpensesProvider);
                    ref.invalidate(currentMonthExpenseTotalProvider);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
