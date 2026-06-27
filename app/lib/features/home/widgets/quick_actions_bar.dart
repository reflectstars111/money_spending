import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Quick action buttons on the home page — wraps to 2 rows.
class QuickActionsBar extends StatelessWidget {
  const QuickActionsBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Wrap(
          alignment: WrapAlignment.spaceEvenly,
          children: [
            _ActionButton(
              icon: Icons.remove_circle_outline,
              label: '记支出',
              color: Colors.red,
              onTap: () => context.push('/expenses/add'),
            ),
            _ActionButton(
              icon: Icons.add_circle_outline,
              label: '记收入',
              color: Colors.green,
              onTap: () => context.push('/incomes/add'),
            ),
            _ActionButton(
              icon: Icons.calculate_outlined,
              label: '买前测算',
              color: Colors.orange,
              onTap: () => context.push('/planning'),
            ),
            _ActionButton(
              icon: Icons.list_alt,
              label: '明细',
              color: Colors.blue,
              onTap: () => context.push('/expenses'),
            ),
            _ActionButton(
              icon: Icons.bar_chart,
              label: '统计',
              color: Colors.purple,
              onTap: () => context.push('/stats'),
            ),
            _ActionButton(
              icon: Icons.auto_awesome,
              label: 'AI建议',
              color: const Color(0xFF6C63FF),
              onTap: () => context.push('/ai-advice'),
            ),
            _ActionButton(
              icon: Icons.repeat,
              label: '固定支出',
              color: Colors.teal,
              onTap: () => context.push('/recurring'),
            ),
            _ActionButton(
              icon: Icons.shopping_cart_outlined,
              label: '计划购买',
              color: Colors.deepOrange,
              onTap: () => context.push('/planned'),
            ),
            _ActionButton(
              icon: Icons.upload_file,
              label: '导入',
              color: Colors.indigo,
              onTap: () => context.push('/import'),
            ),
            _ActionButton(
              icon: Icons.file_download,
              label: '导出',
              color: Colors.brown,
              onTap: () => context.push('/export'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: Colors.grey[700]),
            ),
          ],
        ),
      ),
    );
  }
}
