import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:with_you/core/constants/app_colors.dart';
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
import 'package:with_you/features/reader/presentation/widgets/reading_text_card.dart';
import 'package:with_you/features/settings/domain/entities/display_settings.dart';
import 'package:with_you/features/settings/domain/entities/speech_settings.dart';
import 'package:with_you/features/settings/domain/usecases/get_display_settings_usecase.dart';
import 'package:with_you/features/settings/domain/usecases/get_speech_settings_usecase.dart';
import 'package:with_you/features/settings/domain/usecases/update_display_settings_usecase.dart';
import 'package:with_you/features/settings/domain/usecases/update_speech_settings_usecase.dart';
import 'package:with_you/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

class MockStartCameraUseCase extends Mock implements StartCameraUseCase {}

class MockStopCameraUseCase extends Mock implements StopCameraUseCase {}

class MockToggleTorchUseCase extends Mock implements ToggleTorchUseCase {}

class MockCaptureAndRecognizeUseCase extends Mock
    implements CaptureAndRecognizeUseCase {}

class MockGetReadingUseCase extends Mock implements GetReadingUseCase {}

class MockSaveReadingUseCase extends Mock implements SaveReadingUseCase {}

class MockTextToSpeechService extends Mock implements TextToSpeechService {}

class MockGetSpeechSettingsUseCase extends Mock
    implements GetSpeechSettingsUseCase {}

class MockUpdateSpeechSettingsUseCase extends Mock
    implements UpdateSpeechSettingsUseCase {}

class MockGetDisplaySettingsUseCase extends Mock
    implements GetDisplaySettingsUseCase {}

class MockUpdateDisplaySettingsUseCase extends Mock
    implements UpdateDisplaySettingsUseCase {}

class FakeDisplaySettings extends Fake implements DisplaySettings {}

class MockPickAndRecognizeUseCase extends Mock
    implements PickAndRecognizeUseCase {}

void main() {
  ReaderCubit? readerCubit;
  late SettingsCubit settingsCubit;
  late StreamController<int> wordStream;
  late MockTextToSpeechService readerTts;
  late MockGetReadingUseCase mockGetReading;
  late MockStopCameraUseCase mockStopCamera;

  setUpAll(() => registerFallbackValue(FakeDisplaySettings()));

  Reading buildReading(String text, ReadingLanguage language) {
    return Reading(
      id: 'reading-1',
      text: text,
      language: language,
      capturedAt: DateTime(2026),
    );
  }

  setUp(() {
    wordStream = StreamController<int>.broadcast();
    readerTts = MockTextToSpeechService();

    when(() => readerTts.stateStream).thenAnswer((_) => const Stream.empty());
    when(() => readerTts.wordStream).thenAnswer((_) => wordStream.stream);
    when(() => readerTts.speak(any())).thenAnswer((_) async {});
    when(() => readerTts.stop()).thenAnswer((_) async {});

    mockGetReading = MockGetReadingUseCase();
    mockStopCamera = MockStopCameraUseCase();

    when(
      () => mockStopCamera.call(),
    ).thenAnswer((_) async => const Right(null));

    final settingsTts = MockTextToSpeechService();
    final mockGetSpeech = MockGetSpeechSettingsUseCase();
    final mockGetDisplay = MockGetDisplaySettingsUseCase();

    when(() => settingsTts.stateStream).thenAnswer((_) => const Stream.empty());
    when(() => settingsTts.wordStream).thenAnswer((_) => const Stream.empty());
    when(
      () => mockGetSpeech.call(),
    ).thenReturn(const SpeechSettings(rate: 1, pitch: 1));
    when(() => mockGetDisplay.call()).thenReturn(const DisplaySettings());

    settingsCubit = SettingsCubit(
      mockGetSpeech,
      MockUpdateSpeechSettingsUseCase(),
      ttsService: settingsTts,
      getDisplaySettingsUseCase: mockGetDisplay,
      updateDisplaySettingsUseCase: MockUpdateDisplaySettingsUseCase(),
    );
  });

  tearDown(() async {
    await readerCubit?.close();
    await settingsCubit.close();
    await wordStream.close();
  });

  Future<void> pumpCard(WidgetTester tester, Reading reading) async {
    when(
      () => mockGetReading.call(readingId: any(named: 'readingId')),
    ).thenAnswer((_) async => Right(reading));

    readerCubit = ReaderCubit(
      MockStartCameraUseCase(),
      mockStopCamera,
      MockToggleTorchUseCase(),
      MockCaptureAndRecognizeUseCase(),
      mockGetReading,
      MockSaveReadingUseCase(),
      pickAndRecognizeUseCase: MockPickAndRecognizeUseCase(),
      readingId: 'reading-1',
      ttsService: readerTts,
    );

    await tester.pumpWidget(
      MaterialApp(
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<SettingsCubit>.value(value: settingsCubit),
            BlocProvider<ReaderCubit>.value(value: readerCubit!),
          ],
          child: Scaffold(body: ReadingTextCard(reading: reading)),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  List<RichText> richTextsWith(WidgetTester tester, String needle) {
    return tester
        .widgetList<RichText>(find.byType(RichText))
        .where((richText) => richText.text.toPlainText().contains(needle))
        .toList();
  }

  List<String> highlightedWords(WidgetTester tester) {
    final words = <String>[];

    void collect(InlineSpan span) {
      if (span is! TextSpan) return;

      if (span.style?.color == AppColors.highlightPalette.first) {
        final text = span.text?.trim() ?? span.toPlainText().trim();

        if (text.isNotEmpty) words.add(text);
      }

      for (final child in span.children ?? const <InlineSpan>[]) {
        collect(child);
      }
    }

    for (final richText in tester.widgetList<RichText>(find.byType(RichText))) {
      collect(richText.text);
    }

    return words;
  }

  testWidgets('renders every paragraph of the reading', (tester) async {
    final reading = buildReading(
      'سطر أول في الفقرة\n\nسطر تاني في فقرة تانية',
      ReadingLanguage.arabic,
    );

    await pumpCard(tester, reading);

    expect(richTextsWith(tester, 'سطر أول في الفقرة').length, 1);
    expect(richTextsWith(tester, 'سطر تاني في فقرة تانية').length, 1);
    expect(find.textContaining('سطر أول في الفقرة'), findsOneWidget);
  });

  testWidgets('Arabic text is laid out right to left', (tester) async {
    final reading = buildReading('نص عربي بالكامل', ReadingLanguage.arabic);

    await pumpCard(tester, reading);

    final richText = richTextsWith(tester, 'نص عربي').single;

    expect(richText.textDirection, TextDirection.rtl);
  });

  testWidgets('English text is laid out left to right', (tester) async {
    final reading = buildReading('plain english text', ReadingLanguage.english);

    await pumpCard(tester, reading);

    final richText = richTextsWith(tester, 'plain english').single;

    expect(richText.textDirection, TextDirection.ltr);
  });

  testWidgets('the spoken word is the only highlighted one', (tester) async {
    final reading = buildReading(
      'واحد اثنين ثلاثة\n\nأربعة خمسة',
      ReadingLanguage.arabic,
    );

    await pumpCard(tester, reading);

    expect(highlightedWords(tester), isEmpty);

    wordStream.add(1);
    await tester.pumpAndSettle();

    expect(highlightedWords(tester), ['اثنين']);

    wordStream.add(4);
    await tester.pumpAndSettle();

    expect(highlightedWords(tester), ['خمسة']);
  });
}
