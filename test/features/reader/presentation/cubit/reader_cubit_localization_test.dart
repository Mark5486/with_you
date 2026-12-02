import 'dart:async';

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
import 'package:with_you/l10n/app_locales.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

class MockStartCameraUseCase extends Mock implements StartCameraUseCase {}

class MockStopCameraUseCase extends Mock implements StopCameraUseCase {}

class MockToggleTorchUseCase extends Mock implements ToggleTorchUseCase {}

class MockCaptureAndRecognizeUseCase extends Mock
    implements CaptureAndRecognizeUseCase {}

class MockGetReadingUseCase extends Mock implements GetReadingUseCase {}

class MockSaveReadingUseCase extends Mock implements SaveReadingUseCase {}

class MockTextToSpeechService extends Mock implements TextToSpeechService {}

class MockPickAndRecognizeUseCase extends Mock
    implements PickAndRecognizeUseCase {}

void main() {
  late MockStartCameraUseCase mockStartCamera;
  late MockStopCameraUseCase mockStopCamera;
  late MockToggleTorchUseCase mockToggleTorch;
  late MockCaptureAndRecognizeUseCase mockCapture;
  late MockGetReadingUseCase mockGetReading;
  late MockSaveReadingUseCase mockSave;
  late MockTextToSpeechService mockTts;

  late StreamController<TtsState> ttsStates;
  late StreamController<int> ttsWords;

  final reading = Reading(
    id: 'reading-1',
    text: 'نص القراءة الأساسي',
    capturedAt: DateTime(2026),
    language: ReadingLanguage.arabic,
  );

  setUp(() {
    mockStartCamera = MockStartCameraUseCase();
    mockStopCamera = MockStopCameraUseCase();
    mockToggleTorch = MockToggleTorchUseCase();
    mockCapture = MockCaptureAndRecognizeUseCase();
    mockGetReading = MockGetReadingUseCase();
    mockSave = MockSaveReadingUseCase();
    mockTts = MockTextToSpeechService();

    ttsStates = StreamController<TtsState>.broadcast();
    ttsWords = StreamController<int>.broadcast();

    when(() => mockTts.stateStream).thenAnswer((_) => ttsStates.stream);
    when(() => mockTts.wordStream).thenAnswer((_) => ttsWords.stream);
    when(() => mockTts.speak(any())).thenAnswer((_) async {});
    when(() => mockTts.stop()).thenAnswer((_) async {});
    when(
      () => mockStopCamera.call(),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => mockGetReading.call(readingId: any(named: 'readingId')),
    ).thenAnswer((_) async => Right(reading));
  });

  tearDown(() async {
    await ttsStates.close();
    await ttsWords.close();
  });

  ReaderCubit buildCubit({AppLocalizations? strings}) => ReaderCubit(
    mockStartCamera,
    mockStopCamera,
    mockToggleTorch,
    mockCapture,
    mockGetReading,
    mockSave,
    pickAndRecognizeUseCase: MockPickAndRecognizeUseCase(),
    readingId: 'reading-1',
    ttsService: mockTts,
    strings: strings,
  );

  Future<ReaderSuccess> loaded(ReaderCubit cubit) async {
    await Future<void>.delayed(Duration.zero);

    return cubit.state as ReaderSuccess;
  }

  test(
    'an unexpected voice error still tells the user in their language',
    () async {
      when(() => mockTts.speak(any())).thenThrow(Exception('boom'));

      final cubit = buildCubit(strings: localizationsForCode('en'));

      await loaded(cubit);
      await cubit.speak();

      expect(
        (cubit.state as ReaderSuccess).speakError,
        localizationsForCode('en').speechFailed,
      );

      await cubit.close();
    },
  );

  test(
    'editing the text keeps the idle state that arrived while stopping',
    () async {
      final cubit = buildCubit();

      await loaded(cubit);

      ttsStates.add(TtsState.speaking);
      await Future<void>.delayed(Duration.zero);

      expect(
        (cubit.state as ReaderSuccess).ttsState,
        TtsPlaybackState.speaking,
      );

      when(() => mockTts.stop()).thenAnswer((_) async {
        ttsStates.add(TtsState.idle);
        await Future<void>.delayed(Duration.zero);
      });

      await cubit.updateReadingText('نص مصحح بإيدي');

      final state = cubit.state as ReaderSuccess;

      expect(state.ttsState, TtsPlaybackState.idle);
      expect(state.reading.text, 'نص مصحح بإيدي');

      await cubit.close();
    },
  );

  test('editing the text clears the highlight from the old text', () async {
    final cubit = buildCubit();

    await loaded(cubit);

    ttsWords.add(2);
    await Future<void>.delayed(Duration.zero);

    expect((cubit.state as ReaderSuccess).highlightedWordIndex, 2);

    await cubit.updateReadingText('نص تاني');

    expect((cubit.state as ReaderSuccess).highlightedWordIndex, -1);

    await cubit.close();
  });

  test('a camera failure reaches the user in the interface language', () async {
    when(
      () => mockStartCamera.call(),
    ).thenAnswer((_) async => const Left(Failure(FailureKind.camera)));

    final cubit = ReaderCubit(
      mockStartCamera,
      mockStopCamera,
      mockToggleTorch,
      mockCapture,
      mockGetReading,
      mockSave,
      pickAndRecognizeUseCase: MockPickAndRecognizeUseCase(),
      readingId: '',
      ttsService: mockTts,
      strings: localizationsForCode('en'),
    );

    await Future<void>.delayed(Duration.zero);

    final state = cubit.state as ReaderError;

    expect(state.message, localizationsForCode('en').cameraFailed);

    await cubit.close();
  });

  test('a denied permission is flagged and localized', () async {
    when(() => mockStartCamera.call()).thenAnswer(
      (_) async => const Left(Failure(FailureKind.cameraPermission)),
    );

    final cubit = ReaderCubit(
      mockStartCamera,
      mockStopCamera,
      mockToggleTorch,
      mockCapture,
      mockGetReading,
      mockSave,
      pickAndRecognizeUseCase: MockPickAndRecognizeUseCase(),
      readingId: '',
      ttsService: mockTts,
      strings: localizationsForCode('en'),
    );

    await Future<void>.delayed(Duration.zero);

    final state = cubit.state as ReaderError;

    expect(state.message, localizationsForCode('en').cameraPermissionDenied);
    expect(state.isPermissionDenied, true);

    await cubit.close();
  });
}
