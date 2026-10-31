import '../repositories/onboarding_repository.dart';

class HasSeenOnboardingUseCase {
  const HasSeenOnboardingUseCase(this._repository);

  final OnboardingRepository _repository;

  bool call() {
    return _repository.hasSeenOnboarding();
  }
}
