import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:with_you/core/entities/reading_language.dart';
import 'package:with_you/core/utils/reading_language_detector.dart';

void main() {
  group('ReadingLanguageDetector.resolveDirection', () {
    test('Arabic text reads right to left', () {
      expect(
        ReadingLanguageDetector.resolveDirection(ReadingLanguage.arabic),
        TextDirection.rtl,
      );
    });

    test('English text reads left to right', () {
      expect(
        ReadingLanguageDetector.resolveDirection(ReadingLanguage.english),
        TextDirection.ltr,
      );
    });

    test('mixed text follows the interface direction', () {
      expect(
        ReadingLanguageDetector.resolveDirection(
          ReadingLanguage.mixed,
          fallback: TextDirection.rtl,
        ),
        TextDirection.rtl,
      );

      expect(
        ReadingLanguageDetector.resolveDirection(ReadingLanguage.mixed),
        TextDirection.ltr,
      );
    });
  });
}
