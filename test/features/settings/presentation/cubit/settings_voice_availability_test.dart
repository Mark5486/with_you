import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:with_you/core/services/text_to_speech_service.dart';
import 'package:with_you/features/settings/domain/entities/speech_settings.dart';
import 'package:with_you/features/settings/domain/usecases/get_speech_settings_usecase.dart';
import 'package:with_you/features/settings/domain/usecases/update_speech_settings_usecase.dart';
import 'package:with_you/features/settings/presentation/cubit/settings_cubit.dart';

class MockGetSpeechSettingsUseCase extends Mock
    implements GetSpeechSettingsUseCase {}

class MockUpdateSpeechSettingsUseCase extends Mock
    implements UpdateSpeechSettingsUseCase {}

class MockTextToSpeechService extends Mock implements TextToSpeechService {}

void main() {
  late MockGetSpeechSettingsUseCase mockGetSpeechSettingsUseCase;
  late MockUpdateSpeechSettingsUseCase mockUpdateSpeechSettingsUseCase;
  late MockTextToSpeechService mockTtsService;

  setUp(() {
    mockGetSpeechSettingsUseCase = MockGetSpeechSettingsUseCase();
    mockUpdateSpeechSettingsUseCase = MockUpdateSpeechSettingsUseCase();
    mockTtsService = MockTextToSpeechService();

    when(
      () => mockGetSpeechSettingsUseCase.call(),
    ).thenReturn(const SpeechSettings(rate: 1, pitch: 1));
  });

  SettingsCubit buildCubit() => SettingsCubit(
    mockGetSpeechSettingsUseCase,
    mockUpdateSpeechSettingsUseCase,
    ttsService: mockTtsService,
  );

  group('Arabic voice availability', () {
    test('is unknown before the check runs', () {
      final cubit = buildCubit();
      addTearDown(cubit.close);

      expect(cubit.state.arabicVoiceAvailable, isNull);
    });

    test(
      'reports the Arabic voice as missing when the device lacks it',
      () async {
        when(
          () => mockTtsService.isLanguageAvailable('ar'),
        ).thenAnswer((_) async => false);

        final cubit = buildCubit();
        addTearDown(cubit.close);

        await cubit.checkArabicVoiceAvailability();

        expect(cubit.state.arabicVoiceAvailable, isFalse);
      },
    );

    test(
      'reports the Arabic voice as present when the device has it',
      () async {
        when(
          () => mockTtsService.isLanguageAvailable('ar'),
        ).thenAnswer((_) async => true);

        final cubit = buildCubit();
        addTearDown(cubit.close);

        await cubit.checkArabicVoiceAvailability();

        expect(cubit.state.arabicVoiceAvailable, isTrue);
      },
    );

    test('keeps the state quiet when the check itself fails', () async {
      when(
        () => mockTtsService.isLanguageAvailable('ar'),
      ).thenThrow(Exception('tts broken'));

      final cubit = buildCubit();
      addTearDown(cubit.close);

      await cubit.checkArabicVoiceAvailability();

      expect(cubit.state.arabicVoiceAvailable, isNull);
      expect(cubit.state.error, isNull);
    });
  });
}
