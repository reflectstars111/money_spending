import 'package:intl/intl.dart';

/// Currency formatting utilities.
class CurrencyUtils {
  CurrencyUtils._();

  static final _formatter = NumberFormat.currency(
    locale: 'zh_CN',
    symbol: '¥',
    decimalDigits: 2,
  );

  static final _compactFormatter = NumberFormat.currency(
    locale: 'zh_CN',
    symbol: '¥',
    decimalDigits: 0,
  );

  /// Format a decimal amount as currency string (e.g., ¥1,500.00).
  static String format(double amount) {
    return _formatter.format(amount);
  }

  /// Format a decimal amount without decimals (e.g., ¥1,500).
  static String formatCompact(double amount) {
    return _compactFormatter.format(amount);
  }

  /// Format just the number part (e.g., 1,500.00).
  static String formatNumber(double amount) {
    return NumberFormat('#,##0.00', 'zh_CN').format(amount);
  }

  /// Parse a currency string back to a double.
  static double parse(String value) {
    final cleaned = value.replaceAll(RegExp(r'[¥,￥\s]'), '');
    return double.tryParse(cleaned) ?? 0.0;
  }
}
