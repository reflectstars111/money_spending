import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/utils/id_generator.dart';
import '../../shared/widgets/amount_input.dart';
import '../../shared/widgets/category_picker.dart';
import '../../shared/widgets/account_picker.dart';
import '../auth/auth_provider.dart';
import 'providers/expense_provider.dart';

class ExpenseAddPage extends ConsumerStatefulWidget {
  const ExpenseAddPage({super.key});

  @override
  ConsumerState<ExpenseAddPage> createState() => _ExpenseAddPageState();
}

class _ExpenseAddPageState extends ConsumerState<ExpenseAddPage> {
  final _amountController = TextEditingController();
  final _merchantController = TextEditingController();
  final _remarkController = TextEditingController();
  String? _categoryId;
  String? _accountId;
  DateTime _expenseTime = DateTime.now();
  bool _isBudgeted = true;
  bool _saving = false;

  @override
  void dispose() {
    _amountController.dispose();
    _merchantController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amountText = _amountController.text.trim();
    if (amountText.isEmpty) {
      _showError('请输入金额');
      return;
    }

    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      _showError('请输入有效金额');
      return;
    }

    setState(() => _saving = true);

    try {
      final dao = ref.read(expenseDaoProvider);
      await dao.createExpense(
        id: IdGenerator.generate(),
        userId: ref.read(currentUserIdProvider),
        amount: amount,
        expenseTime: _expenseTime,
        categoryId: _categoryId,
        accountId: _accountId,
        merchant: _merchantController.text.trim().isEmpty
            ? null
            : _merchantController.text.trim(),
        sourceType: 'manual',
        isBudgeted: _isBudgeted,
        remark: _remarkController.text.trim().isEmpty
            ? null
            : _remarkController.text.trim(),
      );

      if (mounted) {
        ref.invalidate(allExpensesProvider);
        ref.invalidate(currentMonthExpensesProvider);
        ref.invalidate(currentMonthExpenseTotalProvider);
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('记一笔支出'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 20, height: 20,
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
            AmountInput(
                controller: _amountController, hint: '0.00', autofocus: true),
            const SizedBox(height: 24),
            CategoryPicker(
              type: 'expense',
              selectedId: _categoryId,
              onSelected: (id) => setState(() => _categoryId = id),
            ),
            const Divider(),
            AccountPicker(
              selectedId: _accountId,
              onSelected: (id) => setState(() => _accountId = id),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('时间'),
              trailing: Text(
                '${_expenseTime.year}-${_expenseTime.month.toString().padLeft(2, '0')}-${_expenseTime.day.toString().padLeft(2, '0')} '
                '${_expenseTime.hour.toString().padLeft(2, '0')}:${_expenseTime.minute.toString().padLeft(2, '0')}',
              ),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _expenseTime,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(_expenseTime),
                  );
                  if (time != null) {
                    setState(() {
                      _expenseTime = DateTime(
                          picked.year, picked.month, picked.day,
                          time.hour, time.minute);
                    });
                  }
                }
              },
            ),
            const Divider(),
            TextField(
              controller: _merchantController,
              decoration: const InputDecoration(
                labelText: '商户', hintText: '如：美团外卖',
                prefixIcon: Icon(Icons.store),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _remarkController,
              decoration: const InputDecoration(
                labelText: '备注', hintText: '可添加备注信息',
                prefixIcon: Icon(Icons.notes),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('计入本月预算'),
              value: _isBudgeted,
              onChanged: (v) => setState(() => _isBudgeted = v),
              secondary: const Icon(Icons.account_balance_wallet),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16)),
              child: _saving
                  ? const SizedBox(width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('保存', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
