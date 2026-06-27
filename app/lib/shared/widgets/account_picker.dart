import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/account/providers/account_provider.dart';

/// A bottom sheet picker for selecting an account.
class AccountPicker extends ConsumerWidget {
  final String? selectedId;
  final ValueChanged<String> onSelected;

  const AccountPicker({
    super.key,
    this.selectedId,
    required this.onSelected,
  });

  static Future<String?> show(
    BuildContext context, {
    String? selectedId,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _AccountPickerSheet(selectedId: selectedId),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountsProvider);

    return accountsAsync.when(
      data: (accounts) {
        final selected = accounts.where((a) => a.id == selectedId).firstOrNull;
        return ListTile(
          leading: const Icon(Icons.account_balance_wallet),
          title: Text(selected?.name ?? '选择账户'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            final result = await AccountPicker.show(
              context,
              selectedId: selectedId,
            );
            if (result != null) {
              onSelected(result);
            }
          },
        );
      },
      loading: () => const ListTile(
        leading: Icon(Icons.account_balance_wallet),
        title: Text('加载中...'),
      ),
      error: (_, __) => const ListTile(
        leading: Icon(Icons.account_balance_wallet),
        title: Text('加载失败'),
      ),
    );
  }
}

class _AccountPickerSheet extends ConsumerWidget {
  final String? selectedId;

  const _AccountPickerSheet({this.selectedId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountsProvider);

    return Container(
      padding: const EdgeInsets.only(top: 16),
      height: 400,
      child: Column(
        children: [
          Text('选择账户', style: Theme.of(context).textTheme.titleMedium),
          const Divider(),
          Expanded(
            child: accountsAsync.when(
              data: (accounts) => ListView.builder(
                itemCount: accounts.length,
                itemBuilder: (context, index) {
                  final acc = accounts[index];
                  final isSelected = acc.id == selectedId;
                  return ListTile(
                    leading: const Icon(Icons.account_balance),
                    title: Text(acc.name),
                    trailing:
                        isSelected ? const Icon(Icons.check, color: Colors.green) : null,
                    onTap: () => Navigator.pop(context, acc.id),
                  );
                },
              ),
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (_, __) =>
                  const Center(child: Text('加载账户失败')),
            ),
          ),
        ],
      ),
    );
  }
}
