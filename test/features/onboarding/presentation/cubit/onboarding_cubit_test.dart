import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:with_you/core/services/text_to_speech_service.dart';
import 'package:with_you/features/onboarding/domain/usecases/complete_onboarding_usecase.dart';
import 'package:with_you/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:with_you/features/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:with_you/l10n/app_locales.dart';

class MockCompleteOnboardingUseCase extends Mock
    implements CompleteOnboardingUseCase {}

class MockTextToSpeechService extends Mock implements TextToSpeechService {}

void main() {
  late MockCompleteOnboardingUseCase mockCompleteOnboarding;
  late MockTextToSpeechService mockTtsService;

  setUp(() {
    mockCompleteOnboarding = MockCompleteOnboardingUseCase();
    mockTtsService = MockTextToSpeechService();

    when(
      () => mockTtsService.stateStream,
    ).thenAnswer((_) => Stream<TtsState>.empty());
    when(
      () => mockTtsService.wordStream,
    ).thenAnswer((_) => Stream<int>.empty());
    when(() => mockTtsService.speak(any())).thenAnswer((_) async {});
    when(() => mockTtsService.stop()).thenAnswer((_) async {});
  });

  OnboardingCubit buildCubit() =>
      OnboardingCubit(mockCompleteOnboarding, ttsService: mockTtsService);

  group('OnboardingCubit', () {
    test('moves to the next step', () async {
      final cubit = buildCubit();

      await cubit.nextStep();

      expect(cubit.state.step, OnboardingStep.howToUse);

      await cubit.close();
    });

    test('speaks the AppLocalizations message of the current step', () async {
      final cubit = buildCubit();

      verify(
        () => mockTtsService.speak(
          'تطبيق بيقرا لك أي نص قدامك بصوت عالٍ — ورقة، علبة دوا، أو فاتورة',
        ),
      ).called(1);

      await cubit.close();
    });

    test(
      'finishOnboarding raises isFinished only after the save succeeds',
      () async {
        when(() => mockCompleteOnboarding.call()).thenAnswer((_) async {});

        final cubit = buildCubit();

        await cubit.finishOnboarding();

        expect(cubit.state.isFinishing, isFalse);

        expect(cubit.state.isFinished, isTrue);
        verify(() => mockTtsService.stop()).called(1);

        await cubit.close();
      },
    );

    test(
      'finishOnboarding failure keeps the user onboarding (no navigation)',
      () async {
        when(
          () => mockCompleteOnboarding.call(),
        ).thenThrow(Exception('storage died'));

        final cubit = buildCubit();

        await cubit.finishOnboarding();

        expect(cubit.state.isFinishing, isFalse);

        expect(cubit.state.isFinished, isFalse);

        await cubit.close();
      },
    );

    test('replay re-speaks the current step', () async {
      final cubit = buildCubit();

      await cubit.replayCurrentStep();

      verify(() => mockTtsService.speak(any())).called(greaterThanOrEqualTo(2));

      await cubit.close();
    });

    test('a TTS failure never blocks the onboarding flow', () async {
      when(() => mockTtsService.speak(any())).thenThrow(Exception('no voice'));

      final cubit = buildCubit();

      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.step, OnboardingStep.welcome);
      expect(cubit.state.isSpeaking, isFalse);

      await cubit.close();
    });
  });

  test('speaks the explanation in the interface language', () async {
    final cubit = OnboardingCubit(
      mockCompleteOnboarding,
      ttsService: mockTtsService,
      strings: localizationsForCode('en'),
    );

    verify(
      () => mockTtsService.speak(
        localizationsForCode('en').onboardingWelcomeMessage,
      ),
    ).called(1);

    await cubit.close();
  });

  test('a failed save tells the user instead of failing silently', () async {
    when(
      () => mockCompleteOnboarding.call(),
    ).thenThrow(Exception('storage died'));

    final cubit = buildCubit();

    await cubit.finishOnboarding();

    expect(cubit.state.error, localizationsForCode(null).onboardingSaveFailed);

    await cubit.close();
  });
}
