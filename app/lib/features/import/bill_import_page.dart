import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import '../../core/database/database.dart';
import '../../core/engine/dedup_engine.dart';
import '../../core/utils/id_generator.dart';
import '../../core/utils/currency_utils.dart';
import '../../shared/theme/app_colors.dart';
import '../auth/auth_provider.dart';
import '../expense/providers/expense_provider.dart';

/// Import expenses from CSV bank statements.
///
/// Supports WeChat, Alipay, and bank-exported CSV formats.
class BillImportPage extends ConsumerStatefulWidget {
  const BillImportPage({super.key});

  @override
  ConsumerState<BillImportPage> createState() => _BillImportPageState();
}

class _BillImportPageState extends ConsumerState<BillImportPage> {
  List<Map<String, String>> _previewRows = [];
  Map<String, String> _fieldMap = {
    'date': '', 'amount': '', 'merchant': '', 'remark': '', 'type': '',
  };
  List<String> _headers = [];
  bool _importing = false;
  int _importedCount = 0;
  String? _error;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );

    if (result == null || result.files.isEmpty) return;

    final file = File(result.files.single.path!);
    final content = await file.readAsString();

    final lines = content.split('\n').where((l) => l.trim().isNotEmpty).toList();
    if (lines.length < 2) {
      setState(() => _error = '文件为空或格式不正确');
      return;
    }

    // Parse headers (remove BOM if present)
    final headerLine = lines[0].replaceAll('﻿', '');
    _headers = _parseCsvLine(headerLine);

    // Auto-detect source
    _autoDetectFields(_headers);

    // Parse first 10 rows for preview
    _previewRows = lines.skip(1).take(10).map((line) {
      final values = _parseCsvLine(line);
      final row = <String, String>{};
      for (var i = 0; i < _headers.length && i < values.length; i++) {
        row[_headers[i]] = values[i];
      }
      return row;
    }).toList();

    setState(() {
      _error = null;
      _importedCount = 0;
    });
  }

  List<String> _parseCsvLine(String line) {
    final result = <String>[];
    bool inQuotes = false;
    var current = StringBuffer();

    for (var i = 0; i < line.length; i++) {
      final char = line[i];
      if (char == '"') {
        inQuotes = !inQuotes;
      } else if (char == ',' && !inQuotes) {
        result.add(current.toString().trim());
        current = StringBuffer();
      } else {
        current.write(char);
      }
    }
    result.add(current.toString().trim());
    return result;
  }

  void _autoDetectFields(List<String> headers) {
    final lower = headers.map((h) => h.toLowerCase()).toList();
    final map = <String, String>{};

    for (final h in lower) {
      if (h.contains('日期') || h.contains('时间') || h.contains('date') || h.contains('time'))
        map['date'] = headers[lower.indexOf(h)];
      if (h.contains('金额') || h.contains('amount') || h.contains('收入') || h.contains('支出'))
        map['amount'] = headers[lower.indexOf(h)];
      if (h.contains('商户') || h.contains('商家') || h.contains('交易对方') || h.contains('merchant'))
        map['merchant'] = headers[lower.indexOf(h)];
      if (h.contains('备注') || h.contains('商品') || h.contains('说明') || h.contains('remark'))
        map['remark'] = headers[lower.indexOf(h)];
      if (h.contains('类型') || h.contains('收支') || h.contains('type'))
        map['type'] = headers[lower.indexOf(h)];
    }

    setState(() => _fieldMap = map);
  }

  Future<void> _import() async {
    if (_previewRows.isEmpty) return;

    setState(() => _importing = true);

    final dao = ref.read(expenseDaoProvider);
    final userId = ref.read(currentUserIdProvider);
    var count = 0;

    try {
      for (final row in _previewRows) {
        final dateStr = _fieldMap['date']!.isNotEmpty
            ? row[_fieldMap['date']!]
            : null;
        final amountStr = _fieldMap['amount']!.isNotEmpty
            ? row[_fieldMap['amount']!]
            : null;

        if (amountStr == null) continue;

        final amount = double.tryParse(
            amountStr.replaceAll(RegExp(r'[¥￥,]'), '').trim());
        if (amount == null || amount <= 0) continue;

        final date = DateTime.tryParse(dateStr ?? '') ?? DateTime.now();
        final merchant = _fieldMap['merchant']!.isNotEmpty
            ? row[_fieldMap['merchant']!]
            : null;
        final remark = _fieldMap['remark']!.isNotEmpty
            ? row[_fieldMap['remark']!]
            : null;

        // Dedup check
        final hash = DedupEngine.generateHash(DedupInput(
          amount: amount,
          time: date,
          merchant: merchant,
          sourcePackage: 'import',
        ));

        // Check existing
        final existing = await dao.getByDedupHash(hash);
        if (existing.isNotEmpty) continue;

        await dao.createExpense(
          id: IdGenerator.generate(),
          userId: userId,
          amount: amount,
          expenseTime: date,
          merchant: merchant,
          sourceType: 'import',
          remark: remark,
          dedupHash: hash,
        );
        count++;
      }

      if (mounted) {
        ref.invalidate(allExpensesProvider);
        ref.invalidate(currentMonthExpensesProvider);
        ref.invalidate(currentMonthExpenseTotalProvider);
        setState(() => _importedCount = count);
        if (count > 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('成功导入 $count 条记录')),
          );
        }
      }
    } catch (e) {
      if (mounted) setState(() => _error = '导入失败：$e');
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('导入账单'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Pick file
            Card(
              child: InkWell(
                onTap: _pickFile,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(Icons.upload_file,
                          size: 48, color: _previewRows.isNotEmpty
                              ? AppColors.healthy
                              : Colors.grey),
                      const SizedBox(height: 12),
                      Text(
                        _previewRows.isNotEmpty
                            ? '已选择文件（${_previewRows.length} 条预览）'
                            : '点击选择 CSV 文件',
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      const Text('支持微信、支付宝、银行导出的账单',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),

            if (_previewRows.isNotEmpty) ...[
              const SizedBox(height: 16),

              // Auto-detected mapping
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('字段映射',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 8),
                      _mappingRow('日期', 'date'),
                      _mappingRow('金额', 'amount'),
                      _mappingRow('商户', 'merchant'),
                      _mappingRow('备注', 'remark'),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Preview table
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('数据预览',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('${_previewRows.length} 条',
                              style: const TextStyle(
                                  color: AppColors.textSecondary)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columnSpacing: 12,
                          columns: _headers
                              .map((h) => DataColumn(
                                  label: Text(h,
                                      style:
                                          const TextStyle(fontSize: 11))))
                              .toList(),
                          rows: _previewRows.map((row) => DataRow(
                                cells: _headers
                                    .map((h) => DataCell(
                                          Text(row[h] ?? '',
                                              style: const TextStyle(
                                                  fontSize: 11)),
                                        ))
                                    .toList(),
                              )).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],

              const SizedBox(height: 16),

              // Import button
              ElevatedButton.icon(
                onPressed: _importing ? null : _import,
                icon: _importing
                    ? const SizedBox(width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.file_download),
                label: Text(_importing ? '导入中...' : '开始导入'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppColors.healthy,
                  foregroundColor: Colors.white,
                ),
              ),

              if (_importedCount > 0) ...[
                const SizedBox(height: 8),
                Text('成功导入 $_importedCount 条记录',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.healthy)),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _mappingRow(String label, String key) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
              width: 60,
              child: Text(label,
                  style: const TextStyle(fontWeight: FontWeight.w600))),
          const Icon(Icons.arrow_forward, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _fieldMap[key]!.isNotEmpty
                    ? AppColors.healthy.withValues(alpha: 0.1)
                    : Colors.grey[100],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                _fieldMap[key]!.isNotEmpty ? _fieldMap[key]! : '未识别',
                style: TextStyle(
                  fontSize: 13,
                  color: _fieldMap[key]!.isNotEmpty
                      ? AppColors.healthy
                      : AppColors.danger,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
