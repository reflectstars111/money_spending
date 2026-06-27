import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/utils/currency_utils.dart';
import '../../shared/theme/app_colors.dart';
import '../expense/providers/expense_provider.dart';
import '../income/providers/income_provider.dart';
import '../budget/providers/budget_provider.dart';

class StatisticsPage extends ConsumerWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync = ref.watch(currentMonthExpenseTotalProvider);
    final incomesAsync = ref.watch(currentMonthIncomeTotalProvider);
    final summaryAsync = ref.watch(budgetSummaryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('统计')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Monthly summary numbers
            _buildSummaryNumbers(context, expensesAsync, incomesAsync, summaryAsync),
            const SizedBox(height: 16),

            // Budget progress bar
            _buildBudgetProgress(summaryAsync),
            const SizedBox(height: 16),

            // Category pie chart placeholder
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('支出分类占比',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: _buildPlaceholderChart(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryNumbers(
    BuildContext context,
    AsyncValue<double> expenses,
    AsyncValue<double> incomes,
    AsyncValue<dynamic> summary,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: _summaryItem(
                '本月支出',
                expenses.when(
                  data: (v) => CurrencyUtils.formatCompact(v),
                  loading: () => '...',
                  error: (_, __) => '--',
                ),
                AppColors.expense,
              ),
            ),
            Expanded(
              child: _summaryItem(
                '本月收入',
                incomes.when(
                  data: (v) => CurrencyUtils.formatCompact(v),
                  loading: () => '...',
                  error: (_, __) => '--',
                ),
                AppColors.income,
              ),
            ),
            Expanded(
              child: _summaryItem(
                '结余',
                () {
                  final e = expenses.valueOrNull ?? 0;
                  final i = incomes.valueOrNull ?? 0;
                  return CurrencyUtils.formatCompact(i - e);
                }(),
                Colors.blue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.bold, fontSize: 18, color: color)),
      ],
    );
  }

  Widget _buildBudgetProgress(AsyncValue<dynamic> summaryAsync) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: summaryAsync.when(
          data: (summary) {
            if (summary == null) {
              return const Text('请先设置预算');
            }
            final ratio = summary.spendingBudget > 0
                ? (summary.spentSoFar / summary.spendingBudget).clamp(0.0, 1.0)
                : 0.0;
            final color = ratio > 0.8
                ? AppColors.danger
                : ratio > 0.5
                    ? AppColors.tight
                    : AppColors.healthy;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('预算使用进度',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('${(ratio * 100).toStringAsFixed(0)}%'),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 12,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('已花 ${CurrencyUtils.formatCompact(summary.spentSoFar)}'),
                    Text('预算 ${CurrencyUtils.formatCompact(summary.spendingBudget)}'),
                  ],
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => const Text('加载失败'),
        ),
      ),
    );
  }

  Widget _buildPlaceholderChart() {
    return PieChart(
      PieChartData(
        sections: [
          PieChartSectionData(
            value: 35,
            title: '餐饮',
            color: Colors.red[300],
            radius: 80,
            titleStyle: const TextStyle(fontSize: 12, color: Colors.white),
          ),
          PieChartSectionData(
            value: 25,
            title: '交通',
            color: Colors.blue[300],
            radius: 80,
            titleStyle: const TextStyle(fontSize: 12, color: Colors.white),
          ),
          PieChartSectionData(
            value: 20,
            title: '购物',
            color: Colors.orange[300],
            radius: 80,
            titleStyle: const TextStyle(fontSize: 12, color: Colors.white),
          ),
          PieChartSectionData(
            value: 20,
            title: '其他',
            color: Colors.grey[300],
            radius: 80,
            titleStyle: const TextStyle(fontSize: 12, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
