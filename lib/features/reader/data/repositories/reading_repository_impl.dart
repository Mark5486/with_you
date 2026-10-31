import 'package:dartz/dartz.dart';

import 'package:with_you/core/errors/exceptions.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/core/services/camera_service.dart';
import 'package:with_you/core/services/image_cleaner.dart';
import 'package:with_you/core/services/text_recognition_service.dart';
import 'package:with_you/core/utils/safe_executor.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/repositories/reading_repository.dart';

import '../datasources/reading_local_data_source.dart';
import '../model/reading_model.dart';

class ReadingRepositoryImpl with SafeExecutor implements ReadingRepository {
  ReadingRepositoryImpl({
    required ReadingLocalDataSource localDataSource,
    required CameraService cameraService,
    required TextRecognitionService recognitionService,
    required ImageCleaner imageCleaner,
  }) : _localDataSource = localDataSource,
       _cameraService = cameraService,
       _recognitionService = recognitionService,
       _imageCleaner = imageCleaner;

  final ReadingLocalDataSource _localDataSource;
  final CameraService _cameraService;
  final TextRecognitionService _recognitionService;
  final ImageCleaner _imageCleaner;


  Future<void> _ensureBoxOpen() async {
    if (!_localDataSource.isBoxOpen) {
      await _localDataSource.openBox();
    }
  }

  ReadingModel _toModel(Reading reading) {
    return reading is ReadingModel
        ? reading
        : ReadingModel(
          id: reading.id,
          text: reading.text,
          language: reading.language,
          capturedAt: reading.capturedAt,
        );
  }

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

        try {
          final text = await _recognitionService.recognizeText(image);

          return ReadingModel(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            text: text,
            language: _detectLanguage(text),
            capturedAt: DateTime.now(),
          );
        } finally {


          await _imageCleaner.delete(image.path);
        }
      },
    );
  }

  @override
  Future<Either<Failure, List<Reading>>> getReadings({
    int limit = maxStoredReadings,
  }) {
    return execute(
      action: () async {
        await _ensureBoxOpen();

        final models = await _localDataSource.getReadings(limit: limit);

        return models.map((model) => model.toEntity()).toList();
      },
    );
  }

  @override
  Future<Either<Failure, Reading>> getReading(String readingId) {
    return execute(
      action: () async {
        await _ensureBoxOpen();

        final model = await _localDataSource.getReading(readingId);

        if (model == null) {
          throw const CacheException('القراءة غير موجودة في السجل');
        }

        return model.toEntity();
      },
    );
  }

  @override
  Future<Either<Failure, Reading>> saveReading(Reading reading) {
    return execute(
      action: () async {
        await _ensureBoxOpen();

        final model = _toModel(reading);

        return (await _localDataSource.saveReading(model)).toEntity();
      },
    );
  }

  @override
  Future<Either<Failure, void>> deleteReading(String readingId) {
    return execute(
      action: () async {
        await _ensureBoxOpen();

        await _localDataSource.deleteReading(readingId);
      },
    );
  }

  ReadingLanguage _detectLanguage(String text) {
    final arabicCount = RegExp(r'[\u0600-\u06FF]').allMatches(text).length;
    final latinCount = RegExp(r'[a-zA-Z]').allMatches(text).length;

    if (arabicCount == 0 && latinCount == 0) return ReadingLanguage.mixed;
    if (arabicCount == 0) return ReadingLanguage.english;
    if (latinCount == 0) return ReadingLanguage.arabic;
    return ReadingLanguage.mixed;
  }
}
