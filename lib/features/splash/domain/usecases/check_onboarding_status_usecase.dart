import 'package:with_you/core/constants/local_storage_keys.dart';
import 'package:with_you/core/services/local_storage_service.dart';

class CheckOnboardingStatusUseCase {
  const CheckOnboardingStatusUseCase(this._storage);

  final LocalStorageService _storage;

  bool call() {
    return _storage.getBool(LocalStorageKeys.onboardingCompleted) ?? false;
  }
}
