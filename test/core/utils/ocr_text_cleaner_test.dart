import 'package:flutter_test/flutter_test.dart';
import 'package:with_you/core/utils/ocr_text_cleaner.dart';

void main() {
  group('OcrTextCleaner', () {
    test('returns empty string for empty input', () {
      expect(OcrTextCleaner.clean(''), '');
      expect(OcrTextCleaner.clean('   \n  '), '');
    });

    test('joins lines broken mid-sentence with a space', () {
      const raw = 'ده سطر مكسور\nفي النص الأصلي\nبسبب الورقة';

      expect(
        OcrTextCleaner.clean(raw),
        'ده سطر مكسور في النص الأصلي بسبب الورقة',
      );
    });

    test('keeps sentence boundaries on separate lines', () {
      const raw = 'انتهت الجملة الأولى.\nبداية جملة تانية.';

      expect(
        OcrTextCleaner.clean(raw),
        'انتهت الجملة الأولى.\nبداية جملة تانية.',
      );
    });

    test('drops symbol-only lines but keeps Arabic text', () {
      const raw = 'نص عربي نظيف\n|~__^\nسطر تاني';

      expect(OcrTextCleaner.clean(raw), 'نص عربي نظيف سطر تاني');
    });

    test('removes stray OCR symbols between words', () {
      const raw = 'كلمة | كلمة ~ كلمة';

      expect(OcrTextCleaner.clean(raw), 'كلمة كلمة كلمة');
    });

    test('collapses repeated spaces and blank lines', () {
      const raw = 'كلمة    كلمة.\n\n\n\nفقرة جديدة';

      expect(OcrTextCleaner.clean(raw), 'كلمة كلمة.\n\nفقرة جديدة');
    });

    test('keeps English text untouched', () {
      const raw = 'Hello world this is\na broken line.';

      expect(OcrTextCleaner.clean(raw), 'Hello world this is a broken line.');
    });
  });
}
