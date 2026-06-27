import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/database/database.dart';
import '../../core/utils/currency_utils.dart';
import '../../shared/theme/app_colors.dart';
import '../auth/auth_provider.dart';
import '../expense/providers/expense_provider.dart';
import '../budget/providers/budget_provider.dart';

/// Enhanced statistics with real category breakdown from the database.
class EnhancedStatisticsPage extends ConsumerWidget {
  const EnhancedStatisticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync = ref.watch(currentMonthExpensesProvider);
    final summaryAsync = ref.watch(budgetSummaryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('统计报表')),
      body: expensesAsync.when(
        data: (expenses) => _buildContent(context, expenses, summaryAsync),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('加载失败: $e')),
      ),
    );
  }

  Widget _buildContent(
      BuildContext context, List<Expense> expenses, AsyncValue<dynamic> summary) {
    // Group by category
    final byCategory = expenses.fold<Map<String, double>>({}, (map, e) {
      if (e.isBudgeted) {
        final cat = e.categoryId ?? '未分类';
        map[cat] = (map[cat] ?? 0) + e.amount;
      }
      return map;
    });

    // Sort by amount desc
    final sorted = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = sorted.fold<double>(0, (s, e) => s + e.value);

    // Last 6 months data (simplified: current month only for now)
    final thisMonth = total;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Summary cards row
        _buildSummaryRow(expenses, summary),
        const SizedBox(height: 16),

        // Category pie chart
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('支出分类占比',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 16),
                if (sorted.isEmpty)
                  const SizedBox(
                    height: 200,
                    child: Center(child: Text('暂无数据')),
                  )
                else
                  SizedBox(
                    height: 220,
                    child: PieChart(
                      PieChartData(
                        sections: sorted.take(8).map((e) {
                          final pct =
                              total > 0 ? (e.value / total * 100) : 0;
                          final color = _categoryColor(e.key);
                          return PieChartSectionData(
                            value: e.value,
                            title: '${pct.toStringAsFixed(0)}%',
                            color: color,
                            radius: 90,
                            titleStyle: const TextStyle(
                                fontSize: 11,
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          );
                        }).toList(),
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Category breakdown list
        if (sorted.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('分类明细',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  ...sorted.take(10).map((e) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: _categoryColor(e.key),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                                child: Text(e.key,
                                    style:
                                        const TextStyle(fontSize: 14))),
                            Text(CurrencyUtils.formatCompact(e.value),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(width: 8),
                            Text(
                              '${(total > 0 ? e.value / total * 100 : 0).toStringAsFixed(0)}%',
                              style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12),
                            ),
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ),

        // Budget progress
        const SizedBox(height: 16),
        _buildBudgetProgress(summary),

        // Monthly stats
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('本月概况',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                _statRow('总笔数', '${expenses.length} 笔'),
                _statRow('日平均',
                    '${CurrencyUtils.formatCompact(thisMonth / DateTime(DateTime.now().year, DateTime.now().month + 1, 0).day)}'),
                if (expenses.isNotEmpty)
                  _statRow('最大单笔',
                      CurrencyUtils.formatCompact(expenses
                          .map((e) => e.amount)
                          .reduce((a, b) => a > b ? a : b))),
                _statRow('预算使用率', () {
                  final s = summary.valueOrNull;
                  if (s == null) return '未设置';
                  final pct = s.spendingBudget > 0
                      ? (s.spentSoFar / s.spendingBudget * 100)
                      : 0;
                  return '${pct.toStringAsFixed(0)}%';
                }()),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(List<Expense> expenses, AsyncValue<dynamic> summary) {
    final total = expenses.fold<double>(0, (s, e) => s + e.amount);
    return Row(
      children: [
        Expanded(
          child: _summaryCard('本月支出', CurrencyUtils.formatCompact(total),
              AppColors.expense),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _summaryCard(
              '剩余预算',
              summary.when(
                data: (s) => s != null
                    ? CurrencyUtils.formatCompact(s.remaining)
                    : '--',
                loading: () => '...',
                error: (_, __) => '--',
              ),
              AppColors.healthy),
        ),
      ],
    );
  }

  Widget _summaryCard(String label, String value, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(label,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12)),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 22, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetProgress(AsyncValue<dynamic> summary) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: summary.when(
          data: (s) {
            if (s == null) {
              return const Text('请先设置本月预算',
                  style: TextStyle(color: AppColors.textSecondary));
            }
            final ratio = s.spendingBudget > 0
                ? (s.spentSoFar / s.spendingBudget).clamp(0.0, 1.0)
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
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('${(ratio * 100).toStringAsFixed(0)}%',
                        style: TextStyle(color: color)),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 10,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('已花 ${CurrencyUtils.formatCompact(s.spentSoFar)}'),
                    Text(
                        '预算 ${CurrencyUtils.formatCompact(s.spendingBudget)}'),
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

  Widget _statRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Color _categoryColor(String catId) {
    final colors = [
      Colors.red, Colors.blue, Colors.orange, Colors.green,
      Colors.purple, Colors.teal, Colors.pink, Colors.amber,
      Colors.indigo, Colors.cyan,
    ];
    return colors[catId.hashCode.abs() % colors.length];
  }
}
