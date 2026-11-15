import 'package:with_you/features/settings/domain/entities/speech_settings.dart';

abstract class SettingsRepository {
  SpeechSettings getSpeechSettings();

  Future<void> updateSpeechSettings({
    required double rate,
    required double pitch,
  });
}
