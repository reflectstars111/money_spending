import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/engine/purchase_impact_engine.dart';
import '../../core/utils/currency_utils.dart';
import '../../shared/models/enums.dart';
import '../../shared/theme/app_colors.dart';
import '../../core/network/api_client.dart';
import '../auth/auth_provider.dart';
import 'providers/planning_provider.dart';

class PurchaseImpactPage extends ConsumerStatefulWidget {
  const PurchaseImpactPage({super.key});

  @override
  ConsumerState<PurchaseImpactPage> createState() => _PurchaseImpactPageState();
}

class _PurchaseImpactPageState extends ConsumerState<PurchaseImpactPage> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  double? _purchaseAmount;

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _calculate() {
    final amount = double.tryParse(_amountController.text.trim());
    if (amount != null && amount > 0) {
      setState(() => _purchaseAmount = amount);
    }
  }

  Color _statusColor(PurchaseImpactStatus status) {
    switch (status) {
      case PurchaseImpactStatus.safe:
        return AppColors.safe;
      case PurchaseImpactStatus.caution:
        return AppColors.caution;
      case PurchaseImpactStatus.danger:
        return AppColors.impactDanger;
      case PurchaseImpactStatus.overBudget:
        return AppColors.impactOverBudget;
    }
  }

  String _statusText(PurchaseImpactStatus status) {
    switch (status) {
      case PurchaseImpactStatus.safe:
        return '✅ 可以购买';
      case PurchaseImpactStatus.caution:
        return '⚠️ 谨慎购买';
      case PurchaseImpactStatus.danger:
        return '🔴 不建议购买';
      case PurchaseImpactStatus.overBudget:
        return '🚫 购买后超支';
    }
  }

  @override
  Widget build(BuildContext context) {
    final impactAsync = _purchaseAmount != null
        ? ref.watch(purchaseImpactProvider(_purchaseAmount!))
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('买前测算')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Input card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: '商品名称',
                        hintText: '如：耳机',
                        prefixIcon: Icon(Icons.shopping_cart),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: '商品价格',
                        hintText: '0.00',
                        prefixText: '¥ ',
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                      style: Theme.of(context).textTheme.headlineSmall,
                      onChanged: (_) => _calculate(),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _calculate,
                      icon: const Icon(Icons.calculate),
                      label: const Text('计算影响'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Result
            if (_purchaseAmount != null) ...[
              impactAsync?.when(
                data: (result) {
                  if (result == null) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(
                          child: Text('请先设置本月预算',
                              style: TextStyle(color: AppColors.textSecondary)),
                        ),
                      ),
                    );
                  }
                  return _buildResult(context, result);
                },
                loading: () => const Card(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
                error: (err, _) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('计算失败: $err'),
                  ),
                ),
              ) ?? const SizedBox.shrink(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResult(BuildContext context, PurchaseImpactResult result) {
    final statusColor = _statusColor(result.status);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Status header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _statusText(result.status),
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Comparison
            Row(
              children: [
                Expanded(
                  child: _metricCard(
                    '当前日均可花',
                    CurrencyUtils.formatCompact(result.currentDailyAvailable),
                    Colors.blue,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(Icons.arrow_forward, color: AppColors.textSecondary),
                ),
                Expanded(
                  child: _metricCard(
                    '购买后日均可花',
                    CurrencyUtils.formatCompact(result.dailyAfterPurchase),
                    statusColor,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Reduction
            Text(
              '每天减少 ${CurrencyUtils.formatCompact(result.dailyReduction)}',
              style: const TextStyle(
                color: AppColors.expense,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),

            const Divider(height: 32),

            // Details
            _resultRow('当前剩余预算',
                CurrencyUtils.format(result.currentRemaining)),
            _resultRow('购买金额',
                CurrencyUtils.format((result.currentRemaining - result.remainingAfterPurchase))),
            _resultRow('购买后剩余',
                CurrencyUtils.format(result.remainingAfterPurchase)),

            const SizedBox(height: 16),

            // AI-like message
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.tips_and_updates, color: statusColor, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      result.message,
                      style: TextStyle(
                        color: statusColor.withOpacity(0.9),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metricCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 20, color: color)),
        ],
      ),
    );
  }

  Widget _resultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
