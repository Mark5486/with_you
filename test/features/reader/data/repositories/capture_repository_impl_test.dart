import 'package:camera/camera.dart' as camera;
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:with_you/core/errors/exceptions.dart';
import 'package:with_you/core/errors/failure_kind.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/core/services/camera_service.dart';
import 'package:with_you/core/services/image_cleaner.dart';
import 'package:with_you/core/services/image_picker_service.dart';
import 'package:with_you/core/services/text_recognition_service.dart';
import 'package:with_you/features/reader/data/repositories/capture_repository_impl.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';

class MockCameraService extends Mock implements CameraService {}

class MockTextRecognitionService extends Mock
    implements TextRecognitionService {}

class MockImageCleaner extends Mock implements ImageCleaner {}

class MockImagePickerService extends Mock implements ImagePickerService {}

void main() {
  late MockCameraService mockCamera;
  late MockTextRecognitionService mockRecognition;
  late MockImageCleaner mockImageCleaner;
  late MockImagePickerService mockPicker;

  late CaptureRepositoryImpl repository;

  setUp(() {
    mockCamera = MockCameraService();
    mockRecognition = MockTextRecognitionService();
    mockImageCleaner = MockImageCleaner();
    mockPicker = MockImagePickerService();

    repository = CaptureRepositoryImpl(
      cameraService: mockCamera,
      recognitionService: mockRecognition,
      imageCleaner: mockImageCleaner,
      imagePicker: mockPicker,
    );
  });

  group('CaptureRepositoryImpl camera lifecycle', () {
    test(
      'startCamera initializes the camera and reports torch availability',
      () async {
        when(() => mockCamera.initialize()).thenAnswer((_) async {});
        when(() => mockCamera.isTorchAvailable).thenReturn(true);

        final result = await repository.startCamera();

        expect(result, const Right<Failure, bool>(true));
        verify(() => mockCamera.initialize()).called(1);
      },
    );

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

      expect(result, const Right<Failure, bool>(true));
      verify(() => mockCamera.toggleTorch()).called(1);
    });

    test('a denied permission keeps its own failure kind', () async {
      when(
        () => mockCamera.initialize(),
      ).thenThrow(const PermissionException());

      final result = await repository.startCamera();

      expect(
        result,
        const Left<Failure, bool>(Failure(FailureKind.cameraPermission)),
      );
    });
  });

  group('CaptureRepositoryImpl captureAndRecognize', () {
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

    test(
      'deletes the captured image even when OCR fails (privacy promise)',
      () async {
        final fakeImage = camera.XFile('/tmp/fake_capture.jpg');

        when(() => mockCamera.isInitialized).thenReturn(true);
        when(() => mockCamera.capture()).thenAnswer((_) async => fakeImage);
        when(
          () => mockRecognition.recognizeText(fakeImage),
        ).thenThrow(const RecognitionException());
        when(
          () => mockImageCleaner.delete(fakeImage.path),
        ).thenAnswer((_) async {});

        final result = await repository.captureAndRecognize();

        expect(
          result,
          const Left<Failure, Reading>(Failure(FailureKind.recognition)),
        );
        verify(() => mockImageCleaner.delete(fakeImage.path)).called(1);
      },
    );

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

    test('an unexpected OCR error becomes an unknown failure', () async {
      final fakeImage = camera.XFile('/tmp/fake_capture.jpg');

      when(() => mockCamera.isInitialized).thenReturn(true);
      when(() => mockCamera.capture()).thenAnswer((_) async => fakeImage);
      when(
        () => mockRecognition.recognizeText(fakeImage),
      ).thenThrow(StateError('ocr exploded'));
      when(() => mockImageCleaner.delete(any())).thenAnswer((_) async {});

      final result = await repository.captureAndRecognize();

      expect(
        result,
        const Left<Failure, Reading>(Failure(FailureKind.unknown)),
      );
    });
  });

  group('CaptureRepositoryImpl pickAndRecognize', () {
    test('reads a picked image without mirroring and deletes it', () async {
      final picked = camera.XFile('/tmp/picked.jpg');

      when(() => mockPicker.pickImage()).thenAnswer((_) async => picked);
      when(
        () => mockRecognition.recognizeText(picked, mirrored: false),
      ).thenAnswer((_) async => 'نص من صورة');
      when(() => mockImageCleaner.delete(picked.path)).thenAnswer((_) async {});

      final result = await repository.pickAndRecognize();

      result.fold((_) => fail('should have succeeded'), (reading) {
        expect(reading?.text, 'نص من صورة');
        expect(reading?.language, ReadingLanguage.arabic);
      });
      verify(
        () => mockRecognition.recognizeText(picked, mirrored: false),
      ).called(1);
      verify(() => mockImageCleaner.delete(picked.path)).called(1);
    });

    test('a cancelled picker yields null and runs no OCR', () async {
      when(() => mockPicker.pickImage()).thenAnswer((_) async => null);

      final result = await repository.pickAndRecognize();

      expect(result, const Right<Failure, dynamic>(null));
      verifyNever(
        () => mockRecognition.recognizeText(
          camera.XFile('/tmp/picked.jpg'),
          mirrored: false,
        ),
      );
    });

    test('deletes the picked image even when OCR fails', () async {
      final picked = camera.XFile('/tmp/picked.jpg');

      when(() => mockPicker.pickImage()).thenAnswer((_) async => picked);
      when(
        () => mockRecognition.recognizeText(picked, mirrored: false),
      ).thenThrow(const RecognitionException());
      when(() => mockImageCleaner.delete(picked.path)).thenAnswer((_) async {});

      final result = await repository.pickAndRecognize();

      expect(result.isLeft(), true);
      verify(() => mockImageCleaner.delete(picked.path)).called(1);
    });
  });
}
