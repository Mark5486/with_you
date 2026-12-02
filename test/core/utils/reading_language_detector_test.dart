import 'package:flutter_test/flutter_test.dart';
import 'package:with_you/core/utils/reading_language_detector.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';

void main() {
  group('ReadingLanguageDetector', () {
    test('detects Arabic-only text', () {
      expect(
        ReadingLanguageDetector.detect('نص عربي بالكامل'),
        ReadingLanguage.arabic,
      );
    });

    test('detects English-only text', () {
      expect(
        ReadingLanguageDetector.detect('plain english text'),
        ReadingLanguage.english,
      );
    });

    test('detects mixed text', () {
      expect(
        ReadingLanguageDetector.detect('نص عربي with english'),
        ReadingLanguage.mixed,
      );
    });

    test('treats text without letters as mixed', () {
      expect(ReadingLanguageDetector.detect('123 !!!'), ReadingLanguage.mixed);
    });
  });
}
