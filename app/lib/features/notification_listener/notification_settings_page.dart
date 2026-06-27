import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../shared/theme/app_colors.dart';

/// Settings page for notification monitoring preferences.
///
/// Users can:
/// - Enable/disable auto-detection
/// - Select which apps to monitor
/// - View detection statistics
class NotificationSettingsPage extends ConsumerStatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  ConsumerState<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState
    extends ConsumerState<NotificationSettingsPage> {
  bool _autoDetectEnabled = true;
  final Map<String, bool> _monitoredApps = {
    '微信': true,
    '支付宝': true,
    '银行App': true,
    '信用卡App': false,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('自动记账设置')),
      body: ListView(
        children: [
          // Master switch
          const SizedBox(height: 8),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SwitchListTile(
              title: const Text('自动识别支付通知',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text(
                  '开启后，微信、支付宝的支付通知将被自动识别并记录'),
              value: _autoDetectEnabled,
              onChanged: (v) => setState(() => _autoDetectEnabled = v),
            ),
          ),

          if (_autoDetectEnabled) ...[
            // Monitored apps
            const SizedBox(height: 8),
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('监听的App',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    ..._monitoredApps.entries.map((entry) => SwitchListTile(
                          title: Text(entry.key),
                          value: entry.value,
                          onChanged: (v) => setState(
                              () => _monitoredApps[entry.key] = v),
                          dense: true,
                        )),
                  ],
                ),
              ),
            ),
          ],

          // Permission status
          const SizedBox(height: 16),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('通知访问权限',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.check_circle, color: AppColors.healthy, size: 20),
                      const SizedBox(width: 8),
                      const Text('已授权'),
                      const Spacer(),
                      TextButton(
                        onPressed: () =>
                            context.push('/notification-permission'),
                        child: const Text('查看详情'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Danger zone
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('隐私设置',
                style: TextStyle(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.bold,
                    fontSize: 13)),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('不上传原始通知内容'),
                  subtitle: const Text('仅保存金额、时间、商户等结构化数据'),
                  value: true,
                  onChanged: (_) {},
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('清除已忽略记录',
                      style: TextStyle(color: AppColors.danger)),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('确认清除'),
                        content: const Text('将永久删除所有已忽略的自动识别记录'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('取消'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('确认清除',
                                style: TextStyle(color: AppColors.danger)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
