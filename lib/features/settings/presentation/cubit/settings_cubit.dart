import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/services/text_to_speech_service.dart';
import 'package:with_you/features/settings/domain/entities/display_settings.dart';
import 'package:with_you/l10n/app_locales.dart';

import '../../domain/usecases/get_display_settings_usecase.dart';
import '../../domain/usecases/get_speech_settings_usecase.dart';
import '../../domain/usecases/update_display_settings_usecase.dart';
import '../../domain/usecases/update_speech_settings_usecase.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(
    this._getSpeechSettingsUseCase,
    this._updateSpeechSettingsUseCase, {
    required TextToSpeechService ttsService,
    GetDisplaySettingsUseCase? getDisplaySettingsUseCase,
    UpdateDisplaySettingsUseCase? updateDisplaySettingsUseCase,
  }) : _ttsService = ttsService,
       _getDisplaySettingsUseCase = getDisplaySettingsUseCase,
       _updateDisplaySettingsUseCase = updateDisplaySettingsUseCase,
       super(const SettingsState()) {
    _loadInitialSettings();
  }

  final GetSpeechSettingsUseCase _getSpeechSettingsUseCase;
  final UpdateSpeechSettingsUseCase _updateSpeechSettingsUseCase;
  final GetDisplaySettingsUseCase? _getDisplaySettingsUseCase;
  final UpdateDisplaySettingsUseCase? _updateDisplaySettingsUseCase;

  final TextToSpeechService _ttsService;

  void _loadInitialSettings() {
    final settings = _getSpeechSettingsUseCase();

    final displaySettings =
        _getDisplaySettingsUseCase?.call() ?? const DisplaySettings();

    emit(
      state.copyWith(
        speechRate: settings.rate,
        speechPitch: settings.pitch,
        displaySettings: displaySettings,
      ),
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

  Future<void> updateLanguage(String languageCode) async {
    await _updateDisplay(
      state.displaySettings.copyWith(languageCode: languageCode),
    );
  }

  Future<void> toggleLargeFont(bool enabled) async {
    await _updateDisplay(state.displaySettings.copyWith(largeFont: enabled));
  }

  Future<void> toggleHighContrast(bool enabled) async {
    await _updateDisplay(state.displaySettings.copyWith(highContrast: enabled));
  }

  Future<void> updateHighlightColor(int colorIndex) async {
    await _updateDisplay(
      state.displaySettings.copyWith(highlightColorIndex: colorIndex),
    );
  }

  Future<void> _updateDisplay(DisplaySettings displaySettings) async {
    emit(state.copyWith(displaySettings: displaySettings, clearError: true));

    final updateUseCase = _updateDisplaySettingsUseCase;

    if (updateUseCase == null) return;

    try {
      await updateUseCase(displaySettings);
    } catch (error) {
      if (isClosed) return;

      emit(state.copyWith(error: error.toString()));
    }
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

      emit(
        SettingsState(
          speechRate: state.speechRate,
          speechPitch: state.speechPitch,
          displaySettings: state.displaySettings,
          error: error.toString(),
        ),
      );
    }
  }

  Future<void> checkArabicVoiceAvailability() async {
    try {
      final available = await _ttsService.isLanguageAvailable('ar');

      if (isClosed) return;

      emit(state.copyWith(arabicVoiceAvailable: available));
    } catch (_) {}
  }

  Future<void> previewCurrentSettings({String? text}) async {
    try {
      final previewText =
          text ??
          localizationsForCode(
            state.displaySettings.languageCode,
          ).settingsPreviewSpeechText;

      await _ttsService.speak(previewText);
    } catch (error) {
      if (isClosed) return;

      emit(state.copyWith(error: error.toString()));
    }
  }
}
