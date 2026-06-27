import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_client.dart';
import '../../core/engine/budget_engine.dart';
import '../../shared/theme/app_colors.dart';
import '../budget/providers/budget_provider.dart';
import '../expense/providers/expense_provider.dart';

/// AI consumption advice page — calls DeepSeek API via Django backend.
class AiAdvicePage extends ConsumerStatefulWidget {
  const AiAdvicePage({super.key});

  @override
  ConsumerState<AiAdvicePage> createState() => _AiAdvicePageState();
}

class _AiAdvicePageState extends ConsumerState<AiAdvicePage> {
  final _apiClient = ApiClient();
  bool _loading = false;
  String? _advice;
  String? _error;
  String _mode = 'planning'; // planning / saving

  Future<void> _fetchAdvice() async {
    setState(() {
      _loading = true;
      _error = null;
      _advice = null;
    });

    try {
      final summary = await ref.read(budgetSummaryProvider.future);
      if (summary == null) {
        setState(() {
          _error = '请先设置本月预算';
          _loading = false;
        });
        return;
      }

      final data = {
        'month_budget': summary.spendingBudget,
        'saving_target': summary.savingTarget,
        'spent_so_far': summary.spentSoFar,
        'remaining_days': summary.remainingDays,
        'current_daily_available': summary.dailyAvailable,
        'recent_7_day_avg_spending': summary.recent7DayAvg,
        'top_overspent_categories': <String>[],
      };

      Response response;
      if (_mode == 'planning') {
        response = await _apiClient.getPlanningAdvice(data);
      } else {
        response = await _apiClient.getSavingAdvice(data);
      }

      final body = response.data as Map<String, dynamic>;
      if (body['success'] == true) {
        setState(() => _advice = body['advice'] as String);
      } else {
        setState(() => _error = body['advice'] ?? 'AI 服务暂不可用');
      }
    } catch (e) {
      setState(() => _error = '请求失败，请检查网络连接');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI 消费建议')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Mode selector
            Card(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'planning', label: Text('预算分析')),
                    ButtonSegment(value: 'saving', label: Text('节省建议')),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (v) =>
                      setState(() => _mode = v.first),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Fetch button
            ElevatedButton.icon(
              onPressed: _loading ? null : _fetchAdvice,
              icon: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.auto_awesome),
              label: Text(_loading ? 'AI 分析中...' : '获取 AI 建议'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                backgroundColor: const Color(0xFF6C63FF),
                foregroundColor: Colors.white,
              ),
            ),

            if (_error != null) ...[
              const SizedBox(height: 16),
              _buildCard(
                icon: Icons.error_outline,
                iconColor: AppColors.danger,
                title: '提示',
                content: _error!,
              ),
            ],

            if (_advice != null) ...[
              const SizedBox(height: 16),
              _buildCard(
                icon: Icons.tips_and_updates,
                iconColor: const Color(0xFF6C63FF),
                title: _mode == 'planning' ? '预算分析' : '节省建议',
                content: _advice!,
              ),
            ],

            if (_advice == null && _error == null && !_loading) ...[
              const SizedBox(height: 32),
              Center(
                child: Column(
                  children: [
                    Icon(Icons.auto_awesome,
                        size: 64, color: Colors.grey[300]),
                    const SizedBox(height: 12),
                    const Text(
                      '点击上方按钮获取 AI 建议\nDeepSeek 将根据你的预算数据智能分析',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String content,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor, size: 22),
                const SizedBox(width: 8),
                Text(title,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: iconColor)),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              content,
              style: const TextStyle(
                  fontSize: 15, height: 1.6, color: AppColors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}
