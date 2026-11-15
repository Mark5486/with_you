import 'package:with_you/features/settings/domain/entities/speech_settings.dart';

import '../repositories/settings_repository.dart';

class GetSpeechSettingsUseCase {
  const GetSpeechSettingsUseCase(this._repository);

  final SettingsRepository _repository;

  SpeechSettings call() {
    return _repository.getSpeechSettings();
  }
}
