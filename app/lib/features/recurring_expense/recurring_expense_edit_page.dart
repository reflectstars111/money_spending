import 'package:drift/drift.dart' show Value, InsertMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/database/database.dart';
import '../../core/utils/id_generator.dart';
import '../../shared/widgets/category_picker.dart';
import '../../shared/widgets/account_picker.dart';
import '../auth/auth_provider.dart';
import '../expense/providers/expense_provider.dart';
import 'recurring_expense_provider.dart';

class RecurringExpenseEditPage extends ConsumerStatefulWidget {
  final String? expenseId;

  const RecurringExpenseEditPage({super.key, this.expenseId});

  @override
  ConsumerState<RecurringExpenseEditPage> createState() =>
      _RecurringExpenseEditPageState();
}

class _RecurringExpenseEditPageState
    extends ConsumerState<RecurringExpenseEditPage> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  String? _categoryId;
  String? _accountId;
  String _frequency = 'monthly';
  int _dueDay = 1;
  bool _autoCreate = false;
  bool _enabled = true;
  bool _saving = false;

  bool get isEditing => widget.expenseId != null;

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final amount = double.tryParse(_amountController.text.trim());

    if (name.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请填写名称和金额')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final db = ref.read(databaseProvider);
      final userId = ref.read(currentUserIdProvider);
      final id = isEditing ? widget.expenseId! : IdGenerator.generate();

      await db.into(db.recurringExpenses).insert(
            RecurringExpensesCompanion(
              id: Value(id),
              userId: Value(userId),
              name: Value(name),
              amount: Value(amount),
              categoryId: Value(_categoryId),
              accountId: Value(_accountId),
              dueDay: Value(_dueDay),
              frequency: Value(_frequency),
              autoCreate: Value(_autoCreate),
              enabled: Value(_enabled),
              createdAt: Value(DateTime.now()),
              updatedAt: Value(DateTime.now()),
              syncStatus: const Value('pending_create'),
              version: const Value(1),
            ),
            mode: isEditing ? InsertMode.insertOrReplace : InsertMode.insert,
          );

      if (mounted) {
        ref.invalidate(recurringExpensesProvider);
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? '编辑固定支出' : '添加固定支出'),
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
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: '名称', hintText: '如：房租、水电费',
                prefixIcon: Icon(Icons.label),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '金额', hintText: '0.00',
                prefixText: '¥ ',
                prefixIcon: Icon(Icons.attach_money),
              ),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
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
              leading: const Icon(Icons.repeat),
              title: const Text('频率'),
              trailing: DropdownButton<String>(
                value: _frequency,
                items: const [
                  DropdownMenuItem(value: 'monthly', child: Text('每月')),
                  DropdownMenuItem(value: 'weekly', child: Text('每周')),
                  DropdownMenuItem(value: 'daily', child: Text('每天')),
                  DropdownMenuItem(value: 'quarterly', child: Text('每季')),
                  DropdownMenuItem(value: 'yearly', child: Text('每年')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _frequency = v);
                },
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('扣款日'),
              trailing: SizedBox(
                width: 80,
                child: DropdownButtonFormField<int>(
                  value: _dueDay,
                  items: List.generate(
                      28, (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1}'))),
                  onChanged: (v) {
                    if (v != null) setState(() => _dueDay = v);
                  },
                ),
              ),
            ),
            const Divider(),
            SwitchListTile(
              title: const Text('自动生成支出记录'),
              subtitle: const Text('到期自动创建一笔支出'),
              value: _autoCreate,
              onChanged: (v) => setState(() => _autoCreate = v),
            ),
            SwitchListTile(
              title: const Text('启用'),
              value: _enabled,
              onChanged: (v) => setState(() => _enabled = v),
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
