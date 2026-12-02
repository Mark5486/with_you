import 'package:flutter_test/flutter_test.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/utils/reading_retention.dart';

Reading readingAt(String id, int day, {bool pinned = false}) {
  return Reading(
    id: id,
    text: 'نص $id',
    language: ReadingLanguage.arabic,
    capturedAt: DateTime(2026, 1, day),
    isPinned: pinned,
  );
}

void main() {
  group('ReadingRetention.recentFirst', () {
    test('orders by capture date, newest first', () {
      final readings = [
        readingAt('a', 1),
        readingAt('c', 3),
        readingAt('b', 2),
      ];

      expect(ReadingRetention.recentFirst(readings).map((r) => r.id), [
        'c',
        'b',
        'a',
      ]);
    });

    test('keeps the newest readings when over the limit', () {
      final readings = [
        readingAt('a', 1),
        readingAt('c', 3),
        readingAt('b', 2),
      ];

      expect(
        ReadingRetention.recentFirst(readings, limit: 2).map((r) => r.id),
        ['c', 'b'],
      );
    });

    test('does not let a pinned reading displace the newest one', () {
      final readings = [
        readingAt('old-pinned', 1, pinned: true),
        readingAt('newest', 9),
      ];

      expect(ReadingRetention.recentFirst(readings).first.id, 'newest');
    });
  });

  group('ReadingRetention.select', () {
    test('keeps pinned readings instead of pruning them', () {
      final readings = [
        readingAt('old-pinned', 1, pinned: true),
        readingAt('newest', 10),
        readingAt('older', 9),
      ];

      final kept = ReadingRetention.select(readings, limit: 2);

      expect(kept.map((r) => r.id), ['old-pinned', 'newest']);
    });

    test('returns every reading when under the limit', () {
      final readings = [readingAt('a', 1), readingAt('b', 2)];

      expect(ReadingRetention.select(readings, limit: 5).length, 2);
    });

    test('never returns more than the limit', () {
      final readings = List.generate(8, (i) => readingAt('r$i', i + 1));

      expect(ReadingRetention.select(readings, limit: 3).length, 3);
    });
  });
}
