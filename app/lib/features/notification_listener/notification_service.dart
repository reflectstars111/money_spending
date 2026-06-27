import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/daos/expense_dao.dart';
import '../../core/engine/dedup_engine.dart';
import '../../core/utils/id_generator.dart';

/// Parsed transaction from Android notification.
class ParsedTransaction {
  final double amount;
  final String? merchant;
  final int time; // epoch millis
  final String sourceApp;
  final String sourcePackage;
  final String transactionType;
  final String rawTitle;
  final String rawContent;
  final double confidence;

  const ParsedTransaction({
    required this.amount,
    this.merchant,
    required this.time,
    required this.sourceApp,
    required this.sourcePackage,
    required this.transactionType,
    required this.rawTitle,
    required this.rawContent,
    required this.confidence,
  });

  factory ParsedTransaction.fromMap(Map<String, dynamic> map) {
    return ParsedTransaction(
      amount: (map['amount'] as num).toDouble(),
      merchant: map['merchant'] as String?,
      time: (map['time'] as num).toInt(),
      sourceApp: map['sourceApp'] as String? ?? '',
      sourcePackage: map['sourcePackage'] as String? ?? '',
      transactionType: map['transactionType'] as String? ?? 'expense',
      rawTitle: map['rawTitle'] as String? ?? '',
      rawContent: map['rawContent'] as String? ?? '',
      confidence: (map['confidence'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// Manages the EventChannel connection to Android notification listener.
class NotificationService {
  static const _channel =
      EventChannel('com.moneyspending/notification_transaction');

  StreamSubscription? _subscription;
  final Set<String> _recentHashes = {};

  /// Start listening for auto-detected transactions.
  void startListening(ExpenseDao expenseDao, String userId) {
    _subscription = _channel.receiveBroadcastStream().listen((event) {
      final data = Map<String, dynamic>.from(event as Map);
      final transaction = ParsedTransaction.fromMap(data);
      _handleTransaction(transaction, expenseDao, userId);
    });
  }

  /// Stop listening.
  void stopListening() {
    _subscription?.cancel();
    _subscription = null;
  }

  Future<void> _handleTransaction(
    ParsedTransaction tx,
    ExpenseDao expenseDao,
    String userId,
  ) async {
    final time = DateTime.fromMillisecondsSinceEpoch(tx.time);

    // Generate dedup hash
    final hash = DedupEngine.generateHash(DedupInput(
      amount: tx.amount,
      time: time,
      merchant: tx.merchant,
      sourcePackage: tx.sourcePackage,
    ));

    // Check for duplicates
    final dedupResult = DedupEngine.checkDuplicate(
      hash: hash,
      existingHashes: _recentHashes,
      hasNearbyMatch: false,
    );

    // Clean old hashes (keep last 1000)
    if (_recentHashes.length > 1000) {
      _recentHashes.clear();
    }
    _recentHashes.add(hash);

    // Dedup logic
    String status = 'confirmed';
    if (dedupResult == DedupResult.duplicate) {
      status = 'duplicate';
    } else if (dedupResult == DedupResult.possibleDuplicate) {
      status = 'pending';
    }

    // Auto-categorize if possible (simplified: no rules DB lookup for now)
    // Full auto-categorization will use RuleEngine with DB rules

    // Insert into database
    await expenseDao.createExpense(
      id: IdGenerator.generate(),
      userId: userId,
      amount: tx.amount,
      expenseTime: time,
      merchant: tx.merchant,
      sourceType: 'notification',
      sourceApp: tx.sourceApp,
      rawSummary: '${tx.rawTitle}\n${tx.rawContent}',
      confidence: tx.confidence,
      status: status,
      dedupHash: hash,
    );

    // Invalidate providers to refresh UI
    // (handled by the widget layer via ref.invalidate)
  }
}

/// Provider for the notification service.
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});
