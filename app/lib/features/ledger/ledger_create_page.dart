import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../shared/theme/app_colors.dart';

/// Create a new shared ledger (family, couple, team).
class LedgerCreatePage extends ConsumerStatefulWidget {
  const LedgerCreatePage({super.key});

  @override
  ConsumerState<LedgerCreatePage> createState() => _LedgerCreatePageState();
}

class _LedgerCreatePageState extends ConsumerState<LedgerCreatePage> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  String _type = 'family';
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入账本名称')),
      );
      return;
    }

    setState(() => _saving = true);

    // TODO: API call to create ledger
    await Future.delayed(const Duration(milliseconds: 500));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('账本创建成功')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('创建共享账本'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _create,
            child: _saving
                ? const SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Text('创建', style: TextStyle(color: Colors.white)),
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
                labelText: '账本名称',
                hintText: '如：我们家、项目组支出',
                prefixIcon: Icon(Icons.book),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(
                labelText: '描述（选填）',
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            const Text('账本类型',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            ..._LedgerType.values.map((t) => RadioListTile<String>(
                  title: Text(t.label),
                  subtitle: Text(t.description,
                      style: const TextStyle(fontSize: 12)),
                  value: t.value,
                  groupValue: _type,
                  onChanged: (v) => setState(() => _type = v!),
                )),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _create,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: _saving
                  ? const SizedBox(width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('创建账本', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}

class _LedgerType {
  final String value;
  final String label;
  final String description;
  const _LedgerType(this.value, this.label, this.description);

  static const family = _LedgerType('family', '家庭', '适合家庭成员共同管理生活开支');
  static const couple = _LedgerType('couple', '情侣', '适合情侣共同管理约会、旅行、储蓄');
  static const team = _LedgerType('team', '团队', '适合小组或公司团队管理项目支出');
  static const project = _LedgerType('project', '项目', '单个项目的支出跟踪和报销');

  static const values = [family, couple, team, project];
}
