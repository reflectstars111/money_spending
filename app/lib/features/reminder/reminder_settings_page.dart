import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/theme/app_colors.dart';

/// Reminder notification settings.
///
/// Controls which budget alerts the user receives.
class ReminderSettingsPage extends ConsumerStatefulWidget {
  const ReminderSettingsPage({super.key});

  @override
  ConsumerState<ReminderSettingsPage> createState() =>
      _ReminderSettingsPageState();
}

class _ReminderSettingsPageState extends ConsumerState<ReminderSettingsPage> {
  final Map<String, bool> _reminders = {
    'budget_80': true,    // 预算使用 80%
    'category_over': true, // 分类超支
    'daily_over': false,  // 今日超日均
    'bill_due': true,     // 固定支出到期
    'saving_risk': true,  // 存钱目标风险
    'large_expense': false, // 大额支出
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('提醒设置')),
      body: ListView(
        children: [
          const SizedBox(height: 8),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('预算使用 80%',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('当月预算使用超过80%时提醒'),
                  value: _reminders['budget_80']!,
                  onChanged: (v) =>
                      setState(() => _reminders['budget_80'] = v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('分类超支',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('某分类支出超过分类预算上限'),
                  value: _reminders['category_over']!,
                  onChanged: (v) =>
                      setState(() => _reminders['category_over'] = v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('日支出超日均',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('今日支出超过建议日均可花'),
                  value: _reminders['daily_over']!,
                  onChanged: (v) =>
                      setState(() => _reminders['daily_over'] = v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('固定支出到期',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('房租、水电等固定支出即将扣款'),
                  value: _reminders['bill_due']!,
                  onChanged: (v) =>
                      setState(() => _reminders['bill_due'] = v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('存钱目标风险',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('预计本月无法完成存钱目标'),
                  value: _reminders['saving_risk']!,
                  onChanged: (v) =>
                      setState(() => _reminders['saving_risk'] = v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('大额支出提醒',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('单笔支出超过设置金额时提醒'),
                  value: _reminders['large_expense']!,
                  onChanged: (v) =>
                      setState(() => _reminders['large_expense'] = v),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('提醒说明',
                style: TextStyle(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.bold,
                    fontSize: 13)),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                '• 提醒由本地计算触发，不需要联网\n'
                '• 每次新增支出后会自动检查是否触发提醒\n'
                '• 可以根据需要随时开启或关闭各类提醒',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
