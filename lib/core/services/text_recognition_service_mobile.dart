import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart' as camera;
import 'package:flutter_tesseract_ocr/flutter_tesseract_ocr.dart';

import '../errors/error_handlers.dart';
import '../errors/exceptions.dart';
import 'ocr_image_preprocessor.dart';
import 'text_recognition_service.dart';

class TextRecognitionServiceImpl
    with RecognitionErrorHandler
    implements TextRecognitionService {
  TextRecognitionServiceImpl({
    OcrImagePreprocessor preprocessor = const OcrImagePreprocessor(),
  }) : _preprocessor = preprocessor;

  static const String _languages = 'ara+eng';

  static const Duration _recognitionTimeout = Duration(seconds: 60);

  final OcrImagePreprocessor _preprocessor;

  @override
  Future<String> recognizeText(
    camera.XFile image, {
    bool mirrored = true,
  }) async {
    File? tempFile;

    try {
      final ocrPath = await _prepareImage(image, (file) => tempFile = file);

      final raw = await FlutterTesseractOcr.extractText(
        ocrPath,
        language: _languages,
      ).timeout(_recognitionTimeout);

      final text = _normalize(raw);

      if (text.isEmpty) {
        throw const NoTextFoundException();
      }

      return text;
    } on NoTextFoundException {
      rethrow;
    } on TimeoutException {
      throw const RecognitionTimeoutException();
    } catch (error) {
      throw handleRecognitionException(error);
    } finally {
      await _deleteTemp(tempFile);
    }
  }

  Future<String> _prepareImage(
    camera.XFile image,
    void Function(File file) track,
  ) async {
    try {
      final bytes = await image.readAsBytes();
      final processed = _preprocessor.preprocess(bytes);

      if (identical(processed, bytes)) return image.path;

      final temp = File('${image.path}.ocr.png');
      await temp.writeAsBytes(processed, flush: true);
      track(temp);

      return temp.path;
    } catch (_) {
      return image.path;
    }
  }

  Future<void> _deleteTemp(File? file) async {
    if (file == null) return;

    try {
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }

  String _normalize(String raw) {
    return raw
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }
}
