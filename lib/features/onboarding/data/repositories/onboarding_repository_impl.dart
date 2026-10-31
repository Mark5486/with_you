import 'package:with_you/core/constants/local_storage_keys.dart';
import 'package:with_you/core/services/local_storage_service.dart';

import '../../domain/repositories/onboarding_repository.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl({required LocalStorageService storage})
    : _storage = storage;

  final LocalStorageService _storage;

  @override
  bool hasSeenOnboarding() {
    return _storage.getBool(LocalStorageKeys.onboardingCompleted) ?? false;
  }

  @override
  Future<void> markOnboardingComplete() async {
    await _storage.setBool(LocalStorageKeys.onboardingCompleted, true);
  }
}
