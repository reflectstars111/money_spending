import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/database/database.dart';
import '../../core/utils/currency_utils.dart';
import '../../shared/theme/app_colors.dart';
import '../auth/auth_provider.dart';
import '../expense/providers/expense_provider.dart';

/// Export expense/income data to CSV or Excel format.
class DataExportPage extends ConsumerStatefulWidget {
  const DataExportPage({super.key});

  @override
  ConsumerState<DataExportPage> createState() => _DataExportPageState();
}

class _DataExportPageState extends ConsumerState<DataExportPage> {
  String _format = 'csv';
  DateTimeRange? _dateRange;
  bool _exporting = false;
  String? _result;

  Future<void> _export() async {
    setState(() {
      _exporting = true;
      _result = null;
    });

    try {
      final dao = ref.read(expenseDaoProvider);
      final userId = ref.read(currentUserIdProvider);

      // Get all expenses (respecting date filter)
      final expenses = _dateRange != null
          ? (await dao.getAllExpenses(userId))
              .where((e) =>
                  e.expenseTime.isAfter(_dateRange!.start) &&
                  e.expenseTime.isBefore(
                      _dateRange!.end.add(const Duration(days: 1))))
              .toList()
          : await dao.getAllExpenses(userId);

      // Build CSV
      final csv = StringBuffer();
      // BOM for Excel UTF-8 compatibility
      csv.writeln('﻿');
      csv.writeln('日期,金额,分类,商户,账户,备注,来源,计入预算');

      for (final e in expenses) {
        csv.writeln([
          e.expenseTime.toString().substring(0, 10),
          e.amount.toStringAsFixed(2),
          e.categoryId ?? '',
          e.merchant ?? '',
          e.accountId ?? '',
          e.remark ?? '',
          e.sourceType ?? '',
          e.isBudgeted ? '是' : '否',
        ].join(','));
      }

      // Save to file
      final dir = await getApplicationDocumentsDirectory();
      final fileName =
          'expenses_${DateTime.now().toString().substring(0, 10)}.$_format';
      final file = File('${dir.path}/$fileName');
      await file.writeAsString(csv.toString());

      if (mounted) {
        setState(() {
          _result = '导出成功！\n文件保存至：${file.path}';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _result = '导出失败：$e');
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('数据导出')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Format selector
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('导出格式',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'csv', label: Text('CSV（推荐）')),
                        // ButtonSegment(value: 'excel', label: Text('Excel')),
                      ],
                      selected: {_format},
                      onSelectionChanged: (v) =>
                          setState(() => _format = v.first),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Date range
            Card(
              child: ListTile(
                leading: const Icon(Icons.date_range),
                title: const Text('日期范围'),
                subtitle: Text(_dateRange != null
                    ? '${_dateRange!.start.toString().substring(0, 10)} ~ ${_dateRange!.end.toString().substring(0, 10)}'
                    : '全部数据'),
                trailing: TextButton(
                  onPressed: _dateRange != null
                      ? () => setState(() => _dateRange = null)
                      : null,
                  child: const Text('清除'),
                ),
                onTap: () async {
                  final picked = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) setState(() => _dateRange = picked);
                },
              ),
            ),

            const SizedBox(height: 24),

            // Info
            Card(
              color: Colors.blue.shade50,
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('💡 导出说明',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    Text(
                      '• CSV 格式可用 Excel / WPS 打开\n'
                      '• 导出内容：日期、金额、分类、商户、账户、备注、来源',
                      style: TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Export button
            ElevatedButton.icon(
              onPressed: _exporting ? null : _export,
              icon: _exporting
                  ? const SizedBox(width: 18, height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.file_download),
              label: Text(_exporting ? '导出中...' : '导出数据'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),

            if (_result != null) ...[
              const SizedBox(height: 16),
              Card(
                color: _result!.contains('成功')
                    ? Colors.green.shade50
                    : Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(_result!, style: const TextStyle(fontSize: 14)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
