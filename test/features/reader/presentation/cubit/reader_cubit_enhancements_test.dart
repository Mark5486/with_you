import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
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

  final baseReading = Reading(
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

    when(() => mockTts.stateStream).thenAnswer((_) => ttsStates.stream);
    when(() => mockTts.wordStream).thenAnswer((_) => const Stream<int>.empty());
    when(() => mockTts.speak(any())).thenAnswer((_) async {});
    when(() => mockTts.stop()).thenAnswer((_) async {});
    when(
      () => mockStopCamera.call(),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => mockGetReading.call(readingId: any(named: 'readingId')),
    ).thenAnswer((_) async => Right(baseReading));
  });

  tearDown(() => ttsStates.close());

  ReaderCubit buildCubit() => ReaderCubit(
    mockStartCamera,
    mockStopCamera,
    mockToggleTorch,
    mockCapture,
    mockGetReading,
    mockSave,
    pickAndRecognizeUseCase: MockPickAndRecognizeUseCase(),
    readingId: 'reading-1',
    ttsService: mockTts,
  );

  Future<ReaderSuccess> loadedSuccess(ReaderCubit cubit) async {
    await Future<void>.delayed(Duration.zero);

    final state = cubit.state;
    expect(state, isA<ReaderSuccess>());
    return state as ReaderSuccess;
  }

  group('text correction', () {
    test('updateReadingText replaces the text and reads it again', () async {
      final cubit = buildCubit();
      await loadedSuccess(cubit);

      clearInteractions(mockTts);

      await cubit.updateReadingText('نص مصحح بإيدي');

      final state = cubit.state as ReaderSuccess;
      expect(state.reading.text, 'نص مصحح بإيدي');
      expect(state.reading.id, baseReading.id);
      verify(() => mockTts.stop()).called(1);
      verify(() => mockTts.speak('نص مصحح بإيدي')).called(1);
    });

    test('empty correction is ignored', () async {
      final cubit = buildCubit();
      await loadedSuccess(cubit);

      await cubit.updateReadingText('   ');

      expect((cubit.state as ReaderSuccess).reading.text, baseReading.text);
    });
  });
}
