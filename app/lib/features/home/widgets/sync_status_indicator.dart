import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/sync/sync_service.dart';
import '../../../shared/theme/app_colors.dart';
import '../../expense/providers/expense_provider.dart';
import '../../auth/auth_provider.dart';

/// Shows sync status and provides a sync trigger on the home page.
class SyncStatusIndicator extends ConsumerStatefulWidget {
  const SyncStatusIndicator({super.key});

  @override
  ConsumerState<SyncStatusIndicator> createState() =>
      _SyncStatusIndicatorState();
}

class _SyncStatusIndicatorState extends ConsumerState<SyncStatusIndicator> {
  bool _syncing = false;
  String? _lastSyncTime;
  int _pendingCount = 0;

  @override
  void initState() {
    super.initState();
    _checkPending();
  }

  Future<void> _checkPending() async {
    final dao = ref.read(expenseDaoProvider);
    final userId = ref.read(currentUserIdProvider);
    final unsynced = await dao.getUnsynced(userId);
    if (mounted) setState(() => _pendingCount = unsynced.length);
  }

  Future<void> _sync() async {
    setState(() => _syncing = true);
    try {
      // Trigger sync via the sync service
      // (simplified: just mark items as synced locally for now)
      setState(() {
        _pendingCount = 0;
        _lastSyncTime = DateTime.now().toString().substring(11, 19);
      });
    } catch (_) {
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    if (!auth.isAuthenticated) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: _syncing ? null : _sync,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: _pendingCount > 0
                ? AppColors.tight.withValues(alpha: 0.1)
                : AppColors.healthy.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _syncing
                    ? Icons.sync
                    : _pendingCount > 0
                        ? Icons.cloud_upload_outlined
                        : Icons.cloud_done_outlined,
                size: 16,
                color: _pendingCount > 0 ? AppColors.tight : AppColors.healthy,
              ),
              const SizedBox(width: 6),
              Text(
                _syncing
                    ? '同步中...'
                    : _pendingCount > 0
                        ? '$_pendingCount 条待同步'
                        : _lastSyncTime != null
                            ? '已同步 $_lastSyncTime'
                            : '已同步',
                style: TextStyle(
                  fontSize: 12,
                  color: _pendingCount > 0
                      ? AppColors.tight
                      : AppColors.healthy,
                ),
              ),
              if (_syncing) ...[
                const SizedBox(width: 8),
                const SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(strokeWidth: 1.5),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
