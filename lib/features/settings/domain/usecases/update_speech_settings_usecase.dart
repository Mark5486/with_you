import '../repositories/settings_repository.dart';

class UpdateSpeechSettingsUseCase {
  const UpdateSpeechSettingsUseCase(this._repository);

  final SettingsRepository _repository;

  Future<void> call({required double rate, required double pitch}) async {
    await _repository.updateSpeechSettings(rate: rate, pitch: pitch);
  }
}
