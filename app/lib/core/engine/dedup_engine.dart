import 'dart:convert';
import 'package:crypto/crypto.dart';

/// Result of dedup check.
enum DedupResult {
  /// Normal - new transaction, no duplicates found
  normal,

  /// Possible duplicate - similar transaction within time tolerance
  possibleDuplicate,

  /// Confirmed duplicate - exact match found
  duplicate,
}

/// Dedup check input data.
class DedupInput {
  final double amount;
  final DateTime time;
  final String? merchant;
  final String sourcePackage;

  const DedupInput({
    required this.amount,
    required this.time,
    this.merchant,
    required this.sourcePackage,
  });
}

/// Deduplication engine for auto-detected transactions.
///
/// Implements spec section 13:
/// - Generates dedup hash from amount + time window + merchant + source
/// - 5-minute time tolerance for duplicate detection
/// - Returns status: normal / possibleDuplicate / duplicate
class DedupEngine {
  /// Generate a dedup hash for a transaction.
  ///
  /// Uses: rounded amount + time bucket (5min) + merchant + source
  static String generateHash(DedupInput input) {
    // Round amount to 2 decimal places to handle floating point
    final roundedAmount = input.amount.toStringAsFixed(2);

    // Bucket time to 5-minute windows
    final minuteBucket = input.time.minute - (input.time.minute % 5);
    final timeKey =
        '${input.time.year}-${input.time.month}-${input.time.day}-${input.time.hour}-$minuteBucket';

    final merchant = input.merchant ?? '';

    final raw =
        '$roundedAmount|$timeKey|$merchant|${input.sourcePackage}';
    final bytes = utf8.encode(raw);
    return sha256.convert(bytes).toString();
  }

  /// Check if a transaction is a duplicate.
  ///
  /// [existingHashes] — set of known dedup hashes
  /// [existingSimilar] — list of similar transactions (same amount, similar time)
  static DedupResult checkDuplicate({
    required String hash,
    required Set<String> existingHashes,
    required bool hasNearbyMatch,
  }) {
    if (existingHashes.contains(hash)) {
      return DedupResult.duplicate;
    }
    if (hasNearbyMatch) {
      return DedupResult.possibleDuplicate;
    }
    return DedupResult.normal;
  }

  /// Check if two transactions are similar (within 5-minute tolerance).
  static bool isWithinTimeWindow(DateTime t1, DateTime t2) {
    final diff = t1.difference(t2).abs();
    return diff.inMinutes <= 5;
  }
}
