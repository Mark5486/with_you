import 'package:with_you/features/settings/domain/entities/display_settings.dart';
import 'package:with_you/features/settings/domain/repositories/settings_repository.dart';

class GetDisplaySettingsUseCase {
  const GetDisplaySettingsUseCase(this._repository);

  final SettingsRepository _repository;

  DisplaySettings call() => _repository.getDisplaySettings();
}
