
import 'package:with_you/core/di/core_locator.dart';
import 'package:with_you/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:with_you/features/onboarding/domain/usecases/has_seen_onboarding_usecase.dart';
import 'package:with_you/features/splash/presentation/cubit/splash_cubit.dart';

void setupSplashDependencies() {
  if (!getIt.isRegistered<HasSeenOnboardingUseCase>()) {
    getIt.registerLazySingleton<HasSeenOnboardingUseCase>(
      () => HasSeenOnboardingUseCase(getIt<OnboardingRepository>()),
    );
  }

  if (!getIt.isRegistered<SplashCubit>()) {
    getIt.registerFactory<SplashCubit>(
      () => SplashCubit(getIt<HasSeenOnboardingUseCase>()),
    );
  }
}
