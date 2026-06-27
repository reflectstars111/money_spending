import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/theme/app_colors.dart';

/// Manage ledger members — invite, change roles, remove.
class LedgerMemberPage extends ConsumerStatefulWidget {
  final String ledgerId;

  const LedgerMemberPage({super.key, required this.ledgerId});

  @override
  ConsumerState<LedgerMemberPage> createState() => _LedgerMemberPageState();
}

class _LedgerMemberPageState extends ConsumerState<LedgerMemberPage> {
  String _inviteCode = 'ABC123'; // placeholder

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('成员管理')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Invite code card
          Card(
            color: AppColors.primary.withValues(alpha: 0.05),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Icon(Icons.share, size: 32, color: AppColors.primary),
                  const SizedBox(height: 8),
                  const Text('邀请成员',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  const Text('将邀请码分享给对方，对方输入即可加入',
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 13)),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Text(
                      _inviteCode,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 6,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Member list
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: CircleAvatar(child: Icon(Icons.person)),
                  title: Text('你', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('拥有者'),
                  trailing: Icon(Icons.star, color: AppColors.tight, size: 20),
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: CircleAvatar(child: Icon(Icons.person_outline)),
                  title: Text('成员 B'),
                  subtitle: Text('普通成员'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                  title: const Text('成员 C'),
                  subtitle: const Text('只读'),
                  trailing: IconButton(
                    icon: const Icon(Icons.close, size: 18, color: AppColors.danger),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('移除成员'),
                          content: const Text('确定要移除该成员吗？'),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('取消')),
                            TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('移除',
                                    style: TextStyle(color: AppColors.danger))),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
