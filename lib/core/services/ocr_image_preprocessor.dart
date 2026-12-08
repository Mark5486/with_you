import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

class OcrImagePreprocessor {
  const OcrImagePreprocessor();

  static const int minWidth = 1500;

  static const num contrastBoost = 140;

  Future<Uint8List?> preprocess(Uint8List imageBytes) {
    return compute(_preprocess, imageBytes);
  }

  static Uint8List? _preprocess(Uint8List imageBytes) {
    final decoded = img.decodeImage(imageBytes);

    if (decoded == null) return null;

    var processed = decoded;

    if (processed.width < minWidth) {
      processed = img.copyResize(processed, width: minWidth);
    }

    processed = img.grayscale(processed);
    processed = img.contrast(processed, contrast: contrastBoost);

    return img.encodePng(processed);
  }
}
