import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/utils/id_generator.dart';
import '../expense/providers/expense_provider.dart';
import '../auth/auth_provider.dart';
import 'providers/budget_provider.dart';

class BudgetSettingPage extends ConsumerStatefulWidget {
  const BudgetSettingPage({super.key});

  @override
  ConsumerState<BudgetSettingPage> createState() => _BudgetSettingPageState();
}

class _BudgetSettingPageState extends ConsumerState<BudgetSettingPage> {
  final _totalBudgetController = TextEditingController();
  final _savingTargetController = TextEditingController();
  final _safetyBalanceController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _totalBudgetController.dispose();
    _savingTargetController.dispose();
    _safetyBalanceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final totalText = _totalBudgetController.text.trim();
    if (totalText.isEmpty) {
      _showError('请输入本月总预算');
      return;
    }

    final totalBudget = double.tryParse(totalText);
    if (totalBudget == null || totalBudget <= 0) {
      _showError('请输入有效预算金额');
      return;
    }

    final savingTarget = double.tryParse(_savingTargetController.text.trim()) ?? 0;
    final safetyBalance = double.tryParse(_safetyBalanceController.text.trim()) ?? 0;

    if (savingTarget > totalBudget) {
      _showError('存钱目标不能超过总预算');
      return;
    }

    setState(() => _saving = true);

    try {
      final dao = ref.read(budgetDaoProvider);
      final now = DateTime.now();
      await dao.upsertBudget(
        id: IdGenerator.generate(),
        userId: ref.read(currentUserIdProvider),
        year: now.year,
        month: now.month,
        totalBudget: totalBudget,
        savingTarget: savingTarget,
        spendingBudget: totalBudget - savingTarget,
        safetyBalance: safetyBalance,
      );

      if (mounted) {
        ref.invalidate(currentBudgetProvider);
        ref.invalidate(budgetSummaryProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('预算设置成功')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) _showError('保存失败: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final totalBudget = double.tryParse(_totalBudgetController.text) ?? 0;
    final savingTarget = double.tryParse(_savingTargetController.text) ?? 0;
    final spendingBudget = totalBudget - savingTarget;

    return Scaffold(
      appBar: AppBar(
        title: const Text('月度预算设置'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Text('保存', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: Colors.blue.shade50,
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('💡 预算说明', style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    Text('本月可花预算 = 本月总预算 - 计划存钱金额\n'
                        '系统会根据已花金额和剩余天数，动态计算每天还能花多少。'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _totalBudgetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '本月总预算',
                hintText: '如：5000',
                prefixText: '¥ ',
                prefixIcon: Icon(Icons.account_balance_wallet),
              ),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _savingTargetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '计划存钱金额',
                hintText: '如：2000',
                prefixText: '¥ ',
                prefixIcon: Icon(Icons.savings),
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _safetyBalanceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '安全结余（可选）',
                hintText: '留作紧急备用',
                prefixText: '¥ ',
                prefixIcon: Icon(Icons.shield),
              ),
            ),
            const SizedBox(height: 24),
            if (totalBudget > 0) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text('预览', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      _previewRow('本月可花预算', '¥ ${spendingBudget.toStringAsFixed(2)}'),
                      _previewRow('每天大约可花',
                          '¥ ${(spendingBudget / DateTime(DateTime.now().year, DateTime.now().month + 1, 0).day).toStringAsFixed(2)}'),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16)),
              child: _saving
                  ? const SizedBox(width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('保存预算', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _previewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
