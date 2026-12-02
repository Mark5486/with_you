import 'package:flutter_test/flutter_test.dart';
import 'package:with_you/core/utils/history_export_builder.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';

void main() {
  Reading readingAt(String id, DateTime at, String text) {
    return Reading(
      id: id,
      text: text,
      language: ReadingLanguage.arabic,
      capturedAt: at,
    );
  }

  group('HistoryExportBuilder', () {
    test('builds one file with every reading, newest first', () {
      final older = readingAt('1', DateTime(2026, 1, 1, 10), 'القراءة الأقدم');
      final newer = readingAt('2', DateTime(2026, 1, 2, 10), 'القراءة الأحدث');

      final output = HistoryExportBuilder.build([older, newer]);

      expect(output, contains('القراءة الأقدم'));
      expect(output, contains('القراءة الأحدث'));
      expect(
        output.indexOf('القراءة الأحدث'),
        lessThan(output.indexOf('القراءة الأقدم')),
      );
    });

    test('numbers entries and includes capture dates', () {
      final reading = readingAt('1', DateTime(2026, 3, 5, 9, 7), 'نص');

      final output = HistoryExportBuilder.build([reading]);

      expect(output, contains('1) 2026-03-05 09:07'));
    });

    test('handles an empty history without throwing', () {
      final output = HistoryExportBuilder.build(const []);

      expect(output.trim().isNotEmpty, true);
    });
  });
}
