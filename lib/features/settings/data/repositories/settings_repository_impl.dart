import 'package:with_you/core/constants/local_storage_keys.dart';
import 'package:with_you/core/services/local_storage_service.dart';

import '../../domain/entities/speech_settings.dart';
import '../../domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl({required LocalStorageService storage})
    : _storage = storage;

  final LocalStorageService _storage;

  @override
  SpeechSettings getSpeechSettings() {
    return SpeechSettings(
      rate: _storage.getDouble(LocalStorageKeys.speechRate) ?? 1.0,
      pitch: _storage.getDouble(LocalStorageKeys.speechPitch) ?? 1.0,
    );
  }

  @override
  Future<void> updateSpeechSettings({
    required double rate,
    required double pitch,
  }) async {
    await _storage.setDouble(LocalStorageKeys.speechRate, rate);
    await _storage.setDouble(LocalStorageKeys.speechPitch, pitch);
  }
}
