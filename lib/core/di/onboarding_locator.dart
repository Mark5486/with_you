import 'package:with_you/core/di/core_locator.dart';
import 'package:with_you/core/services/local_storage_service.dart';
import 'package:with_you/core/services/text_to_speech_service.dart';
import 'package:with_you/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:with_you/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:with_you/features/onboarding/domain/usecases/complete_onboarding_usecase.dart';
import 'package:with_you/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:with_you/l10n/app_locales.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

void setupOnboardingDependencies() {
  if (!getIt.isRegistered<OnboardingRepository>()) {
    getIt.registerLazySingleton<OnboardingRepository>(
      () => OnboardingRepositoryImpl(storage: getIt<LocalStorageService>()),
    );
  }

  if (!getIt.isRegistered<CompleteOnboardingUseCase>()) {
    getIt.registerLazySingleton<CompleteOnboardingUseCase>(
      () => CompleteOnboardingUseCase(getIt<OnboardingRepository>()),
    );
  }

  if (!getIt.isRegistered<OnboardingCubit>()) {
    getIt.registerFactoryParam<OnboardingCubit, AppLocalizations?, void>(
      (strings, _) => OnboardingCubit(
        getIt<CompleteOnboardingUseCase>(),
        ttsService: getIt<TextToSpeechService>(),
        strings: strings ?? localizationsForCode(null),
      ),
    );
  }
}
