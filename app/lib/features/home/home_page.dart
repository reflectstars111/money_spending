import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/utils/currency_utils.dart';
import '../../shared/theme/app_colors.dart';
import '../expense/providers/expense_provider.dart';
import '../auth/auth_provider.dart';
import 'widgets/budget_summary_card.dart';
import 'widgets/quick_actions_bar.dart';
import 'widgets/sync_status_indicator.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync = ref.watch(currentMonthExpensesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('花哪儿了'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/budget'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(currentMonthExpensesProvider);
          ref.invalidate(currentMonthExpenseTotalProvider);
        },
        child: ListView(
          padding: const EdgeInsets.only(bottom: 80),
          children: [
            const SizedBox(height: 8),
            // Budget summary card
            const BudgetSummaryCard(),
            const SizedBox(height: 8),
            // Quick actions
            const QuickActionsBar(),
            const SyncStatusIndicator(),
            const SizedBox(height: 8),
            // Recent transactions header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '最近交易',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  TextButton(
                    onPressed: () => context.push('/expenses'),
                    child: const Text('查看全部'),
                  ),
                ],
              ),
            ),
            // Recent transactions list
            expensesAsync.when(
              data: (expenses) {
                if (expenses.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: Text(
                        '本月还没有支出记录\n点击下方按钮开始记账',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  );
                }
                final recent = expenses.take(5).toList();
                return Column(
                  children: recent.map((e) => _ExpenseTile(expense: e)).toList(),
                );
              },
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (err, _) =>
                  Center(child: Text('加载失败: $err')),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/expenses/add'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  final dynamic expense;

  const _ExpenseTile({required this.expense});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppColors.expense.withOpacity(0.1),
        radius: 20,
        child: const Icon(Icons.shopping_bag, color: AppColors.expense, size: 20),
      ),
      title: Text(expense.merchant ?? expense.remark ?? '支出'),
      subtitle: Text(expense.createdAt?.toString().substring(0, 10) ?? ''),
      trailing: Text(
        '- ${CurrencyUtils.format(expense.amount)}',
        style: const TextStyle(
          color: AppColors.expense,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
    );
  }
}
