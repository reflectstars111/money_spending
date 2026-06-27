import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/database/database.dart';
import '../../core/utils/currency_utils.dart';
import '../../shared/theme/app_colors.dart';
import 'providers/expense_provider.dart';

class ExpenseDetailPage extends ConsumerStatefulWidget {
  final String expenseId;

  const ExpenseDetailPage({super.key, required this.expenseId});

  @override
  ConsumerState<ExpenseDetailPage> createState() => _ExpenseDetailPageState();
}

class _ExpenseDetailPageState extends ConsumerState<ExpenseDetailPage> {
  Expense? _expense;

  @override
  void initState() {
    super.initState();
    _loadExpense();
  }

  Future<void> _loadExpense() async {
    final dao = ref.read(expenseDaoProvider);
    final expense = await dao.getExpenseById(widget.expenseId);
    if (mounted) setState(() => _expense = expense);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('确定要删除这条支出记录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final dao = ref.read(expenseDaoProvider);
      await dao.softDeleteExpense(widget.expenseId);
      ref.invalidate(allExpensesProvider);
      ref.invalidate(currentMonthExpensesProvider);
      ref.invalidate(currentMonthExpenseTotalProvider);
      if (mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('支出详情'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _delete,
          ),
        ],
      ),
      body: _expense == null
          ? const Center(child: CircularProgressIndicator())
          : _buildDetail(context, _expense!),
    );
  }

  Widget _buildDetail(BuildContext context, Expense expense) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Text('支出金额',
                    style: TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                Text(
                  '- ${CurrencyUtils.format(expense.amount)}',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.expense,
                  ),
                ),
              ],
            ),
          ),
        ),
        Card(
          child: Column(
            children: [
              _detailRow(Icons.category, '分类',
                  expense.categoryId ?? '未分类'),
              const Divider(height: 1),
              _detailRow(Icons.account_balance, '账户',
                  expense.accountId ?? '未选择'),
              const Divider(height: 1),
              _detailRow(Icons.store, '商户',
                  expense.merchant ?? '未记录'),
              const Divider(height: 1),
              _detailRow(Icons.access_time, '时间',
                  expense.expenseTime.toString().substring(0, 16)),
              if (expense.remark != null) ...[
                const Divider(height: 1),
                _detailRow(Icons.notes, '备注', expense.remark ?? ''),
              ],
              const Divider(height: 1),
              _detailRow(Icons.source, '来源',
                  expense.sourceType ?? 'manual'),
              const Divider(height: 1),
              _detailRow(Icons.check_circle, '计入预算',
                  expense.isBudgeted ? '是' : '否'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textSecondary),
      title: Text(label,
          style:
              const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
      trailing:
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
    );
  }
}
