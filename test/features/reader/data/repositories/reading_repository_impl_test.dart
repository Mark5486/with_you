import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/core/services/camera_service.dart';
import 'package:with_you/core/services/image_cleaner.dart';
import 'package:with_you/core/services/text_recognition_service.dart';
import 'package:with_you/features/reader/data/datasources/reading_local_data_source.dart';
import 'package:with_you/features/reader/data/model/reading_model.dart';
import 'package:with_you/features/reader/data/repositories/reading_repository_impl.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/repositories/reading_repository.dart';

import 'package:camera/camera.dart' as camera;

class MockReadingLocalDataSource extends Mock
    implements ReadingLocalDataSource {}

class MockCameraService extends Mock implements CameraService {}

class MockTextRecognitionService extends Mock
    implements TextRecognitionService {}

class MockImageCleaner extends Mock implements ImageCleaner {}

void main() {
  late MockReadingLocalDataSource mockDataSource;
  late MockCameraService mockCamera;
  late MockTextRecognitionService mockRecognition;
  late MockImageCleaner mockImageCleaner;

  late ReadingRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(
      ReadingModel(
        id: 'fallback',
        text: 'fallback',
        language: ReadingLanguage.arabic,
        capturedAt: DateTime(2024),
      ),
    );
  });

  setUp(() {
    mockDataSource = MockReadingLocalDataSource();
    mockCamera = MockCameraService();
    mockRecognition = MockTextRecognitionService();
    mockImageCleaner = MockImageCleaner();


    repository = ReadingRepositoryImpl(
      localDataSource: mockDataSource,
      cameraService: mockCamera,
      recognitionService: mockRecognition,
      imageCleaner: mockImageCleaner,
    );
  });

  ReadingModel fakeModel() {
    return ReadingModel(
      id: 'test-1',
      text: 'نص تجريبي',
      language: ReadingLanguage.arabic,
      capturedAt: DateTime(2024, 1, 1),
    );
  }

  group('ReadingRepositoryImpl getReading', () {
    test('returns reading when datasource finds it', () async {
      when(() => mockDataSource.isBoxOpen).thenReturn(true);
      when(
        () => mockDataSource.getReading('test-1'),
      ).thenAnswer((_) async => fakeModel());

      final result = await repository.getReading('test-1');

      expect(result.isRight(), true);
    });

    test('returns CacheFailure when reading is not found', () async {
      when(() => mockDataSource.isBoxOpen).thenReturn(true);
      when(
        () => mockDataSource.getReading('ghost'),
      ).thenAnswer((_) async => null);

      final result = await repository.getReading('ghost');

      expect(result.isLeft(), true);

      final failure = result.fold((f) => f, (_) => null);
      expect(failure, isA<CacheFailure>());
    });

    test('opens box first if closed (ensureBoxOpen)', () async {
      when(() => mockDataSource.isBoxOpen).thenReturn(false);
      when(() => mockDataSource.openBox()).thenAnswer((_) async {});
      when(
        () => mockDataSource.getReading('test-1'),
      ).thenAnswer((_) async => fakeModel());

      await repository.getReading('test-1');

      verify(() => mockDataSource.openBox()).called(1);
    });
  });

  group('ReadingRepositoryImpl getReadings', () {
    test('returns readings as entities', () async {
      when(() => mockDataSource.isBoxOpen).thenReturn(true);
      when(
        () => mockDataSource.getReadings(limit: 100),
      ).thenAnswer((_) async => [fakeModel()]);

      final result = await repository.getReadings(limit: 100);

      expect(result.isRight(), true);

      result.fold((_) => fail('should have succeeded'), (readings) {
        expect(readings.length, 1);
        expect(readings.first, isA<Reading>());
      });
    });

    test('uses the stored-readings default limit', () async {
      when(() => mockDataSource.isBoxOpen).thenReturn(true);
      when(
        () => mockDataSource.getReadings(limit: maxStoredReadings),
      ).thenAnswer((_) async => <ReadingModel>[]);

      await repository.getReadings();

      verify(
        () => mockDataSource.getReadings(limit: maxStoredReadings),
      ).called(1);
    });
  });

  group('ReadingRepositoryImpl deleteReading', () {
    test('deletes the requested reading by id', () async {
      when(() => mockDataSource.isBoxOpen).thenReturn(true);
      when(
        () => mockDataSource.deleteReading('test-1'),
      ).thenAnswer((_) async {});

      await repository.deleteReading('test-1');

      verify(() => mockDataSource.deleteReading('test-1')).called(1);
    });
  });

  group('ReadingRepositoryImpl camera lifecycle', () {
    test('startCamera initializes the camera and reports torch availability',
        () async {
      when(() => mockCamera.initialize()).thenAnswer((_) async {});
      when(() => mockCamera.isTorchAvailable).thenReturn(true);

      final result = await repository.startCamera();

      expect(result, const Right(true));
      verify(() => mockCamera.initialize()).called(1);
    });

    test('releaseCamera disposes the camera', () async {
      when(() => mockCamera.dispose()).thenAnswer((_) async {});

      final result = await repository.releaseCamera();

      expect(result.isRight(), true);
      verify(() => mockCamera.dispose()).called(1);
    });

    test('toggleTorch returns the new torch state', () async {
      when(() => mockCamera.toggleTorch()).thenAnswer((_) async {});
      when(() => mockCamera.isTorchOn).thenReturn(true);

      final result = await repository.toggleTorch();

      expect(result, const Right(true));
      verify(() => mockCamera.toggleTorch()).called(1);
    });
  });

  group('ReadingRepositoryImpl captureAndRecognize', () {
    test('builds a full reading from camera and OCR', () async {
      final fakeImage = camera.XFile('/tmp/fake_capture.jpg');

      when(() => mockCamera.isInitialized).thenReturn(true);
      when(() => mockCamera.capture()).thenAnswer((_) async => fakeImage);
      when(
        () => mockRecognition.recognizeText(fakeImage),
      ).thenAnswer((_) async => 'نص من الكاميرا');
      when(
        () => mockImageCleaner.delete(fakeImage.path),
      ).thenAnswer((_) async {});

      final result = await repository.captureAndRecognize();

      expect(result.isRight(), true);

      result.fold((_) => fail('should have succeeded'), (reading) {
        expect(reading.text, 'نص من الكاميرا');
        expect(reading.language, ReadingLanguage.arabic);
      });
    });

    test('deletes the captured image even when OCR fails (privacy promise)',
        () async {
      final fakeImage = camera.XFile('/tmp/fake_capture.jpg');

      when(() => mockCamera.isInitialized).thenReturn(true);
      when(() => mockCamera.capture()).thenAnswer((_) async => fakeImage);
      when(() => mockRecognition.recognizeText(fakeImage)).thenThrow(
        Exception('OCR exploded'),
      );
      when(
        () => mockImageCleaner.delete(fakeImage.path),
      ).thenAnswer((_) async {});

      final result = await repository.captureAndRecognize();

      expect(result.isLeft(), true);

      verify(() => mockImageCleaner.delete(fakeImage.path)).called(1);
    });

    test('re-initializes the camera if it was released', () async {
      final fakeImage = camera.XFile('/tmp/fake_capture.jpg');

      when(() => mockCamera.isInitialized).thenReturn(false);
      when(() => mockCamera.initialize()).thenAnswer((_) async {});
      when(() => mockCamera.capture()).thenAnswer((_) async => fakeImage);
      when(
        () => mockRecognition.recognizeText(fakeImage),
      ).thenAnswer((_) async => 'نص');
      when(() => mockImageCleaner.delete(any())).thenAnswer((_) async {});

      await repository.captureAndRecognize();

      verify(() => mockCamera.initialize()).called(1);
    });
  });

  group('ReadingRepositoryImpl error handling', () {
    test(
      'datasource throws — repository catches and returns Failure',
      () async {
        when(() => mockDataSource.isBoxOpen).thenReturn(true);
        when(
          () => mockDataSource.getReading('test-1'),
        ).thenThrow(StateError('بوكس مقفول'));

        final result = await repository.getReading('test-1');

        expect(result.isLeft(), true);
      },
    );
  });
}
