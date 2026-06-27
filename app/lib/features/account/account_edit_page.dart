import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/utils/id_generator.dart';
import '../expense/providers/expense_provider.dart';
import '../auth/auth_provider.dart';
import 'providers/account_provider.dart';

class AccountEditPage extends ConsumerStatefulWidget {
  final String? accountId;

  const AccountEditPage({super.key, this.accountId});

  @override
  ConsumerState<AccountEditPage> createState() => _AccountEditPageState();
}

class _AccountEditPageState extends ConsumerState<AccountEditPage> {
  final _nameController = TextEditingController();
  final _institutionController = TextEditingController();
  String _type = 'bankCard';
  bool _saving = false;

  bool get isEditing => widget.accountId != null;

  @override
  void dispose() {
    _nameController.dispose();
    _institutionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showError('请输入账户名称');
      return;
    }

    setState(() => _saving = true);

    try {
      final dao = ref.read(accountDaoProvider);
      await dao.createAccount(
        id: isEditing ? widget.accountId! : IdGenerator.generate(),
        userId: ref.read(currentUserIdProvider),
        name: name,
        type: _type,
        institution: _institutionController.text.trim().isEmpty
            ? null
            : _institutionController.text.trim(),
      );

      if (mounted) {
        ref.invalidate(accountsProvider);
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
        title: Text(isEditing ? '编辑账户' : '新增账户'),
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
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: '账户名称', hintText: '如：工资卡',
              ),
            ),
            const SizedBox(height: 24),
            const Text('账户类型', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _type,
              items: const [
                DropdownMenuItem(value: 'wechat', child: Text('微信')),
                DropdownMenuItem(value: 'alipay', child: Text('支付宝')),
                DropdownMenuItem(value: 'bankCard', child: Text('银行卡')),
                DropdownMenuItem(value: 'creditCard', child: Text('信用卡')),
                DropdownMenuItem(value: 'cash', child: Text('现金')),
                DropdownMenuItem(value: 'other', child: Text('其他')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _type = v);
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _institutionController,
              decoration: const InputDecoration(
                labelText: '机构（可选）', hintText: '如：招商银行',
              ),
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
