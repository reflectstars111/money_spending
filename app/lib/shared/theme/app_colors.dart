import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary
  static const Color primary = Color(0xFF4CAF50);
  static const Color primaryLight = Color(0xFF81C784);
  static const Color primaryDark = Color(0xFF388E3C);

  // Budget status
  static const Color healthy = Color(0xFF4CAF50);
  static const Color tight = Color(0xFFFFA726);
  static const Color danger = Color(0xFFFF7043);
  static const Color overBudget = Color(0xFFEF5350);

  // Purchase impact status
  static const Color safe = Color(0xFF66BB6A);
  static const Color caution = Color(0xFFFFA726);
  static const Color impactDanger = Color(0xFFFF7043);
  static const Color impactOverBudget = Color(0xFFEF5350);

  // Transaction types
  static const Color expense = Color(0xFFEF5350);
  static const Color income = Color(0xFF66BB6A);

  // Neutral
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color divider = Color(0xFFE0E0E0);
  static const Color cardShadow = Color(0x1A000000);
}
