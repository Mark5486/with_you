import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:with_you/core/services/ocr_image_preprocessor.dart';

void main() {
  const preprocessor = OcrImagePreprocessor();

  Uint8List buildPng({required int width, required int height}) {
    final image = img.Image(width: width, height: height);

    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        image.setPixelRgb(x, y, (x * 7) % 256, (y * 5) % 256, 128);
      }
    }

    return Uint8List.fromList(img.encodePng(image));
  }

  Uint8List referencePreprocess(Uint8List bytes) {
    final decoded = img.decodeImage(bytes)!;

    var processed = decoded;

    if (processed.width < OcrImagePreprocessor.minWidth) {
      processed = img.copyResize(
        processed,
        width: OcrImagePreprocessor.minWidth,
      );
    }

    processed = img.grayscale(processed);
    processed = img.contrast(
      processed,
      contrast: OcrImagePreprocessor.contrastBoost,
    );

    return img.encodePng(processed);
  }

  group('OcrImagePreprocessor', () {
    test('upscales narrow images to the minimum OCR width', () async {
      final output = await preprocessor.preprocess(
        buildPng(width: 400, height: 200),
      );

      final decoded = img.decodePng(output!);

      expect(decoded, isNotNull);
      expect(decoded!.width, OcrImagePreprocessor.minWidth);
    });

    test('keeps the width of already wide images', () async {
      final output = await preprocessor.preprocess(
        buildPng(width: 2000, height: 1000),
      );

      final decoded = img.decodePng(output!);

      expect(decoded, isNotNull);
      expect(decoded!.width, 2000);
    });

    test('produces a grayscale image so OCR sees one channel', () async {
      final output = await preprocessor.preprocess(
        buildPng(width: 600, height: 300),
      );

      final decoded = img.decodePng(output!)!;

      for (var y = 0; y < decoded.height; y += 50) {
        for (var x = 0; x < decoded.width; x += 50) {
          final pixel = decoded.getPixel(x, y);

          expect(pixel.r, pixel.g);
          expect(pixel.g, pixel.b);
        }
      }
    });

    test('returns null when the image cannot be decoded', () async {
      final garbage = Uint8List.fromList([1, 2, 3, 4, 5]);

      expect(await preprocessor.preprocess(garbage), isNull);
    });

    test('produces the same bytes as the sequential pipeline', () async {
      final input = buildPng(width: 900, height: 600);

      final output = await preprocessor.preprocess(input);

      expect(output, referencePreprocess(input));
    });

    test('returns before the pixel work runs', () async {
      final input = buildPng(width: 1200, height: 1200);

      final stopwatch = Stopwatch()..start();

      final pending = preprocessor.preprocess(input);
      final returnMs = stopwatch.elapsedMilliseconds;

      final output = await pending;
      final totalMs = stopwatch.elapsedMilliseconds;

      expect(output, isNotNull);
      expect(returnMs * 4, lessThan(totalMs));
    });
  });
}
