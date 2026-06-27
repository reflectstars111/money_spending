import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/utils/id_generator.dart';
import '../../shared/widgets/amount_input.dart';
import '../../shared/widgets/category_picker.dart';
import '../../shared/widgets/account_picker.dart';
import '../auth/auth_provider.dart';
import 'providers/income_provider.dart';

class IncomeAddPage extends ConsumerStatefulWidget {
  const IncomeAddPage({super.key});

  @override
  ConsumerState<IncomeAddPage> createState() => _IncomeAddPageState();
}

class _IncomeAddPageState extends ConsumerState<IncomeAddPage> {
  final _amountController = TextEditingController();
  final _payerController = TextEditingController();
  final _remarkController = TextEditingController();
  String? _categoryId;
  String? _accountId;
  DateTime _incomeTime = DateTime.now();
  bool _isBudgetIncome = true;
  bool _saving = false;

  @override
  void dispose() {
    _amountController.dispose();
    _payerController.dispose();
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
      final dao = ref.read(incomeDaoProvider);
      await dao.createIncome(
        id: IdGenerator.generate(),
        userId: ref.read(currentUserIdProvider),
        amount: amount,
        incomeTime: _incomeTime,
        categoryId: _categoryId,
        accountId: _accountId,
        payer: _payerController.text.trim().isEmpty
            ? null
            : _payerController.text.trim(),
        isBudgetIncome: _isBudgetIncome,
        remark: _remarkController.text.trim().isEmpty
            ? null
            : _remarkController.text.trim(),
      );

      if (mounted) {
        ref.invalidate(allIncomesProvider);
        ref.invalidate(currentMonthIncomesProvider);
        ref.invalidate(currentMonthIncomeTotalProvider);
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
        title: const Text('记一笔收入'),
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
            AmountInput(controller: _amountController, hint: '0.00', autofocus: true),
            const SizedBox(height: 24),
            CategoryPicker(
              type: 'income',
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
                '${_incomeTime.year}-${_incomeTime.month.toString().padLeft(2, '0')}-${_incomeTime.day.toString().padLeft(2, '0')}',
              ),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _incomeTime,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null) setState(() => _incomeTime = picked);
              },
            ),
            const Divider(),
            TextField(
              controller: _payerController,
              decoration: const InputDecoration(
                labelText: '来源', hintText: '如：公司、客户',
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _remarkController,
              decoration: const InputDecoration(
                labelText: '备注', prefixIcon: Icon(Icons.notes),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('计入本月预算'),
              value: _isBudgetIncome,
              onChanged: (v) => setState(() => _isBudgetIncome = v),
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
