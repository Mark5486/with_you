
import 'package:with_you/core/di/core_locator.dart';
import 'package:with_you/core/services/local_storage_service.dart';
import 'package:with_you/core/services/text_to_speech_service.dart';
import 'package:with_you/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:with_you/features/settings/domain/repositories/settings_repository.dart';
import 'package:with_you/features/settings/domain/usecases/get_speech_settings_usecase.dart';
import 'package:with_you/features/settings/domain/usecases/update_speech_settings_usecase.dart';
import 'package:with_you/features/settings/presentation/cubit/settings_cubit.dart';

void setupSettingsDependencies() {
  if (!getIt.isRegistered<SettingsRepository>()) {
    getIt.registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(storage: getIt<LocalStorageService>()),
    );
  }

  if (!getIt.isRegistered<GetSpeechSettingsUseCase>()) {
    getIt.registerLazySingleton<GetSpeechSettingsUseCase>(
      () => GetSpeechSettingsUseCase(getIt<SettingsRepository>()),
    );
  }

  if (!getIt.isRegistered<UpdateSpeechSettingsUseCase>()) {
    getIt.registerLazySingleton<UpdateSpeechSettingsUseCase>(
      () => UpdateSpeechSettingsUseCase(getIt<SettingsRepository>()),
    );
  }

  if (!getIt.isRegistered<SettingsCubit>()) {
    getIt.registerFactory<SettingsCubit>(
      () => SettingsCubit(
        getIt<GetSpeechSettingsUseCase>(),
        getIt<UpdateSpeechSettingsUseCase>(),
        ttsService: getIt<TextToSpeechService>(),
      ),
    );
  }
}
