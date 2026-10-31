import 'dart:async';

import 'package:camera/camera.dart' as camera;
import 'package:flutter_tesseract_ocr/flutter_tesseract_ocr.dart';

import '../constants/app_strings.dart';
import '../errors/error_handlers.dart';
import '../errors/exceptions.dart';
import 'text_recognition_service.dart';




class TextRecognitionServiceImpl
    with RecognitionErrorHandler
    implements TextRecognitionService {
  static const String _languages = 'ara+eng';



  static const Duration _recognitionTimeout = Duration(seconds: 60);

  @override
  Future<String> recognizeText(camera.XFile image) async {
    try {
      final raw = await FlutterTesseractOcr.extractText(
        image.path,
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
      throw const RecognitionException(AppStrings.recognitionTimedOut);
    } catch (error) {
      throw handleRecognitionException(error);
    }
  }



  String _normalize(String raw) {
    return raw
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }
}
