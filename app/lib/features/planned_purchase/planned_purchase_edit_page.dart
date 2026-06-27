import 'package:drift/drift.dart' show Value, InsertMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/database/database.dart';
import '../../core/utils/id_generator.dart';
import '../../shared/widgets/category_picker.dart';
import '../../shared/theme/app_colors.dart';
import '../auth/auth_provider.dart';
import '../expense/providers/expense_provider.dart';
import 'planned_purchase_provider.dart';

class PlannedPurchaseEditPage extends ConsumerStatefulWidget {
  final String? purchaseId;

  const PlannedPurchaseEditPage({super.key, this.purchaseId});

  @override
  ConsumerState<PlannedPurchaseEditPage> createState() =>
      _PlannedPurchaseEditPageState();
}

class _PlannedPurchaseEditPageState
    extends ConsumerState<PlannedPurchaseEditPage> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  String? _categoryId;
  String _status = 'planned';
  String _priority = 'medium';
  String _paymentType = 'full';
  int _installmentMonths = 1;
  DateTime? _plannedDate;
  bool _saving = false;

  bool get isEditing => widget.purchaseId != null;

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
      final id = isEditing ? widget.purchaseId! : IdGenerator.generate();

      final monthlyPayment = _paymentType == 'installment' && _installmentMonths > 0
          ? amount / _installmentMonths
          : amount;

      await db.into(db.plannedPurchases).insert(
            PlannedPurchasesCompanion(
              id: Value(id),
              userId: Value(userId),
              name: Value(name),
              amount: Value(amount),
              plannedDate: Value(_plannedDate),
              categoryId: Value(_categoryId),
              priority: Value(_priority),
              paymentType: Value(_paymentType),
              installmentMonths: Value(_installmentMonths),
              monthlyPayment: Value(monthlyPayment),
              status: Value(_status),
              createdAt: Value(DateTime.now()),
              updatedAt: Value(DateTime.now()),
              syncStatus: const Value('pending_create'),
              version: const Value(1),
            ),
            mode: isEditing ? InsertMode.insertOrReplace : InsertMode.insert,
          );

      if (mounted) {
        ref.invalidate(plannedPurchasesProvider);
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
        title: Text(isEditing ? '编辑计划购买' : '添加计划购买'),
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
                labelText: '商品名称', hintText: '如：耳机、手机',
                prefixIcon: Icon(Icons.shopping_cart),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '价格', hintText: '0.00',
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
            if (isEditing) ...[
              ListTile(
                leading: const Icon(Icons.flag),
                title: const Text('状态'),
                trailing: DropdownButton<String>(
                  value: _status,
                  items: const [
                    DropdownMenuItem(value: 'planned', child: Text('计划中')),
                    DropdownMenuItem(value: 'approved', child: Text('决定购买')),
                    DropdownMenuItem(value: 'purchased', child: Text('已购买')),
                    DropdownMenuItem(value: 'cancelled', child: Text('已取消')),
                    DropdownMenuItem(value: 'postponed', child: Text('已推迟')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _status = v);
                  },
                ),
              ),
              const Divider(),
            ],
            ListTile(
              leading: const Icon(Icons.flag),
              title: const Text('优先级'),
              trailing: DropdownButton<String>(
                value: _priority,
                items: const [
                  DropdownMenuItem(value: 'high', child: Text('高')),
                  DropdownMenuItem(value: 'medium', child: Text('中')),
                  DropdownMenuItem(value: 'low', child: Text('低')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _priority = v);
                },
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.payment),
              title: const Text('付款方式'),
              trailing: DropdownButton<String>(
                value: _paymentType,
                items: const [
                  DropdownMenuItem(value: 'full', child: Text('全款')),
                  DropdownMenuItem(value: 'installment', child: Text('分期')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _paymentType = v);
                },
              ),
            ),
            if (_paymentType == 'installment') ...[
              const Divider(),
              ListTile(
                leading: const Icon(Icons.calendar_month),
                title: const Text('分期月数'),
                trailing: SizedBox(
                  width: 80,
                  child: DropdownButtonFormField<int>(
                    value: _installmentMonths,
                    items: [3, 6, 12, 24]
                        .map((m) => DropdownMenuItem(
                            value: m, child: Text('$m 期')))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _installmentMonths = v);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  '每月还款约 ¥${(double.tryParse(_amountController.text) ?? 0) / _installmentMonths}',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ],
            const Divider(),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('计划购买日期'),
              trailing: Text(
                _plannedDate?.toString().substring(0, 10) ?? '未设置',
              ),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _plannedDate ?? DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
                );
                if (picked != null) setState(() => _plannedDate = picked);
              },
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
