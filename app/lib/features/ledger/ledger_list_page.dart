import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../shared/theme/app_colors.dart';
import '../../shared/widgets/empty_state.dart';

/// List of personal + shared ledgers.
class LedgerListPage extends ConsumerWidget {
  const LedgerListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Placeholder data — will be replaced with API calls in production
    final ledgers = <_LedgerItem>[
      _LedgerItem('个人账本', 'personal', 0, false),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('我的账本'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/ledger/create'),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: ledgers.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final item = ledgers[index];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: item.isShared
                    ? Colors.orange.withValues(alpha: 0.15)
                    : AppColors.primary.withValues(alpha: 0.15),
                child: Icon(
                  item.isShared ? Icons.group : Icons.person,
                  color: item.isShared ? Colors.orange : AppColors.primary,
                ),
              ),
              title: Text(item.name,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(item.isShared ? '${item.memberCount} 位成员' : '个人账本'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go('/'), // switch ledger
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/ledger/create'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _LedgerItem {
  final String name;
  final String type;
  final int memberCount;
  final bool isShared;
  _LedgerItem(this.name, this.type, this.memberCount, this.isShared);
}
