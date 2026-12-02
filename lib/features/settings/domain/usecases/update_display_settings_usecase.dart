import 'package:with_you/features/settings/domain/entities/display_settings.dart';
import 'package:with_you/features/settings/domain/repositories/settings_repository.dart';

class UpdateDisplaySettingsUseCase {
  const UpdateDisplaySettingsUseCase(this._repository);

  final SettingsRepository _repository;

  Future<void> call(DisplaySettings settings) {
    return _repository.updateDisplaySettings(settings);
  }
}
