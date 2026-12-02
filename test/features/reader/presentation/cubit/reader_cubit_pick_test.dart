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

class MockStartCamera extends Mock implements StartCameraUseCase {}

class MockStopCamera extends Mock implements StopCameraUseCase {}

class MockToggleTorch extends Mock implements ToggleTorchUseCase {}

class MockCapture extends Mock implements CaptureAndRecognizeUseCase {}

class MockPick extends Mock implements PickAndRecognizeUseCase {}

class MockGetReading extends Mock implements GetReadingUseCase {}

class MockSave extends Mock implements SaveReadingUseCase {}

class MockTts extends Mock implements TextToSpeechService {}

void main() {
  late MockStartCamera startCamera;
  late MockStopCamera stopCamera;
  late MockPick pick;
  late MockTts tts;

  final reading = Reading(
    id: 'picked-1',
    text: 'Picked text',
    capturedAt: DateTime(2026, 12, 2),
    language: ReadingLanguage.english,
  );

  setUp(() {
    startCamera = MockStartCamera();
    stopCamera = MockStopCamera();
    pick = MockPick();
    tts = MockTts();

    when(() => startCamera.call()).thenAnswer((_) async => const Right(false));
    when(() => stopCamera.call()).thenAnswer((_) async => const Right(null));
    when(() => tts.stateStream).thenAnswer((_) => const Stream.empty());
    when(() => tts.wordStream).thenAnswer((_) => const Stream.empty());
    when(() => tts.speak(any())).thenAnswer((_) async {});
    when(() => tts.stop()).thenAnswer((_) async {});
  });

  Future<ReaderCubit> readyCubit() async {
    final cubit = ReaderCubit(
      startCamera,
      stopCamera,
      MockToggleTorch(),
      MockCapture(),
      MockGetReading(),
      MockSave(),
      pickAndRecognizeUseCase: pick,
      readingId: '',
      ttsService: tts,
    );

    await Future<void>.delayed(Duration.zero);

    return cubit;
  }

  test('pickReading turns a picked image into a spoken reading', () async {
    when(() => pick.call()).thenAnswer((_) async => Right(reading));

    final cubit = await readyCubit();

    await cubit.pickReading();

    expect(
      cubit.state,
      isA<ReaderSuccess>().having((s) => s.reading, 'reading', reading),
    );
    verify(() => stopCamera.call()).called(1);
    verify(() => tts.speak('Picked text')).called(1);

    await cubit.close();
  });

  test('cancelling the picker returns to the camera untouched', () async {
    when(() => pick.call()).thenAnswer((_) async => const Right(null));

    final cubit = await readyCubit();
    final before = cubit.state;

    await cubit.pickReading();

    expect(cubit.state, before);
    verifyNever(() => tts.speak(any()));

    await cubit.close();
  });

  test('a recognition failure becomes an error state', () async {
    when(
      () => pick.call(),
    ).thenAnswer((_) async => const Left(Failure(FailureKind.noTextFound)));

    final cubit = await readyCubit();

    await cubit.pickReading();

    expect(cubit.state, isA<ReaderError>());

    await cubit.close();
  });

  test('pickReading is ignored while the camera is still starting', () async {
    final cubit = ReaderCubit(
      startCamera,
      stopCamera,
      MockToggleTorch(),
      MockCapture(),
      MockGetReading(),
      MockSave(),
      pickAndRecognizeUseCase: pick,
      readingId: '',
      ttsService: tts,
    );

    await cubit.pickReading();

    verifyNever(() => pick.call());

    await cubit.close();
  });
}
