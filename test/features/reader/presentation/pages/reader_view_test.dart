import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/core/services/text_to_speech_service.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/usecases/capture_and_recognize_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/get_reading_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/save_reading_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/start_camera_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/stop_camera_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/toggle_torch_usecase.dart';
import 'package:with_you/features/reader/presentation/cubit/reader_cubit.dart';
import 'package:with_you/features/reader/presentation/screen/view/reader_view.dart';

class MockStartCameraUseCase extends Mock implements StartCameraUseCase {}

class MockStopCameraUseCase extends Mock implements StopCameraUseCase {}

class MockToggleTorchUseCase extends Mock implements ToggleTorchUseCase {}

class MockCaptureAndRecognizeUseCase extends Mock
    implements CaptureAndRecognizeUseCase {}

class MockGetReadingUseCase extends Mock implements GetReadingUseCase {}

class MockSaveReadingUseCase extends Mock implements SaveReadingUseCase {}

class MockTextToSpeechService extends Mock implements TextToSpeechService {}

void main() {
  late MockStartCameraUseCase mockStartCamera;
  late MockStopCameraUseCase mockStopCamera;
  late MockToggleTorchUseCase mockToggleTorch;
  late MockCaptureAndRecognizeUseCase mockCapture;
  late MockGetReadingUseCase mockGetReading;
  late MockSaveReadingUseCase mockSaveReading;
  late MockTextToSpeechService mockTtsService;

  late StreamController<TtsState> stateController;
  late StreamController<int> wordController;

  setUpAll(() {
    registerFallbackValue(
      Reading(
        id: 'fallback',
        text: 'fallback',
        language: ReadingLanguage.arabic,
        capturedAt: DateTime(2024),
      ),
    );
  });

  setUp(() {
    mockStartCamera = MockStartCameraUseCase();
    mockStopCamera = MockStopCameraUseCase();
    mockToggleTorch = MockToggleTorchUseCase();
    mockCapture = MockCaptureAndRecognizeUseCase();
    mockGetReading = MockGetReadingUseCase();
    mockSaveReading = MockSaveReadingUseCase();
    mockTtsService = MockTextToSpeechService();

    stateController = StreamController<TtsState>.broadcast();
    wordController = StreamController<int>.broadcast();

    when(
      () => mockTtsService.stateStream,
    ).thenAnswer((_) => stateController.stream);
    when(
      () => mockTtsService.wordStream,
    ).thenAnswer((_) => wordController.stream);

    when(() => mockTtsService.speak(any())).thenAnswer((_) async {});
    when(() => mockTtsService.stop()).thenAnswer((_) async {});
    when(() => mockStopCamera.call()).thenAnswer(
      (_) async => const Right(null),
    );
  });

  tearDown(() async {
    await stateController.close();
    await wordController.close();
  });

  Future<void> pumpReaderView(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<ReaderCubit>(
          create:
              (_) => ReaderCubit(
                mockStartCamera,
                mockStopCamera,
                mockToggleTorch,
                mockCapture,
                mockGetReading,
                mockSaveReading,
                readingId: 'test-1',
                ttsService: mockTtsService,
              ),
          child: const ReaderView(),
        ),
      ),
    );
  }

  testWidgets('يعرض مؤشر التحميل وقت قراءة النص', (tester) async {

    final completer = Completer<Either<Failure, Reading>>();

    when(
      () => mockGetReading.call(readingId: 'test-1'),
    ).thenAnswer((_) => completer.future);

    await pumpReaderView(tester);
    await tester.pump();


    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('يعرض النص المقروء وشريط التحكم بعد القراءة', (tester) async {
    when(() => mockGetReading.call(readingId: 'test-1')).thenAnswer(
      (_) async => Right(
        Reading(
          id: 'test-1',
          text: 'نص تجريبي للقراءة بصوت عالٍ',
          capturedAt: DateTime(2024, 1, 1),
          language: ReadingLanguage.arabic,
        ),
      ),
    );

    await pumpReaderView(tester);
    await tester.pumpAndSettle();

    expect(find.text('نص تجريبي للقراءة بصوت عالٍ '), findsOneWidget);

    expect(find.byTooltip('قراءة جديدة'), findsOneWidget);
    expect(find.byTooltip('حفظ في السجل'), findsOneWidget);
  });

  testWidgets('يعرض الشاشة على مقاس عريض من غير overflow', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    when(() => mockGetReading.call(readingId: 'test-1')).thenAnswer(
      (_) async => Right(
        Reading(
          id: 'test-1',
          text: 'نص تجريبي طويل نسبيًا عشان نتأكد إن التخطيط بيتحمل على الشاشات العريضة',
          capturedAt: DateTime(2024, 1, 1),
          language: ReadingLanguage.arabic,
        ),
      ),
    );

    await pumpReaderView(tester);
    await tester.pumpAndSettle();

    expect(find.byTooltip('إيقاف'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('يعرض الشاشة على مقاس موبايل صغير من غير overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    when(() => mockGetReading.call(readingId: 'test-1')).thenAnswer(
      (_) async => Right(
        Reading(
          id: 'test-1',
          text: 'نص تجريبي طويل نسبيًا عشان نتأكد إن التخطيط بيتحمل على الموبايلات الصغيرة',
          capturedAt: DateTime(2024, 1, 1),
          language: ReadingLanguage.arabic,
        ),
      ),
    );

    await pumpReaderView(tester);
    await tester.pumpAndSettle();

    expect(find.byTooltip('إيقاف'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
