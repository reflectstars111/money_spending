import 'package:flutter_test/flutter_test.dart';
import 'package:money_spending/core/engine/dedup_engine.dart';

void main() {
  group('DedupEngine', () {
    group('generateHash', () {
      test('same inputs should produce same hash', () {
        final input1 = DedupInput(
          amount: 100.50,
          time: DateTime(2026, 6, 15, 12, 30),
          merchant: '美团外卖',
          sourcePackage: 'com.tencent.mm',
        );
        final input2 = DedupInput(
          amount: 100.50,
          time: DateTime(2026, 6, 15, 12, 31), // same 5-min bucket
          merchant: '美团外卖',
          sourcePackage: 'com.tencent.mm',
        );

        expect(
          DedupEngine.generateHash(input1),
          equals(DedupEngine.generateHash(input2)),
        );
      });

      test('different amounts should produce different hash', () {
        final input1 = DedupInput(
          amount: 100.00,
          time: DateTime(2026, 6, 15, 12, 30),
          merchant: '美团外卖',
          sourcePackage: 'com.tencent.mm',
        );
        final input2 = DedupInput(
          amount: 200.00,
          time: DateTime(2026, 6, 15, 12, 31),
          merchant: '美团外卖',
          sourcePackage: 'com.tencent.mm',
        );

        expect(
          DedupEngine.generateHash(input1),
          isNot(equals(DedupEngine.generateHash(input2))),
        );
      });

      test('5-min time buckets should group correctly', () {
        final input1 = DedupInput(
          amount: 50.0,
          time: DateTime(2026, 6, 15, 12, 00),
          merchant: '',
          sourcePackage: 'test',
        );
        final input2 = DedupInput(
          amount: 50.0,
          time: DateTime(2026, 6, 15, 12, 04),
          merchant: '',
          sourcePackage: 'test',
        );
        final input3 = DedupInput(
          amount: 50.0,
          time: DateTime(2026, 6, 15, 12, 05),
          merchant: '',
          sourcePackage: 'test',
        );

        expect(DedupEngine.generateHash(input1),
            equals(DedupEngine.generateHash(input2)));
        expect(DedupEngine.generateHash(input1),
            isNot(equals(DedupEngine.generateHash(input3))));
      });
    });

    group('checkDuplicate', () {
      test('exact hash match → duplicate', () {
        const hash = 'abc123';
        final result = DedupEngine.checkDuplicate(
          hash: hash,
          existingHashes: {hash},
          hasNearbyMatch: false,
        );
        expect(result, equals(DedupResult.duplicate));
      });

      test('nearby match → possibleDuplicate', () {
        final result = DedupEngine.checkDuplicate(
          hash: 'abc123',
          existingHashes: {},
          hasNearbyMatch: true,
        );
        expect(result, equals(DedupResult.possibleDuplicate));
      });

      test('no match → normal', () {
        final result = DedupEngine.checkDuplicate(
          hash: 'abc123',
          existingHashes: {},
          hasNearbyMatch: false,
        );
        expect(result, equals(DedupResult.normal));
      });
    });

    group('isWithinTimeWindow', () {
      test('3 min apart → within window', () {
        expect(
          DedupEngine.isWithinTimeWindow(
            DateTime(2026, 6, 15, 12, 0),
            DateTime(2026, 6, 15, 12, 3),
          ),
          isTrue,
        );
      });

      test('6 min apart → outside window', () {
        expect(
          DedupEngine.isWithinTimeWindow(
            DateTime(2026, 6, 15, 12, 0),
            DateTime(2026, 6, 15, 12, 6),
          ),
          isFalse,
        );
      });

      test('exactly 5 min → within window', () {
        expect(
          DedupEngine.isWithinTimeWindow(
            DateTime(2026, 6, 15, 12, 0),
            DateTime(2026, 6, 15, 12, 5),
          ),
          isTrue,
        );
      });
    });
  });
}
