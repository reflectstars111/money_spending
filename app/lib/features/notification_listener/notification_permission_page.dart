import 'package:flutter/material.dart';

/// Explains notification access permission and guides the user to enable it.
///
/// Spec section 9.4 + section 15: all sensitive permissions require
/// user-initiated authorization with clear explanation.
class NotificationPermissionPage extends StatelessWidget {
  const NotificationPermissionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('通知监听权限')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero section
            Center(
              child: Icon(
                Icons.notifications_active_outlined,
                size: 80,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            const Center(
              child: Text(
                '开启自动记账',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                '授权后，系统将自动识别微信、支付宝和银行的支付通知，\n无需手动记账。',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ),

            const SizedBox(height: 32),

            // How it works
            const Text(
              '📋 工作原理',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _stepItem(context, '1', '支付完成后，系统会收到支付App的通知'),
            _stepItem(context, '2', '自动提取金额、商户、时间等信息'),
            _stepItem(context, '3', '自动分类并写入账本'),
            _stepItem(context, '4', '首页预算实时更新'),

            const SizedBox(height: 24),

            // Privacy
            const Text(
              '🔒 隐私保护',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const _PrivacyItem(
              Icons.check_circle_outline, Colors.green,
              '只读取支付通知，不读取聊天内容',
            ),
            const _PrivacyItem(
              Icons.check_circle_outline, Colors.green,
              '数据仅在本地处理，不上传原始通知',
            ),
            const _PrivacyItem(
              Icons.check_circle_outline, Colors.green,
              '可以随时关闭自动监听',
            ),
            const _PrivacyItem(
              Icons.check_circle_outline, Colors.green,
              '可以查看和删除任何识别记录',
            ),

            const SizedBox(height: 32),

            // Action button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // Open system notification access settings
                  // This is handled by MethodChannel on Android
                },
                icon: const Icon(Icons.settings),
                label: const Text('前往开启通知访问权限'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
            ),

            const SizedBox(height: 12),

            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('暂不开启，继续手动记账'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepItem(BuildContext context, String number, String text) {
    final primaryColor = Theme.of(context).primaryColor;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: primaryColor.withValues(alpha: 0.15),
            ),
            child: Center(
              child: Text(number,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  )),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 15))),
        ],
      ),
    );
  }
}

class _PrivacyItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _PrivacyItem(this.icon, this.color, this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }
}
