import 'package:flutter_test/flutter_test.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';

void main() {
  Reading build(String text) {
    return Reading(
      id: '1',
      text: text,
      language: ReadingLanguage.arabic,
      capturedAt: DateTime(2026),
    );
  }

  group('Reading.preview', () {
    test('keeps short text untouched', () {
      expect(build('نص قصير').preview, 'نص قصير');
    });

    test('collapses line breaks into single spaces', () {
      expect(build('سطر أول\n\nسطر تاني').preview, 'سطر أول سطر تاني');
    });

    test('adds an ellipsis when the text is longer than the preview', () {
      final preview = build('كلمة ' * 40).preview;

      expect(preview.endsWith('…'), true);
      expect(preview.length, lessThanOrEqualTo(61));
    });

    test('never cuts an emoji in half', () {
      final text = '${'a' * 59}😀${'b' * 10}';

      final preview = build(text).preview;

      expect(preview.contains('😀'), true);

      final hasLoneSurrogate = preview.runes.any(
        (rune) => rune >= 0xD800 && rune <= 0xDFFF,
      );

      expect(hasLoneSurrogate, false);
    });
  });

  group('Reading.wordCount', () {
    test('counts words across line breaks', () {
      expect(build('واحد اثنين\nثلاثة').wordCount, 3);
    });

    test('ignores extra whitespace', () {
      expect(build('   واحد    اثنين   ').wordCount, 2);
    });
  });
}
