import 'package:equatable/equatable.dart';

import 'package:with_you/features/settings/domain/entities/display_settings.dart';

class SettingsState extends Equatable {
  const SettingsState({
    this.speechRate = 1.0,
    this.speechPitch = 1.0,
    this.displaySettings = const DisplaySettings(),
    this.isUpdating = false,
    this.arabicVoiceAvailable,
    this.error,
  });

  final double speechRate;

  final double speechPitch;

  final DisplaySettings displaySettings;

  final bool isUpdating;

  final bool? arabicVoiceAvailable;

  final String? error;

  SettingsState copyWith({
    double? speechRate,
    double? speechPitch,
    DisplaySettings? displaySettings,
    bool? isUpdating,
    bool? arabicVoiceAvailable,
    String? error,
    bool clearError = false,
  }) {
    return SettingsState(
      speechRate: speechRate ?? this.speechRate,
      speechPitch: speechPitch ?? this.speechPitch,
      displaySettings: displaySettings ?? this.displaySettings,
      isUpdating: isUpdating ?? this.isUpdating,
      arabicVoiceAvailable: arabicVoiceAvailable ?? this.arabicVoiceAvailable,
      error: clearError ? null : error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [
    speechRate,
    speechPitch,
    displaySettings,
    isUpdating,
    arabicVoiceAvailable,
    error,
  ];
}
