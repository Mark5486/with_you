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

class FakeSpeechSettings extends Fake implements SpeechSettings {
  @override
  double get rate => 0.9;

  @override
  double get pitch => 1.4;
}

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
    ).thenReturn(FakeSpeechSettings());

    when(() => mockTtsService.setSpeechRate(any())).thenAnswer((_) async {});
    when(() => mockTtsService.setPitch(any())).thenAnswer((_) async {});
    when(() => mockTtsService.speak(any())).thenAnswer((_) async {});
    when(
      () => mockUpdateSpeechSettingsUseCase.call(
        rate: any(named: 'rate'),
        pitch: any(named: 'pitch'),
      ),
    ).thenAnswer((_) async {});
  });

  SettingsCubit buildCubit() => SettingsCubit(
    mockGetSpeechSettingsUseCase,
    mockUpdateSpeechSettingsUseCase,
    ttsService: mockTtsService,
  );

  group('SettingsCubit', () {
    test('loads the saved speech settings on creation', () async {
      final cubit = buildCubit();

      expect(cubit.state.speechRate, 0.9);
      expect(cubit.state.speechPitch, 1.4);
      expect(cubit.state.error, isNull);

      await cubit.close();
    });

    test('updates the speech rate, applies it, and persists it', () async {
      final cubit = buildCubit();

      await cubit.updateSpeechRate(1.2);

      expect(cubit.state.speechRate, 1.2);
      expect(cubit.state.isUpdating, isFalse);
      expect(cubit.state.error, isNull);

      verify(() => mockTtsService.setSpeechRate(1.2)).called(1);
      verify(() => mockTtsService.setPitch(1.4)).called(1);
      verify(
        () => mockUpdateSpeechSettingsUseCase.call(rate: 1.2, pitch: 1.4),
      ).called(1);

      await cubit.close();
    });

    test('captures an error when applying the new settings fails', () async {
      final cubit = buildCubit();

      when(
        () => mockTtsService.setSpeechRate(any()),
      ).thenThrow(Exception('TTS failed'));

      await cubit.updateSpeechRate(1.2);

      expect(cubit.state.speechRate, 1.2);
      expect(cubit.state.isUpdating, isFalse);
      expect(cubit.state.error, 'Exception: TTS failed');

      verifyNever(
        () => mockUpdateSpeechSettingsUseCase.call(
          rate: any(named: 'rate'),
          pitch: any(named: 'pitch'),
        ),
      );

      await cubit.close();
    });

    test('speaks a preview of the current settings', () async {
      final cubit = buildCubit();

      await cubit.previewCurrentSettings();

      verify(() => mockTtsService.speak(any())).called(1);

      await cubit.close();
    });
  });

  test('speaks the localized preview text it is given', () async {
    final cubit = buildCubit();

    await cubit.previewCurrentSettings(text: 'English preview line');

    verify(() => mockTtsService.speak('English preview line')).called(1);

    await cubit.close();
  });
}
