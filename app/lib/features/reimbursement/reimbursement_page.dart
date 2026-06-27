import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/utils/currency_utils.dart';
import '../../shared/theme/app_colors.dart';
import '../../shared/widgets/empty_state.dart';

/// Reimbursement management — submit, review, track status.
class ReimbursementPage extends ConsumerStatefulWidget {
  const ReimbursementPage({super.key});

  @override
  ConsumerState<ReimbursementPage> createState() => _ReimbursementPageState();
}

class _ReimbursementPageState extends ConsumerState<ReimbursementPage> {
  String _filter = 'all'; // all / submitted / approved / reimbursed

  @override
  Widget build(BuildContext context) {
    // Placeholder data
    final items = <_ReimbursementItem>[];

    return Scaffold(
      appBar: AppBar(
        title: const Text('报销管理'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showSubmitSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _filterChip('全部', 'all'),
                const SizedBox(width: 8),
                _filterChip('待审批', 'submitted'),
                const SizedBox(width: 8),
                _filterChip('已批准', 'approved'),
                const SizedBox(width: 8),
                _filterChip('已报销', 'reimbursed'),
              ],
            ),
          ),
          const Divider(height: 1),
          // List
          Expanded(
            child: items.isEmpty
                ? const EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: '还没有报销记录',
                    subtitle: '在团队账本中标记支出为可报销',
                  )
                : ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              _statusColor(item.status).withValues(alpha: 0.15),
                          child: Icon(Icons.receipt,
                              color: _statusColor(item.status), size: 20),
                        ),
                        title: Text(item.description,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('${item.applicant} · ${item.date}'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(CurrencyUtils.formatCompact(item.amount),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16)),
                            Text(_statusText(item.status),
                                style: TextStyle(
                                    fontSize: 11,
                                    color: _statusColor(item.status))),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    final selected = _filter == value;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _filter = value),
      selectedColor: AppColors.primary.withValues(alpha: 0.15),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'submitted':
        return AppColors.tight;
      case 'approved':
        return AppColors.healthy;
      case 'reimbursed':
        return Colors.blue;
      case 'rejected':
        return AppColors.danger;
      default:
        return Colors.grey;
    }
  }

  String _statusText(String status) {
    switch (status) {
      case 'submitted':
        return '待审批';
      case 'approved':
        return '已批准';
      case 'reimbursed':
        return '已报销';
      case 'rejected':
        return '已拒绝';
      default:
        return status;
    }
  }

  void _showSubmitSheet(BuildContext context) {
    final amountCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20, right: 20, top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('提交报销',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 16),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '金额',
                prefixText: '¥ ',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(
                labelText: '说明',
                hintText: '如：出差交通费',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('报销申请已提交')),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('提交', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReimbursementItem {
  final String id, description, applicant, date, status;
  final double amount;
  _ReimbursementItem({
    required this.id, required this.description, required this.applicant,
    required this.date, required this.status, required this.amount,
  });
}
