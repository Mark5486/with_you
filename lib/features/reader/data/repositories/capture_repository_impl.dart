import 'package:camera/camera.dart' as camera;
import 'package:dartz/dartz.dart';

import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/core/services/camera_service.dart';
import 'package:with_you/core/services/image_cleaner.dart';
import 'package:with_you/core/services/image_picker_service.dart';
import 'package:with_you/core/services/text_recognition_service.dart';
import 'package:with_you/core/utils/ocr_text_cleaner.dart';
import 'package:with_you/core/utils/reading_language_detector.dart';
import 'package:with_you/core/utils/safe_executor.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/repositories/capture_repository.dart';

import '../model/reading_model.dart';

class CaptureRepositoryImpl with SafeExecutor implements CaptureRepository {
  CaptureRepositoryImpl({
    required CameraService cameraService,
    required TextRecognitionService recognitionService,
    required ImageCleaner imageCleaner,
    required ImagePickerService imagePicker,
  }) : _cameraService = cameraService,
       _recognitionService = recognitionService,
       _imageCleaner = imageCleaner,
       _imagePicker = imagePicker;

  final CameraService _cameraService;
  final TextRecognitionService _recognitionService;
  final ImageCleaner _imageCleaner;
  final ImagePickerService _imagePicker;

  @override
  Future<Either<Failure, bool>> startCamera() {
    return execute(
      action: () async {
        await _cameraService.initialize();

        return _cameraService.isTorchAvailable;
      },
    );
  }

  @override
  Future<Either<Failure, void>> releaseCamera() {
    return execute(
      action: () async {
        await _cameraService.dispose();
      },
    );
  }

  @override
  Future<Either<Failure, bool>> toggleTorch() {
    return execute(
      action: () async {
        await _cameraService.toggleTorch();

        return _cameraService.isTorchOn;
      },
    );
  }

  @override
  Future<Either<Failure, Reading>> captureAndRecognize() {
    return execute(
      action: () async {
        if (!_cameraService.isInitialized) {
          await _cameraService.initialize();
        }

        final image = await _cameraService.capture();

        return _readImage(image, mirrored: true);
      },
    );
  }

  @override
  Future<Either<Failure, Reading?>> pickAndRecognize() {
    return execute(
      action: () async {
        final image = await _imagePicker.pickImage();

        if (image == null) return null;

        return _readImage(image, mirrored: false);
      },
    );
  }

  Future<Reading> _readImage(
    camera.XFile image, {
    required bool mirrored,
  }) async {
    try {
      final rawText =
          mirrored
              ? await _recognitionService.recognizeText(image)
              : await _recognitionService.recognizeText(image, mirrored: false);

      final text = OcrTextCleaner.clean(rawText);

      return ReadingModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        text: text,
        language: ReadingLanguageDetector.detect(text),
        capturedAt: DateTime.now(),
      );
    } finally {
      await _imageCleaner.delete(image.path);
    }
  }
}
