import 'package:flutter_test/flutter_test.dart';
import 'package:with_you/features/reader/data/model/reading_model.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';

void main() {
  group('ReadingModel pin serialization', () {
    test('round-trips isPinned through the map', () {
      final model = ReadingModel(
        id: '1',
        text: 'نص',
        language: ReadingLanguage.arabic,
        capturedAt: DateTime(2026),
        isPinned: true,
      );

      final restored = ReadingModel.fromMap(model.toMap());

      expect(restored.isPinned, true);
    });

    test('uses the box key when the stored map has no id', () {
      final restored = ReadingModel.fromMap(const {
        'text': 'نص قديم',
        'language': 'arabic',
        'capturedAt': '2026-01-01T00:00:00.000',
      }, fallbackId: 'legacy-key');

      expect(restored.id, 'legacy-key');
    });

    test('keeps the stored id over the fallback key', () {
      final restored = ReadingModel.fromMap(const {
        'id': 'real-id',
        'text': 'نص',
        'language': 'english',
        'capturedAt': '2026-01-01T00:00:00.000',
      }, fallbackId: 'box-key');

      expect(restored.id, 'real-id');
      expect(restored.language, ReadingLanguage.english);
    });

    test('defaults to unpinned for old saved readings', () {
      final restored = ReadingModel.fromMap(const {
        'id': '1',
        'text': 'نص قديم',
        'language': 'arabic',
        'capturedAt': '2026-01-01T00:00:00.000',
      });

      expect(restored.isPinned, false);
    });
  });
}
