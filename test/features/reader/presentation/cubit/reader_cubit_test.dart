import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:with_you/core/errors/failure_kind.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/core/services/text_to_speech_service.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/usecases/capture_and_recognize_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/get_reading_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/pick_and_recognize_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/save_reading_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/start_camera_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/stop_camera_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/toggle_torch_usecase.dart';
import 'package:with_you/features/reader/presentation/cubit/reader_cubit.dart';
import 'package:with_you/features/reader/presentation/cubit/reader_state.dart';

class MockStartCameraUseCase extends Mock implements StartCameraUseCase {}

class MockStopCameraUseCase extends Mock implements StopCameraUseCase {}

class MockToggleTorchUseCase extends Mock implements ToggleTorchUseCase {}

class MockCaptureAndRecognizeUseCase extends Mock
    implements CaptureAndRecognizeUseCase {}

class MockGetReadingUseCase extends Mock implements GetReadingUseCase {}

class MockSaveReadingUseCase extends Mock implements SaveReadingUseCase {}

class MockTextToSpeechService extends Mock implements TextToSpeechService {}

class FakeReading extends Fake implements Reading {}

class MockPickAndRecognizeUseCase extends Mock
    implements PickAndRecognizeUseCase {}

void main() {
  late MockStartCameraUseCase mockStartCameraUseCase;
  late MockStopCameraUseCase mockStopCameraUseCase;
  late MockToggleTorchUseCase mockToggleTorchUseCase;
  late MockCaptureAndRecognizeUseCase mockCaptureAndRecognizeUseCase;
  late MockGetReadingUseCase mockGetReadingUseCase;
  late MockSaveReadingUseCase mockSaveReadingUseCase;
  late MockTextToSpeechService mockTtsService;

  final testReading = Reading(
    id: 'reading-1',
    text: 'Hello recognized text',
    capturedAt: DateTime.now(),
    language: ReadingLanguage.arabic,
  );

  final savedReading = Reading(
    id: 'saved-reading-1',
    text: 'Hello recognized text',
    capturedAt: DateTime.now(),
    language: ReadingLanguage.arabic,
  );

  setUpAll(() {
    registerFallbackValue(FakeReading());
  });

  setUp(() {
    mockStartCameraUseCase = MockStartCameraUseCase();
    mockStopCameraUseCase = MockStopCameraUseCase();
    mockToggleTorchUseCase = MockToggleTorchUseCase();
    mockCaptureAndRecognizeUseCase = MockCaptureAndRecognizeUseCase();
    mockGetReadingUseCase = MockGetReadingUseCase();
    mockSaveReadingUseCase = MockSaveReadingUseCase();
    mockTtsService = MockTextToSpeechService();

    when(
      () => mockTtsService.stateStream,
    ).thenAnswer((_) => Stream<TtsState>.empty());
    when(
      () => mockTtsService.wordStream,
    ).thenAnswer((_) => Stream<int>.empty());
    when(() => mockTtsService.speak(any())).thenAnswer((_) async {});
    when(() => mockTtsService.stop()).thenAnswer((_) async {});
    when(
      () => mockStopCameraUseCase.call(),
    ).thenAnswer((_) async => const Right(null));
  });

  ReaderCubit buildCubit({String readingId = 'reading-1'}) => ReaderCubit(
    mockStartCameraUseCase,
    mockStopCameraUseCase,
    mockToggleTorchUseCase,
    mockCaptureAndRecognizeUseCase,
    mockGetReadingUseCase,
    mockSaveReadingUseCase,
    pickAndRecognizeUseCase: MockPickAndRecognizeUseCase(),
    readingId: readingId,
    ttsService: mockTtsService,
  );

  group('ReaderCubit', () {
    test('loads a saved reading and starts speaking it', () async {
      when(
        () => mockGetReadingUseCase.call(readingId: any(named: 'readingId')),
      ).thenAnswer((_) async => Right(testReading));

      final cubit = buildCubit();

      await Future<void>.delayed(Duration.zero);

      expect(
        cubit.state,
        isA<ReaderSuccess>().having(
          (state) => state.reading,
          'reading',
          testReading,
        ),
      );
      verify(() => mockTtsService.speak('Hello recognized text')).called(1);

      await cubit.close();
    });

    test('emits an error state when loading a saved reading fails', () async {
      when(
        () => mockGetReadingUseCase.call(readingId: any(named: 'readingId')),
      ).thenAnswer((_) async => const Left(Failure(FailureKind.unknown)));

      final cubit = buildCubit();

      await Future<void>.delayed(Duration.zero);

      expect(cubit.state, isA<ReaderError>());
      verifyNever(() => mockTtsService.speak(any()));

      await cubit.close();
    });

    test(
      'fresh capture flow starts with the camera preview, not a shot',
      () async {
        when(
          () => mockStartCameraUseCase.call(),
        ).thenAnswer((_) async => const Right(false));

        final cubit = buildCubit(readingId: '');

        await Future<void>.delayed(Duration.zero);

        expect(
          cubit.state,
          isA<ReaderCamera>()
              .having((state) => state.isInitializing, 'isInitializing', false)
              .having(
                (state) => state.isTorchAvailable,
                'isTorchAvailable',
                false,
              ),
        );
        verifyNever(() => mockCaptureAndRecognizeUseCase.call());

        await cubit.close();
      },
    );

    test('camera start failure shows the error state', () async {
      when(
        () => mockStartCameraUseCase.call(),
      ).thenAnswer((_) async => const Left(Failure(FailureKind.unknown)));

      final cubit = buildCubit(readingId: '');

      await Future<void>.delayed(Duration.zero);

      expect(cubit.state, isA<ReaderError>());

      await cubit.close();
    });

    test('capture from the preview recognizes text and speaks it', () async {
      when(
        () => mockStartCameraUseCase.call(),
      ).thenAnswer((_) async => const Right(false));
      when(
        () => mockCaptureAndRecognizeUseCase.call(),
      ).thenAnswer((_) async => Right(testReading));

      final cubit = buildCubit(readingId: '');

      await Future<void>.delayed(Duration.zero);

      await cubit.captureReading();

      expect(
        cubit.state,
        isA<ReaderSuccess>().having(
          (state) => state.reading,
          'reading',
          testReading,
        ),
      );
      verify(() => mockTtsService.speak('Hello recognized text')).called(1);

      await cubit.close();
    });

    test('toggleTorch updates the camera state torch flag', () async {
      when(
        () => mockStartCameraUseCase.call(),
      ).thenAnswer((_) async => const Right(true));
      when(
        () => mockToggleTorchUseCase.call(),
      ).thenAnswer((_) async => const Right(true));

      final cubit = buildCubit(readingId: '');

      await Future<void>.delayed(Duration.zero);

      await cubit.toggleTorch();

      expect(
        cubit.state,
        isA<ReaderCamera>().having(
          (state) => state.isTorchOn,
          'isTorchOn',
          true,
        ),
      );

      await cubit.close();
    });

    test(
      'startNewReading stops speech and returns to the camera preview',
      () async {
        when(
          () => mockGetReadingUseCase.call(readingId: any(named: 'readingId')),
        ).thenAnswer((_) async => Right(testReading));
        when(
          () => mockStartCameraUseCase.call(),
        ).thenAnswer((_) async => const Right(false));

        final cubit = buildCubit();

        await Future<void>.delayed(Duration.zero);
        expect(cubit.state, isA<ReaderSuccess>());

        await cubit.startNewReading();

        verify(() => mockTtsService.stop()).called(1);
        expect(cubit.state, isA<ReaderCamera>());

        await cubit.close();
      },
    );

    test('closing the cubit releases the camera', () async {
      when(
        () => mockGetReadingUseCase.call(readingId: any(named: 'readingId')),
      ).thenAnswer((_) async => Right(testReading));

      final cubit = buildCubit();

      await Future<void>.delayed(Duration.zero);

      await cubit.close();

      verify(
        () => mockStopCameraUseCase.call(),
      ).called(greaterThanOrEqualTo(1));
    });

    test('saves the reading to history and updates the state', () async {
      when(
        () => mockGetReadingUseCase.call(readingId: any(named: 'readingId')),
      ).thenAnswer((_) async => Right(testReading));

      final cubit = buildCubit();

      await Future<void>.delayed(Duration.zero);

      when(
        () => mockSaveReadingUseCase.call(reading: any(named: 'reading')),
      ).thenAnswer((_) async => Right(savedReading));

      await cubit.saveToHistory();

      final state = cubit.state as ReaderSuccess;
      expect(state.isSaving, isFalse);
      expect(state.reading, savedReading);
      verify(() => mockSaveReadingUseCase.call(reading: testReading)).called(1);

      await cubit.close();
    });

    test(
      'does not attempt to save when there is no recognized reading',
      () async {
        when(
          () => mockStartCameraUseCase.call(),
        ).thenAnswer((_) async => const Right(false));

        final cubit = buildCubit(readingId: '');

        await Future<void>.delayed(Duration.zero);

        await cubit.saveToHistory();

        verifyNever(
          () => mockSaveReadingUseCase.call(reading: any(named: 'reading')),
        );

        await cubit.close();
      },
    );

    test(
      'a speech error surfaces as speakError without killing the reading',
      () async {
        when(
          () => mockGetReadingUseCase.call(readingId: any(named: 'readingId')),
        ).thenAnswer((_) async => Right(testReading));

        final cubit = buildCubit();

        await Future<void>.delayed(Duration.zero);

        when(
          () => mockTtsService.speak(any()),
        ).thenThrow(Exception('TTS exploded'));

        await cubit.speak();

        expect(cubit.state, isA<ReaderSuccess>());

        await cubit.close();
      },
    );
  });
}
