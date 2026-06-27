import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/engine/budget_engine.dart';
import '../../../core/utils/currency_utils.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/theme/app_colors.dart';
import '../../budget/providers/budget_provider.dart';

/// Card showing budget summary on the home page.
class BudgetSummaryCard extends ConsumerWidget {
  const BudgetSummaryCard({super.key});

  Color _statusColor(BudgetStatus status) {
    switch (status) {
      case BudgetStatus.healthy:
        return AppColors.healthy;
      case BudgetStatus.tight:
        return AppColors.tight;
      case BudgetStatus.danger:
        return AppColors.danger;
      case BudgetStatus.overBudget:
        return AppColors.overBudget;
    }
  }

  String _statusText(BudgetStatus status) {
    switch (status) {
      case BudgetStatus.healthy:
        return '预算健康';
      case BudgetStatus.tight:
        return '预算偏紧';
      case BudgetStatus.danger:
        return '注意控制';
      case BudgetStatus.overBudget:
        return '已超支';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(budgetSummaryProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: summaryAsync.when(
          data: (summary) {
            if (summary == null) {
              return _buildEmptyState(context);
            }
            return _buildContent(context, summary);
          },
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (err, _) => _buildErrorState(context, err),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.account_balance_wallet, size: 48, color: AppColors.textSecondary),
        const SizedBox(height: 12),
        const Text('尚未设置本月预算',
            style: TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () {
            // Navigate to budget setting using router
          },
          child: const Text('去设置预算'),
        ),
      ],
    );
  }

  Widget _buildErrorState(BuildContext context, Object err) {
    return const Center(child: Text('加载预算失败'));
  }

  Widget _buildContent(BuildContext context, BudgetSummary summary) {
    final statusColor = _statusColor(summary.status);
    final statusText = _statusText(summary.status);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Status bar
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                statusText,
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () {},
              child: const Text('调整预算'),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Main number: daily available
        Center(
          child: Column(
            children: [
              Text(
                '今日还可花',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                CurrencyUtils.formatCompact(summary.dailyAvailable),
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),
        const Divider(),
        const SizedBox(height: 12),

        // Detail rows
        _buildDetailRow(
          context,
          '本月可花预算',
          CurrencyUtils.format(summary.spendingBudget),
        ),
        _buildDetailRow(
          context,
          '本月已花',
          CurrencyUtils.format(summary.spentSoFar),
          valueColor: AppColors.expense,
        ),
        _buildDetailRow(
          context,
          '本月剩余',
          CurrencyUtils.format(summary.remaining),
          valueColor: summary.remaining >= 0 ? AppColors.healthy : AppColors.overBudget,
        ),
        _buildDetailRow(
          context,
          '剩余天数',
          '${summary.remainingDays} 天',
        ),
        if (summary.savingTarget > 0) ...[
          _buildDetailRow(
            context,
            '计划存钱',
            CurrencyUtils.format(summary.savingTarget),
          ),
          _buildDetailRow(
            context,
            '存钱进度',
            '${(summary.savingProgress * 100).toStringAsFixed(0)}%',
          ),
        ],
      ],
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
