import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:with_you/core/services/text_to_speech_service.dart';
import 'package:with_you/features/settings/domain/entities/display_settings.dart';
import 'package:with_you/features/settings/domain/entities/speech_settings.dart';
import 'package:with_you/features/settings/domain/usecases/get_display_settings_usecase.dart';
import 'package:with_you/features/settings/domain/usecases/get_speech_settings_usecase.dart';
import 'package:with_you/features/settings/domain/usecases/update_display_settings_usecase.dart';
import 'package:with_you/features/settings/domain/usecases/update_speech_settings_usecase.dart';
import 'package:with_you/features/settings/presentation/cubit/settings_cubit.dart';

class MockGetSpeechSettingsUseCase extends Mock
    implements GetSpeechSettingsUseCase {}

class MockUpdateSpeechSettingsUseCase extends Mock
    implements UpdateSpeechSettingsUseCase {}

class MockGetDisplaySettingsUseCase extends Mock
    implements GetDisplaySettingsUseCase {}

class MockUpdateDisplaySettingsUseCase extends Mock
    implements UpdateDisplaySettingsUseCase {}

class MockTextToSpeechService extends Mock implements TextToSpeechService {}

class FakeDisplaySettings extends Fake implements DisplaySettings {}

void main() {
  late MockGetSpeechSettingsUseCase mockGetSpeech;
  late MockUpdateSpeechSettingsUseCase mockUpdateSpeech;
  late MockGetDisplaySettingsUseCase mockGetDisplay;
  late MockUpdateDisplaySettingsUseCase mockUpdateDisplay;
  late MockTextToSpeechService mockTts;

  setUpAll(() => registerFallbackValue(FakeDisplaySettings()));

  setUp(() {
    mockGetSpeech = MockGetSpeechSettingsUseCase();
    mockUpdateSpeech = MockUpdateSpeechSettingsUseCase();
    mockGetDisplay = MockGetDisplaySettingsUseCase();
    mockUpdateDisplay = MockUpdateDisplaySettingsUseCase();
    mockTts = MockTextToSpeechService();

    when(
      () => mockGetSpeech.call(),
    ).thenReturn(const SpeechSettings(rate: 1.0, pitch: 1.0));
    when(() => mockGetDisplay.call()).thenReturn(const DisplaySettings());
    when(() => mockUpdateDisplay.call(any())).thenAnswer((_) async {});
    when(() => mockTts.stateStream).thenAnswer((_) => const Stream.empty());
    when(() => mockTts.wordStream).thenAnswer((_) => const Stream.empty());
  });

  SettingsCubit buildCubit() => SettingsCubit(
    mockGetSpeech,
    mockUpdateSpeech,
    ttsService: mockTts,
    getDisplaySettingsUseCase: mockGetDisplay,
    updateDisplaySettingsUseCase: mockUpdateDisplay,
  );

  test('loads saved display settings on creation', () {
    when(() => mockGetDisplay.call()).thenReturn(
      const DisplaySettings(
        languageCode: 'en',
        largeFont: true,
        highContrast: true,
        highlightColorIndex: 2,
      ),
    );

    final cubit = buildCubit();

    expect(cubit.state.displaySettings.languageCode, 'en');
    expect(cubit.state.displaySettings.largeFont, true);
    expect(cubit.state.displaySettings.highContrast, true);
    expect(cubit.state.displaySettings.highlightColorIndex, 2);
  });

  test('updateLanguage emits and persists the new language', () async {
    final cubit = buildCubit();

    await cubit.updateLanguage('en');

    expect(cubit.state.displaySettings.languageCode, 'en');

    final captured =
        verify(() => mockUpdateDisplay.call(captureAny())).captured.single
            as DisplaySettings;

    expect(captured.languageCode, 'en');
  });

  test('toggleLargeFont and toggleHighContrast persist', () async {
    final cubit = buildCubit();

    await cubit.toggleLargeFont(true);
    await cubit.toggleHighContrast(true);

    expect(cubit.state.displaySettings.largeFont, true);
    expect(cubit.state.displaySettings.highContrast, true);
    verify(() => mockUpdateDisplay.call(any())).called(2);
  });

  test('updateHighlightColor persists the chosen index', () async {
    final cubit = buildCubit();

    await cubit.updateHighlightColor(3);

    expect(cubit.state.displaySettings.highlightColorIndex, 3);

    final captured =
        verify(() => mockUpdateDisplay.call(captureAny())).captured.single
            as DisplaySettings;

    expect(captured.highlightColorIndex, 3);
  });
}
