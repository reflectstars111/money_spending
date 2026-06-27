import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/utils/currency_utils.dart';
import '../../shared/theme/app_colors.dart';
import '../../shared/widgets/empty_state.dart';
import 'providers/income_provider.dart';

class IncomeListPage extends ConsumerWidget {
  const IncomeListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final incomesAsync = ref.watch(allIncomesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('收入明细')),
      body: incomesAsync.when(
        data: (incomes) {
          if (incomes.isEmpty) {
            return const EmptyState(
              icon: Icons.savings_outlined,
              title: '还没有收入记录',
              subtitle: '点击右下角按钮记录收入',
            );
          }
          return ListView.separated(
            itemCount: incomes.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final income = incomes[index];
              return ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE8F5E9),
                  radius: 22,
                  child: Icon(Icons.trending_up, color: AppColors.income, size: 22),
                ),
                title: Text(income.payer ?? '收入'),
                subtitle: Text(income.createdAt.toString().substring(0, 16)),
                trailing: Text(
                  '+ ${CurrencyUtils.format(income.amount)}',
                  style: const TextStyle(
                    color: AppColors.income,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('加载失败: $err')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/incomes/add'),
        backgroundColor: AppColors.income,
        child: const Icon(Icons.add),
      ),
    );
  }
}
