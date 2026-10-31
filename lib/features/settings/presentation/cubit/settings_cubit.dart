import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:with_you/core/constants/app_strings.dart';
import 'package:with_you/core/services/text_to_speech_service.dart';

import '../../domain/usecases/get_speech_settings_usecase.dart';
import '../../domain/usecases/update_speech_settings_usecase.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(
    this._getSpeechSettingsUseCase,
    this._updateSpeechSettingsUseCase, {
    required TextToSpeechService ttsService,
  }) : _ttsService = ttsService,
       super(const SettingsState()) {
    _loadInitialSettings();
  }

  final GetSpeechSettingsUseCase _getSpeechSettingsUseCase;
  final UpdateSpeechSettingsUseCase _updateSpeechSettingsUseCase;

  final TextToSpeechService _ttsService;

  void _loadInitialSettings() {
    final settings = _getSpeechSettingsUseCase();

    emit(
      state.copyWith(speechRate: settings.rate, speechPitch: settings.pitch),
    );
  }

  Future<void> updateSpeechRate(double rate) async {



    emit(state.copyWith(speechRate: rate, clearError: true));

    await _applyAndSave();
  }

  Future<void> updateSpeechPitch(double pitch) async {

    emit(state.copyWith(speechPitch: pitch, clearError: true));

    await _applyAndSave();
  }

  Future<void> _applyAndSave() async {
    emit(state.copyWith(isUpdating: true));

    try {
      await _ttsService.setSpeechRate(state.speechRate);
      await _ttsService.setPitch(state.speechPitch);

      await _updateSpeechSettingsUseCase(
        rate: state.speechRate,
        pitch: state.speechPitch,
      );

      if (isClosed) return;

      emit(state.copyWith(isUpdating: false));
    } catch (error) {
      if (isClosed) return;

      emit(state.copyWith(isUpdating: false));

      emit(
        SettingsState(
          speechRate: state.speechRate,
          speechPitch: state.speechPitch,
          isUpdating: false,
          error: error.toString(),
        ),
      );
    }
  }

  Future<void> previewCurrentSettings() async {
    try {
      await _ttsService.speak(AppStrings.settingsPreviewSpeechText);
    } catch (error) {

      if (isClosed) return;

      emit(state.copyWith(error: error.toString()));
    }
  }
}
